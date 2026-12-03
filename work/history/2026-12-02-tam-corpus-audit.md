# tam corpus glossary audit - 2026-12-02

- **Target:** assembled Guide, Volume 1 0.147.3 (tam-alot bd5a75a) over base 0.147.2 (tam-bud 57c0baf); tam 0.76.6
- **Size:** 1366 glossary term pages, 185 bibliography entries, 370 content pages
- **Stage:** Develop; read-only audit, no corpus or version change
- **Tool:** tam-alot/tools/audit-glossary.sh (read-only)
- **Link integrity:** 18262 glossary/bibliography link instances, 0 broken in the assembled corpus

## Findings

| ID | Severity | Finding |
| --- | --- | --- |
| S1 | Low | 65 acronym-subject titles are bare; some are product names, some are initialisms that need an expansion |
| S2 | Low | 769 acronym and 581 multiword first mentions do not link to their glossary page |
| S3 | Low | 1193 term pages have no specific bibliography source; current policy does not require one |
| S4 | Low | 359 unresolved acronym tokens; console output and key names are expected, technical acronyms are the actionable tail |

Method: a page's prose excludes navigation, code, sample output and file
trees. For each glossary term the audit finds its first prose occurrence on
every content page and checks whether it sits inside a link to that term's
page. Numbers are mechanical; inflected forms of multiword terms are missed
and headings count as mentions.

## 1. Acronym glossary titles

| Measure | Count |
| --- | --- |
| Glossary pages whose subject is an acronym | 659 |
| Titled `ACRONYM (Meaning)` | 594 |
| Titled bare (no expansion) | 65 |

Bare titles follow. Names and codes (BLAKE2, GNOME, QUIC, QWERTY) do not
need an expansion; initialisms (RSA, SHA-256, EWMH) do.

```
  glossary/a/aes-128.html	AES-128
  glossary/a/aes-256.html	AES-256
  glossary/a/aes-gcm-siv.html	AES-GCM-SIV
  glossary/a/ata-secure-erase.html	ATA Secure Erase
  glossary/a/av1.html	AV1
  glossary/b/blake2.html	BLAKE2
  glossary/b/blake3.html	BLAKE3
  glossary/b/breach.html	BREACH
  glossary/b/bt-2020.html	BT.2020
  glossary/b/bt-601.html	BT.601
  glossary/b/bt-709.html	BT.709
  glossary/c/c11.html	C11
  glossary/c/cosmic.html	COSMIC
  glossary/d/deflate.html	DEFLATE
  glossary/d/dma-buf.html	DMA-BUF
  glossary/e/ecma-48.html	ECMA-48
  glossary/e/efi-system-partition.html	EFI System Partition
  glossary/e/elf64.html	ELF64
  glossary/e/ewmh.html	EWMH
  glossary/g/gnome.html	GNOME
  glossary/h/hammer2.html	HAMMER2
  glossary/h/hmac-sha1.html	HMAC-SHA1
  glossary/h/hmac-sha256.html	HMAC-SHA256
  glossary/i/i420.html	I420
  glossary/i/icccm.html	ICCCM
  glossary/i/iec-61000-4-2.html	IEC 61000-4-2
  glossary/i/ieee-754.html	IEEE 754
  glossary/i/ip-address.html	IP address
  glossary/l/llvm.html	LLVM
  glossary/l/lz4.html	LZ4
  glossary/l/lz77.html	LZ77
  glossary/m/mac-address.html	MAC address
  glossary/m/minix.html	MINIX
  glossary/m/ml-kem-768.html	ML-KEM-768
  glossary/m/mx.html	MX Linux
  glossary/n/nv12.html	NV12
  glossary/p/pal.html	PAL
  glossary/p/pkgbuild.html	PKGBUILD
  glossary/q/qnx.html	QNX
  glossary/q/quic.html	QUIC
  glossary/q/qwerty.html	QWERTY
  glossary/r/rcs-universal-profile.html	RCS Universal Profile
  glossary/r/rsa-3072.html	RSA-3072
  glossary/r/rsa.html	RSA
  glossary/s/sha-1.html	SHA-1
  glossary/s/sha-2.html	SHA-2
  glossary/s/sha-256.html	SHA-256
  glossary/s/sha-3.html	SHA-3
  glossary/s/sha-512.html	SHA-512
  glossary/s/sha3-256.html	SHA3-256
  glossary/s/sha384.html	SHA-384
  glossary/s/sim-swap.html	SIM swap
  glossary/s/sql-injection.html	SQL injection
  glossary/s/ssh-key.html	SSH key
  glossary/s/suse.html	SUSE / openSUSE
  glossary/s/svg-font.html	SVG font
  glossary/t/term.html	TERM
  glossary/t/tlsa.html	TLSA record
  glossary/t/ttx.html	TTX
  glossary/u/usb4.html	USB4
  glossary/v/va-api.html	VA-API
  glossary/x/x11.html	X11
  glossary/x/xcb.html	XCB
  glossary/x/xdg-desktop-portal.html	XDG desktop portal
  glossary/y/yuyv.html	YUYV
```

