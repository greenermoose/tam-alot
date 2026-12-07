#!/bin/bash
# audit-glossary.sh - structural audit of the assembled tam Guide glossary.
#
# The Guide is two volumes: tam-bud/knowledge (essential) and
# tam-alot/knowledge (Volume 1). Links are root-relative to the assembled
# corpus, so this script reads both volumes together.
#
# Checks
#   1. An acronym glossary page is titled "ACRONYM (Meaning)".
#   2. A term's first mention on a content page links to its glossary page.
#   3. A glossary term carries a bibliography source (a direct link to an
#      entry, or a backlink from a bibliography entry).
#   4. An acronym used in prose has a glossary page.
#   5. Glossary and bibliography links resolve in the assembled corpus.
#
# The script is read-only: it prints a Markdown report and writes only a
# temporary directory, which it removes on exit. It never edits the corpus,
# and findings do not change its exit status.
#
# Usage
#   tools/audit-glossary.sh [options]
#
# Options
#   --alot DIR     tam-alot checkout (default: the one holding this script)
#   --bud DIR      tam-bud checkout (default: $TAM_BUD_SRC, else ../tam-bud)
#   --top N        rows in each "most common" list (default: 40)
#   --report FILE  write the report to FILE as well as stdout
#   -h, --help     show this help
#
# Exit status is 0 when the audit runs, 2 on a usage or setup error.
#
# Requires GNU awk (gawk) for per-file BEGINFILE/ENDFILE blocks.

set -euo pipefail
export LC_ALL=C

self=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
alot_dir=$(cd -- "$self/.." && pwd)
bud_dir=${TAM_BUD_SRC:-}
top=40
report=

usage() {
    sed -n '2,32p' "$self/$(basename "${BASH_SOURCE[0]}")" | sed 's/^# \{0,1\}//'
}

while (($#)); do
    case $1 in
        --alot)   alot_dir=${2:?--alot needs a directory}; shift 2 ;;
        --bud)    bud_dir=${2:?--bud needs a directory}; shift 2 ;;
        --top)    top=${2:?--top needs a number}; shift 2 ;;
        --report) report=${2:?--report needs a file}; shift 2 ;;
        -h|--help) usage; exit 0 ;;
        *) echo "audit-glossary: unknown option: $1" >&2; exit 2 ;;
    esac
done

if ! awk --version 2>/dev/null | grep -q '^GNU Awk'; then
    echo "audit-glossary: GNU awk (gawk) is required" >&2
    exit 2
fi

if [[ -z $bud_dir ]]; then
    if [[ -d $alot_dir/../tam-bud/knowledge ]]; then
        bud_dir=$(cd -- "$alot_dir/../tam-bud" && pwd)
    else
        echo "audit-glossary: cannot find tam-bud; pass --bud DIR" >&2
        exit 2
    fi
fi

alot_dir=$(cd -- "$alot_dir" && pwd)
bud_dir=$(cd -- "$bud_dir" && pwd)
alot_k=$alot_dir/knowledge
bud_k=$bud_dir/knowledge
for d in "$alot_k" "$bud_k"; do
    [[ -d $d ]] || { echo "audit-glossary: missing corpus: $d" >&2; exit 2; }
done

tmp=$(mktemp -d "${TMPDIR:-/tmp}/audit-glossary.XXXXXX")
trap 'rm -rf "$tmp"' EXIT

# ---------------------------------------------------------------------------
# File lists
# ---------------------------------------------------------------------------
find "$bud_k" -type f -name '*.html' | sort > "$tmp/bud.all"
find "$alot_k" -type f -name '*.html' | sort > "$tmp/alot.all"
cat "$tmp/bud.all" "$tmp/alot.all" > "$tmp/all"