## 2. First-mention glossary links

| Term type | First mentions | Correctly linked | Gaps | Pages affected |
| --- | --- | --- | --- | --- |
| Acronyms | 1880 | 1111 | 769 | 245 / 370 |
| Multiword terms | 839 | 258 | 581 | 256 / 370 |

Acronym gaps: 610 plain text, 152 inside another link,
7 pointing at a different glossary page.
Multiword gaps: 497 plain text, 82 inside another
link, 2 pointing at a different glossary page.

Most common plain first mentions, acronyms: AI (19), VT (18), X11 (16), IEEE (13), SSH (13), HTML (11), USB (11), API (10), SSD (10), CSS (9), HDD (9), SMTP (9), TLS (9), GPU (7), NIST (7), POSIX (7), RAM (7), UDP (7), AC (6), CPU (6), HTTP (6), HTTPS (6), PDF (6), RFC (6), TCP (6), C17 (5), DC (5), DKIM (5), DMARC (5), DNS (5), SIM (5), SPF (5), URL (5), ATA (4), CFF (4), DOM (4), GNOME (4), GTK (4), ICMP (4), KDE (4).

Most common plain first mentions, terms: operating system (47), terminal emulator (18), package manager (13), exit status (12), virtual console (11), rollback point (10), threat model (10), web browser (10), flow control (9), line discipline (9), virtual machine (9), window manager (9), shared library (7), meta key (6), night light (6), source code (6), blue light (5), code point (5), differential signaling (5), escape sequence (5), file descriptor (5), fourier transform (5), home directory (5), refresh rate (5), root filesystem (5), user space (5), x server (5), baud rate (4), bracketed paste (4), clipboard manager (4), delivery receipt (4), electronic waste (4), event loop (4), forward secrecy (4), machine code (4), network interface (4), nvme sanitize (4), raw mode (4), sim swap (4), system call (4).

## 3. Bibliography sourcing

| Measure | Count |
| --- | --- |
| Term pages with a specific source | 173 |
| Term pages without one | 1193 |
| Term pages with a Sources heading | 100 |

A page counts as sourced when it links a bibliography entry other than the
index, or a bibliography entry links back to it. This criterion is stricter
than docs/corpus-authoring.md, which exempts general Linux knowledge.

## 4. Glossary coverage for acronyms

| Measure | Count |
| --- | --- |
| Distinct prose acronym tokens | 1068 |
| Resolved against the glossary | 709 |
| Unresolved | 359 |
| Unresolved occurrences | 904 |

Most common unresolved tokens, with a short context. Console output, SQL
keywords, key names and part numbers are expected here; standard-designator
tokens are the actionable subset.

```
  3GPP             47  e Subscriber Identity)  ITU-T E.212 and 3GPP  Home-network subscriber id...
  ID               45  h each item's shortcut letter, internal ID, exact command, installation ...
  TS               44  numbering and addressing rules in 3GPP TS 23.003 distinguish the MSISDN ...
  I/O              20  e what counts as one step  RAM, bit and I/O models can disagree     Empi...
  MB               19  er core) is unified; and Level 3 (L3, 4 MB to 8 MB) is shared across cor...
  SP               18  hoose a sanitisation category from NIST SP 800-88 Rev. 2: Clear for lowe...
  GB               15  s  Dedicated on-die interconnect  > 500 GB/s  ~1 ns  Delivers 64-byte li...
  F10              14  side an editor or interactive agent.    F10 is bound inside Bash Readlin...
  F9               14  only at an empty shell prompt. Ordinary F9 dictation still types unrestr...
  US               14  es. The example below uses the packaged US QWERTY number-row bindings.  ...
  AUX              11  logy, EDID parsing, and the DisplayPort AUX channel   Reference: Linux D...
  DRM/KMS          11  Separate panel power, cable/protocol, DRM/KMS programming, compositor pr...
  GSMA             11  nalling for IMS clients     RCS client  GSMA RCC.07 v17.0  Client behavi...
  3V               10  gital channels  Threshold: 1.65V (for 3.3V CMOS)  Captures thousands of ...
  MDN               9  the databases path. Primary reference: MDN IndexedDB documentation.     ...
  OR                9  e bulb only if both switches are on, an OR gate lights it if either swit...
  5V                8  gnized, the USB cable has broken VBUS (+5V) or GND conductors, or the in...
  PC                8  and controlling the desktop.   On most PC keyboards Meta sits on the bot...
  UTC               8  es all of this while Earth does not, so UTC occasionally inserts a secon...
  AMD               7  die interconnects (such as Intel UPI or AMD Infinity Fabric) to ensure t...
  AND               7  like light switches wired together: an AND gate lights the bulb only if ...
  DBAN              7  lDisk, ShredOS/Linux; avoid building on DBAN.   Small-shop erase procedu...
  F12               7  style launcher  Meta + Space (), Ctrl + F12 apps menu     Taskbar clock ...
  KB                7  ly room. My parents splurged for the 16 KB cartridge RAM after I got my ...
  12V               6  ins why computers use higher voltages (+12V rather than +5V, or USB-PD a...
  ITU-T             6  blic Telecommunication Numbering Plan)  ITU-T  International public phon...
  NOT               6  lights it if either switch is on, and a NOT gate flips the switch's answ...
  OSI               6  Property  Application layer     Common OSI name  Application, presentati...
  RCC.16            6  rs and clients     RCS encryption  GSMA RCC.16 v3.0  End-to-end encrypti...
  RTC               6  eading.   New words     Hardware clock (RTC)   A battery-powered clock t...
  SP3485            6  +10V or Pin 6 fails to reach -10V.     SP3485 / MAX485 Transceiver  Half...
  0V                5  fferential voltage (V_A - V_B) stuck at 0V under transmit.     TVS Diode...
  3D                5  sed by applications and games to submit 3D rendering and compute tasks w...
  CPU-GPU           5  uctions.  Graphics processing units and CPU-GPU architecture - compare C...
  F1                5  ng   Some keys have one job everywhere. F1 usually means help. The  key ...
  F2                5  for recovery (for example Ctrl + Alt + F2) when the graphical session mi...
  GT                5  orrects PAM-4 multi-bit flit errors  64 GT/s server interconnects, CXL c...
  10V               4  ump  +3.3V or +5V supply; generates +/- 10V rails  Blown charge pump: Pi...
  5G                4  imit  10GbE copper Ethernet, Wi-Fi 6/7, 5G NR data channels     PCIe Gen...
  8N1               4  illoscope or logic analyzer trace of an 8N1 serial line at 9600 baud (bi...
```

## 5. Link integrity

Glossary and bibliography links: 18262 instances to
1580 distinct targets, 0 broken in
the assembled corpus.

## Suggested next steps

1. Add the title-format check and a curated first-mention check to the corpus
   checker, so the rules stop drifting without a mass edit.
2. Fix the initialism titles that lack an expansion.
3. Add glossary pages for the standard-designator acronyms first (3GPP, GSMA,
   ITU-T, NIST SP, OSI, LAN and similar).
4. Decide whether every glossary term must carry a bibliography source. The
   current authoring policy exempts general Linux knowledge, so S3 needs
   that decision before it can be fixed.

An audit is advisory and never gates a Tamlinux candidate.

## Caveats

Matching is mechanical. Headings count as mentions, inflected forms of
multiword terms are missed, and item 4 measures acronyms only.