grep '/glossary/' "$tmp/all" > "$tmp/glossary.all" || true
grep -v '/index\.html$' "$tmp/glossary.all" > "$tmp/termfiles" || true
grep "^$bud_k/" "$tmp/glossary.all" > "$tmp/glossary.bud" || true
grep "^$alot_k/" "$tmp/glossary.all" > "$tmp/glossary.alot" || true
grep '/bibliography/' "$tmp/all" | grep -v '/index\.html$' > "$tmp/bib.all" || true
grep -v '/glossary/' "$tmp/all" | grep -v '/bibliography/' \
    | grep -v '/index\.html$' > "$tmp/content.all" || true

# ---------------------------------------------------------------------------
# Glossary index: relpath, title, lead word, keywords
# ---------------------------------------------------------------------------
cat > "$tmp/index.awk" <<'AWK'
function decode(s) {
    gsub(/&amp;/, "\\&", s)
    gsub(/&lt;/, "<", s)
    gsub(/&gt;/, ">", s)
    gsub(/&quot;/, "\"", s)
    gsub(/&apos;/, "'", s)
    gsub(/&#39;/, "'", s)
    gsub(/&nbsp;/, " ", s)
    gsub(/&mdash;/, "-", s)
    gsub(/&ndash;/, "-", s)
    gsub(/&hellip;/, "...", s)
    return s
}
BEGINFILE { txt = "" }
{ txt = txt $0 "\n" }
ENDFILE {
    rel = FILENAME
    if (index(rel, ROOT) == 1) rel = substr(rel, length(ROOT) + 1)
    title = ""; kws = ""
    if (match(txt, /<title>[^<]*<\/title>/)) {
        title = substr(txt, RSTART + 7, RLENGTH - 15)
        gsub(/[ \t\r\n]+/, " ", title)
        sub(/^ /, "", title); sub(/ $/, "", title)
        title = decode(title)
    }
    if (match(txt, /<meta name="keywords" content="[^"]*"/)) {
        kws = substr(txt, RSTART, RLENGTH)
        sub(/^.*content="/, "", kws)
        sub(/"$/, "", kws)
        kws = tolower(decode(kws))
    }
    lead = title
    sub(/[ (].*$/, "", lead)
    printf "%s\t%s\t%s\t%s\n", rel, title, lead, kws
}
AWK

build_index() { # knowledge root, file list
    local files=()
    mapfile -t files < "$2"
    ((${#files[@]})) || return 0
    awk -v ROOT="$1/" -f "$tmp/index.awk" "${files[@]}"
}
build_index "$bud_k" "$tmp/glossary.bud" > "$tmp/index.bud"
build_index "$alot_k" "$tmp/glossary.alot" > "$tmp/index.alot"
cat "$tmp/index.bud" "$tmp/index.alot" > "$tmp/glossary.tsv"
awk -F'\t' '$1 !~ /(^|\/)index\.html$/' "$tmp/glossary.tsv" > "$tmp/terms.tsv"

# ---------------------------------------------------------------------------
# Lookup tables: acronyms, multiword terms, every known key
# ---------------------------------------------------------------------------
cat > "$tmp/maps.awk" <<'AWK'
BEGIN { FS = "\t"; OFS = "\t"; acrre = "^[A-Z][A-Z0-9]{1,9}([./-][A-Z0-9]+)*$" }

{
    rel = $1; title = $2; lead = $3; kws = $4
    if (rel ~ /(^|\/)index\.html$/) next

    stem = rel
    sub(/^.*\//, "", stem)
    sub(/\.html$/, "", stem)

    base = title
    sub(/[ \t]*\([^)]*\)[ \t]*$/, "", base)

    if (lead ~ acrre) {
        if (lead in acr) acr[lead] = acr[lead] " " rel
        else             acr[lead] = rel
    }
    if (base ~ / / && length(base) > 4) {
        k = tolower(base)
        if (k in multi) multi[k] = multi[k] " " rel
        else            multi[k] = rel
    }

    add(stem); add(title); add(lead)
    n = split(kws, a, ",")
    for (i = 1; i <= n; i++) add(a[i])

    # Acronyms expanded in parentheses: "SSH (Secure Shell)".
    s = title
    while (match(s, /\([^)]*\)/)) {
        inner = substr(s, RSTART + 1, RLENGTH - 2)
        m = split(inner, b, "[,;/]")
        for (i = 1; i <= m; i++) add(b[i])
        s = substr(s, RSTART + RLENGTH)
    }
}

function add(k,   v) {
    k = tolower(k)
    gsub(/^[ \t]+|[ \t]+$/, "", k)
    if (k == "") return
    if (!(k in known)) { known[k] = 1; print k >> keys }
    v = k; gsub(/-/, "", v); if (v != k && !(v in known)) { known[v] = 1; print v >> keys }
    v = k; gsub(/\./, "", v); if (v != k && !(v in known)) { known[v] = 1; print v >> keys }
    v = k; gsub(/\//, "", v); if (v != k && !(v in known)) { known[v] = 1; print v >> keys }
}

END {
    for (k in acr)   print k, acr[k]   >> acrf
    for (k in multi) print k, multi[k] >> multif
}
AWK

cp /dev/null "$tmp/acronyms.tsv"; cp /dev/null "$tmp/multi.tsv"; cp /dev/null "$tmp/keys.txt"
awk -v acrf="$tmp/acronyms.tsv" -v multif="$tmp/multi.tsv" -v keys="$tmp/keys.txt" \
    -f "$tmp/maps.awk" "$tmp/terms.tsv"

# ---------------------------------------------------------------------------
# Passes 2 and 4: first-mention links and acronym coverage.
#
# Each page becomes three byte-aligned strings:
#   F  all prose text
#   P  prose with link text blanked to spaces
#   G  only text inside glossary links, everything else spaces
# plus a span per glossary link, so a match can be attributed.
# ---------------------------------------------------------------------------
cat > "$tmp/pages.awk" <<'AWK'
function decode(s) {
    gsub(/&amp;/, "\\&", s)
    gsub(/&lt;/, "<", s)
    gsub(/&gt;/, ">", s)
    gsub(/&quot;/, "\"", s)
    gsub(/&apos;/, "'", s)
    gsub(/&#39;/, "'", s)
    gsub(/&nbsp;/, " ", s)
    gsub(/&mdash;/, "-", s)
    gsub(/&ndash;/, "-", s)
    gsub(/&hellip;/, "...", s)
    return s
}

function emit(s,   d, k, pad) {
    if (skip > 0) return
    d = decode(s)
    gsub(/[ \t\r\n\f]+/, " ", d)
    if (d == "") return
    F = F d
    pad = sprintf("%" length(d) "s", "")
    if (ad == 0)      { P = P d;   G = G pad }
    else if (agl[ad]) { P = P pad; G = G d }
    else              { P = P pad; G = G pad }
}

function parse(txt,   i, n, lt, gt, tag, tname, closing, selfc, href) {
    F = ""; P = ""; G = ""
    skip = 0; ad = 0; sp = 0
    delete agl; delete spstart; delete spend; delete sphref
    i = 1; n = length(txt)
    while (i <= n) {
        lt = index(substr(txt, i), "<")
        if (lt == 0) { emit(substr(txt, i)); break }
        lt += i - 1
        if (lt > i) emit(substr(txt, i, lt - i))
        gt = index(substr(txt, lt), ">")
        if (gt == 0) break
        gt += lt - 1
        tag = substr(txt, lt + 1, gt - lt - 1)
        i = gt + 1

        closing = (substr(tag, 1, 1) == "/")
        tname = closing ? substr(tag, 2) : tag
        sub(/[ \t\r\n].*$/, "", tname)
        sub(/\/.*$/, "", tname)
        tname = tolower(tname)
        selfc = (substr(tag, length(tag), 1) == "/")

        if (tname in SKIP) {
            if (closing) { if (skip > 0) skip-- }
            else if (!selfc) skip++
            continue
        }
        if (tname == "a") {
            if (closing) {
                if (ad > 0) {
                    if (agl[ad] && spend[agl[ad]] == 0) spend[agl[ad]] = length(F)
                    delete agl[ad]
                    ad--
                }
            } else {
                href = ""
                if (match(tag, /href[ \t]*=[ \t]*"[^"]*"/)) {
                    href = substr(tag, RSTART, RLENGTH)
                    sub(/^[^"]*"/, "", href); sub(/"$/, "", href)
                } else if (match(tag, /href[ \t]*=[ \t]*'[^']*'/)) {
                    href = substr(tag, RSTART, RLENGTH)
                    sub(/^[^']*'/, "", href); sub(/'$/, "", href)
                }
                ad++; agl[ad] = 0
                if (href ~ /^glossary\//) {
                    sp++
                    spstart[sp] = length(F) + 1
                    spend[sp] = 0
                    sphref[sp] = href
                    agl[ad] = sp
                }
            }
            continue
        }
        if (tname in BLOCK) emit(" ")
    }
}

function in_span(pos, len,   s) {
    span_at = 0
    for (s = 1; s <= sp; s++)
        if (spstart[s] <= pos && pos + len - 1 <= spend[s]) {
            span_at = s
            return sphref[s]
        }
    return ""
}

function first(text, term,   start, p, before, after) {
    start = 1
    while ((p = index(substr(text, start), term)) > 0) {
        p += start - 1
        before = (p > 1) ? substr(text, p - 1, 1) : ""
        after = substr(text, p + length(term), 1)
        if (before !~ /[A-Za-z0-9]/ && after !~ /[A-Za-z0-9]/) return p
        start = p + 1
    }
    return 0
}

function classify(pos, len, termpages,   href, linked) {
    if (substr(G, pos, len) == substr(F, pos, len)) {
        href = in_span(pos, len)
        if (href != "" && index(" " termpages " ", " " href " ") > 0) return "ok"
        # An acronym inside a longer linked term ("Mandatory Access Control
        # (MAC)") belongs to that term, not a wrong target for the acronym.
        if (span_at > 0) {
            linked = substr(F, spstart[span_at], spend[span_at] - spstart[span_at] + 1)
            gsub(/^[ \t]+|[ \t]+$/, "", linked)
            if (linked != substr(F, pos, len)) return "other"
        }
        return "wrong"
    }
    if (substr(P, pos, len) == substr(F, pos, len)) return "plain"
    return "other"
}

function note(kind, cat, term, page) {
    if (kind == "acr") {
        print cat "\t" term "\t" page >> acrout
        acr_mentions++
        if (cat == "ok") acr_ok++
        else {
            acr_bad++; acr_page_flag = 1; acr_term_bad[term]++
            if (cat == "plain") acr_plain++
            else if (cat == "other") acr_other++
            else acr_wrong++
        }
    } else {
        print cat "\t" term "\t" page >> multiout
        multi_mentions++
        if (cat == "ok") multi_ok++
        else {
            multi_bad++; multi_page_flag = 1; multi_term_bad[term]++
            if (cat == "plain") multi_plain++
            else if (cat == "other") multi_other++
            else multi_wrong++
        }
    }
}

BEGIN {
    split(SKIPLIST, a, " "); for (i in a) SKIP[a[i]] = 1
    split(BLOCKLIST, a, " "); for (i in a) BLOCK[a[i]] = 1
    while ((getline line < acrfile) > 0) {
        split(line, a, "\t"); acrpage[a[1]] = a[2]
    }
    close(acrfile)
    while ((getline line < multifile) > 0) {
        split(line, a, "\t"); multipage[a[1]] = a[2]
    }
    close(multifile)
    while ((getline line < keyfile) > 0) known[line] = 1
    close(keyfile)
    acr_bad = 0; multi_bad = 0
}

BEGINFILE { txt = "" }
{ txt = txt $0 "\n" }
ENDFILE {
    page = FILENAME
    if (index(page, budroot) == 1) { page = substr(page, length(budroot) + 1) }
    else if (index(page, alotroot) == 1) { page = substr(page, length(alotroot) + 1) }
    NR_pages++

    parse(txt)
    LF = tolower(F); LP = tolower(P); LG = tolower(G)
    acr_page_flag = 0; multi_page_flag = 0
    delete seen

    # Acronyms: first occurrence of each glossary acronym on this page.
    rest = F; off = 0
    while (match(rest, /[0-9]*[A-Z][A-Z0-9]*([-\/.][A-Z0-9]+)*[A-Z]?/)) {
        tok = substr(rest, RSTART, RLENGTH)
        pos = off + RSTART
        prev = (pos > 1) ? substr(F, pos - 1, 1) : ""
        after = substr(F, pos + RLENGTH, 1)
        if (prev !~ /[A-Za-z0-9]/ && after !~ /[A-Za-z0-9]/ && length(tok) >= 2) {
            all_tok[tok] = 1
            if (tolower(tok) in known) res_tok[tok] = 1
            else {
                un_tok[tok]++
                if (!(tok in un_ctx))
                    un_ctx[tok] = substr(F, (pos - 40 < 1 ? 1 : pos - 40), 90)
            }
            if ((tok in acrpage) && !(tok in seen)) {
                seen[tok] = 1
                note("acr", classify(pos, length(tok), acrpage[tok]), tok, page)
            }
        }
        off = pos + RLENGTH - 1
        rest = substr(rest, RSTART + RLENGTH)
    }

    # Multiword glossary titles: first occurrence of each on this page.
    for (term in multipage) {
        p = first(LF, term)
        if (p == 0) continue
        note("multi", classify(p, length(term), multipage[term]), term, page)
    }

    if (acr_page_flag) acr_pages_bad++
    if (multi_page_flag) multi_pages_bad++
}

END {
    print "pages\t" NR_pages
    print "acr_mentions\t" acr_mentions
    print "acr_ok\t" acr_ok
    print "acr_plain\t" acr_plain
    print "acr_other\t" acr_other
    print "acr_wrong\t" acr_wrong
    print "acr_bad\t" acr_bad
    print "acr_pages_bad\t" acr_pages_bad
    print "multi_mentions\t" multi_mentions
    print "multi_ok\t" multi_ok
    print "multi_plain\t" multi_plain
    print "multi_other\t" multi_other
    print "multi_wrong\t" multi_wrong
    print "multi_bad\t" multi_bad
    print "multi_pages_bad\t" multi_pages_bad
    for (t in all_tok) print "all_token\t" t > tokout
    for (t in res_tok) print "res_token\t" t > tokout
    for (t in un_tok) print t "\t" un_tok[t] "\t" un_ctx[t] > unresolved
    for (t in acr_term_bad) print "acr\t" t "\t" acr_term_bad[t] > badterms
    for (t in multi_term_bad) print "multi\t" t "\t" multi_term_bad[t] > badterms
}
AWK

SKIPLIST="script style code pre kbd samp textarea nav title head out file tam-sandbox tam-fs tam-init tam-fallback dir"
BLOCKLIST="p li tr td th h1 h2 h3 h4 h5 h6 div section dd dt ul ol table thead tbody br hr aside details summary dl blockquote figcaption figure header footer main article form"

: > "$tmp/acr.events"; : > "$tmp/multi.events"
: > "$tmp/unresolved.tsv"; : > "$tmp/badterms.tsv"; : > "$tmp/tokens.tsv"

awk -v budroot="$bud_k/" -v alotroot="$alot_k/" \
    -v acrfile="$tmp/acronyms.tsv" -v multifile="$tmp/multi.tsv" \
    -v keyfile="$tmp/keys.txt" \
    -v acrout="$tmp/acr.events" -v multiout="$tmp/multi.events" \
    -v unresolved="$tmp/unresolved.tsv" -v badterms="$tmp/badterms.tsv" \
    -v tokout="$tmp/tokens.tsv" \
    -v SKIPLIST="$SKIPLIST" -v BLOCKLIST="$BLOCKLIST" \
    -f "$tmp/pages.awk" $(cat "$tmp/content.all") > "$tmp/summary.tsv"

# ---------------------------------------------------------------------------
# Pass 1: acronym titles without an expansion
# ---------------------------------------------------------------------------
acrre='^[A-Z][A-Z0-9]{1,9}([./-][A-Z0-9]+)*$'
awk -F'\t' -v re="$acrre" '$3 ~ re' "$tmp/terms.tsv" > "$tmp/acronym-pages"
awk -F'\t' -v re="$acrre" '$3 ~ re && $2 !~ /\(/ { print $1 "\t" $2 }' "$tmp/terms.tsv" > "$tmp/bare-titles"
acr_count=$(wc -l < "$tmp/acronym-pages")
bare_count=$(wc -l < "$tmp/bare-titles")
acr_formatted=$((acr_count - bare_count))

# ---------------------------------------------------------------------------
# Pass 3: bibliography sourcing
# ---------------------------------------------------------------------------
cat > "$tmp/direct.awk" <<'AWK'
BEGINFILE { direct = 0 }
{
    line = $0
    while (match(line, /href="bibliography\/[^"]*"/)) {
        target = substr(line, RSTART + 6, RLENGTH - 7)
        sub(/[?#].*$/, "", target)
        if (target !~ /(^|\/)index\.html$/) direct = 1
        line = substr(line, RSTART + RLENGTH)
    }
}
ENDFILE {
    if (direct) {
        rel = FILENAME
        if (index(rel, budroot) == 1) rel = substr(rel, length(budroot) + 1)
        else if (index(rel, alotroot) == 1) rel = substr(rel, length(alotroot) + 1)
        print rel
    }
}
AWK
awk -v budroot="$bud_k/" -v alotroot="$alot_k/" -f "$tmp/direct.awk" \
    $(cat "$tmp/termfiles") | sort -u > "$tmp/bib-direct"

grep -ho 'href="glossary/[^"]*"' $(cat "$tmp/bib.all") 2>/dev/null \
    | sed -e 's/^href="//' -e 's/"$//' -e 's/[?#].*$//' | sort -u > "$tmp/bib-back" || true

awk -F'\t' -v direct="$tmp/bib-direct" -v back="$tmp/bib-back" '
    BEGIN {
        while ((getline l < direct) > 0) d[l] = 1
        while ((getline l < back) > 0) b[l] = 1
        close(direct); close(back)
    }
    $1 !~ /(^|\/)index\.html$/ {
        total++
        if (($1 in d) || ($1 in b)) sourced++
        else missing++
    }
    END { printf "sourced\t%d\nmissing\t%d\ntotal\t%d\n", sourced, missing, total }
' "$tmp/terms.tsv" > "$tmp/bib-counts"

sources_heading=$(grep -lE '<h[1-6][^>]*>[[:space:]]*Sources' $(cat "$tmp/termfiles") 2>/dev/null | wc -l || true)

# ---------------------------------------------------------------------------
# Pass 5: link integrity
# ---------------------------------------------------------------------------
grep -hoE 'href="(glossary|bibliography)/[^"]*"' $(cat "$tmp/all") 2>/dev/null \
    | sed -e 's/^href="//' -e 's/"$//' -e 's/[?#].*$//' > "$tmp/link-instances" || true
link_total=$(wc -l < "$tmp/link-instances")
sort -u "$tmp/link-instances" > "$tmp/link-targets"
find "$bud_k" "$alot_k" -type f -name '*.html' \
    | sed -e "s|^$bud_k/||" -e "s|^$alot_k/||" | sort -u > "$tmp/existing"
awk 'NR == FNR { ex[$0] = 1; next } !($0 in ex) { print }' \
    "$tmp/existing" "$tmp/link-targets" > "$tmp/broken"
broken_count=$(wc -l < "$tmp/broken")

# ---------------------------------------------------------------------------
# Report values
# ---------------------------------------------------------------------------
s() { awk -F'\t' -v k="$1" '$1 == k { print $2 }' "$tmp/summary.tsv"; }
bib() { awk -F'\t' -v k="$1" '$1 == k { print $2 }' "$tmp/bib-counts"; }

corpus_version=$([[ -r $bud_k/version ]] && tr -d '\n' < "$bud_k/version" || echo unknown)
alot_version=$([[ -r $alot_dir/VERSION ]] && tr -d '\n' < "$alot_dir/VERSION" || echo unknown)
alot_commit=$(git -C "$alot_dir" log -1 --format=%h 2>/dev/null || echo n/a)
bud_commit=$(git -C "$bud_dir" log -1 --format=%h 2>/dev/null || echo n/a)
command_version=$(awk -F'"' '/^#define TAM_COMMAND_VERSION/ { print $2; exit }' \
    "$bud_dir/src/version.h" 2>/dev/null)

plain_acr=$(awk -F'\t' '$1 == "plain" { c[$2]++ } END { for (t in c) print c[t] "\t" t }' "$tmp/acr.events" \
    | sort -t$'\t' -k1,1nr -k2,2 | awk -v n="$top" 'NR <= n' \
    | awk -F'\t' '{ printf "%s (%d), ", $2, $1 }' | sed 's/, $//')
plain_multi=$(awk -F'\t' '$1 == "plain" { c[$2]++ } END { for (t in c) print c[t] "\t" t }' "$tmp/multi.events" \
    | sort -t$'\t' -k1,1nr -k2,2 | awk -v n="$top" 'NR <= n' \
    | awk -F'\t' '{ printf "%s (%d), ", $2, $1 }' | sed 's/, $//')
unresolved_total=$(awk -F'\t' '{ n++ } END { print n + 0 }' "$tmp/unresolved.tsv")
unresolved_occ=$(awk -F'\t' '{ s += $2 } END { print s + 0 }' "$tmp/unresolved.tsv")
distinct_tokens=$(awk -F'\t' '$1 == "all_token" { n++ } END { print n + 0 }' "$tmp/tokens.tsv")
covered_tokens=$(awk -F'\t' '$1 == "res_token" { n++ } END { print n + 0 }' "$tmp/tokens.tsv")

{
cat <<EOF
# tam corpus glossary audit - $(date +%F)

- **Target:** assembled Guide, Volume 1 ${alot_version} (tam-alot ${alot_commit}) over base ${corpus_version} (tam-bud ${bud_commit}); tam ${command_version:-unknown}
- **Size:** $(wc -l < "$tmp/terms.tsv") glossary term pages, $(wc -l < "$tmp/bib.all") bibliography entries, $(s pages) content pages
- **Stage:** Develop; read-only audit, no corpus or version change
- **Tool:** tam-alot/tools/audit-glossary.sh (read-only)
- **Link integrity:** ${link_total} glossary/bibliography link instances, ${broken_count} broken in the assembled corpus

## Findings

| ID | Severity | Finding |
| --- | --- | --- |
| S1 | Low | ${bare_count} acronym-subject titles are bare; some are product names, some are initialisms that need an expansion |
| S2 | Low | $(s acr_bad) acronym and $(s multi_bad) multiword first mentions do not link to their glossary page |
| S3 | Low | $(bib missing) term pages have no specific bibliography source; spec-derived pages must cite (hybrid), general knowledge is exempt |
| S4 | Low | ${unresolved_total} unresolved acronym tokens; console output and key names are expected, technical acronyms are the actionable tail |

Method: a page's prose excludes navigation, code, sample output and file
trees. For each glossary term the audit finds its first prose occurrence on
every content page and checks whether it sits inside a link to that term's
page. Numbers are mechanical; inflected forms of multiword terms are missed
and headings count as mentions.

## 1. Acronym glossary titles

| Measure | Count |
| --- | --- |
| Glossary pages whose subject is an acronym | ${acr_count} |
| Titled \`ACRONYM (Meaning)\` | ${acr_formatted} |
| Titled bare (no expansion) | ${bare_count} |

Bare titles follow. Names and codes (BLAKE2, GNOME, QUIC, QWERTY) do not
need an expansion; initialisms (RSA, SHA-256, EWMH) do.

\`\`\`
EOF
sed -e 's/^/  /' "$tmp/bare-titles"
cat <<EOF
\`\`\`

## 2. First-mention glossary links

| Term type | First mentions | Correctly linked | Gaps | Pages affected |
| --- | --- | --- | --- | --- |
| Acronyms | $(s acr_mentions) | $(s acr_ok) | $(s acr_bad) | $(s acr_pages_bad) / $(s pages) |
| Multiword terms | $(s multi_mentions) | $(s multi_ok) | $(s multi_bad) | $(s multi_pages_bad) / $(s pages) |

Acronym gaps: $(s acr_plain) plain text, $(s acr_other) inside another link,
$(s acr_wrong) pointing at a different glossary page.
Multiword gaps: $(s multi_plain) plain text, $(s multi_other) inside another
link, $(s multi_wrong) pointing at a different glossary page.

Most common plain first mentions, acronyms: ${plain_acr:-none}.

Most common plain first mentions, terms: ${plain_multi:-none}.

## 3. Bibliography sourcing

| Measure | Count |
| --- | --- |
| Term pages with a specific source | $(bib sourced) |
| Term pages without one | $(bib missing) |
| Term pages with a Sources heading | ${sources_heading} |

A page counts as sourced when it links a bibliography entry other than the
index, or a bibliography entry links back to it. Per docs/corpus-authoring.md,
general Linux knowledge is exempt; a page that names a specific standard or
specification document must cite that document's bibliography entry, so the
unsourced count is only actionable for the spec-derived subset.

## 4. Glossary coverage for acronyms

| Measure | Count |
| --- | --- |
| Distinct prose acronym tokens | ${distinct_tokens} |
| Resolved against the glossary | ${covered_tokens} |
| Unresolved | ${unresolved_total} |
| Unresolved occurrences | ${unresolved_occ} |

Most common unresolved tokens, with a short context. Console output, SQL
keywords, key names and part numbers are expected here; standard-designator
tokens are the actionable subset.

\`\`\`
EOF
sort -t$'\t' -k2,2nr -k1,1 "$tmp/unresolved.tsv" | awk -v n="$top" 'NR <= n' \
    | awk -F'\t' '{ ctx = $3; gsub(/^ +| +$/, "", ctx); if (length(ctx) > 72) ctx = substr(ctx, 1, 72) "..."; printf "  %-14s %4d  %s\n", $1, $2, ctx }'
cat <<EOF
\`\`\`

## 5. Link integrity

Glossary and bibliography links: ${link_total} instances to
$(wc -l < "$tmp/link-targets") distinct targets, ${broken_count} broken in
the assembled corpus.

## Suggested next steps

1. Add the title-format check and a curated first-mention check to the corpus
   checker, so the rules stop drifting without a mass edit.
2. Fix the initialism titles that lack an expansion.
3. Add glossary pages for the standard-designator acronyms first (3GPP, GSMA,
   ITU-T, NIST SP, OSI, LAN and similar).
4. Source the spec-derived subset (Fred's hybrid ruling, P02 M3):
   general Linux knowledge is exempt, and every term page that names a
   specific standard or specification document cites that document's
   bibliography entry.

An audit is advisory and never gates a Tamlinux candidate.

## Caveats

Matching is mechanical. Headings count as mentions, inflected forms of
multiword terms are missed, and item 4 measures acronyms only.
EOF
} > "$tmp/report.md"

if [[ -n $report ]]; then
    mkdir -p -- "$(dirname -- "$report")"
    cp -- "$tmp/report.md" "$report"
    echo "wrote $report"
else
    cat "$tmp/report.md"
fi
