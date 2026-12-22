# P13 · PH11 Data survival

**Status:** Ready to start; slices below (corpus `0.169.7`).

## Goal

The reader's work survives disk failure, theft, mistakes and lost
accounts. Baseline: no backup page; restic, borg, Syncthing, CalDAV and
KeePass named on no page.

## Versions

Assigned at landing. Work items:

- Backup principles: 3-2-1, versions, encryption, retention; backup,
  sync, snapshot and archive told apart.
- Backup tools in practice: restic- and borg-class tools, scheduling,
  verification, pruning.
- Restore drills: single-file and whole-machine restore, a timed drill,
  a failure catalog.
- Sync and sharing: Syncthing- and Nextcloud-class sync, NFS and SMB,
  conflicts, phones.
- Secrets and accounts: password managers, passkeys, account recovery,
  digital estate, emergency access.
- Personal data services: CalDAV and CardDAV, mail archives, export and
  exit plans.
- A data-survival path whose test is a verified restore.

## Slices

Ready to run; the shared rules are in P07, "Ready slices".

### CS01 — Backup and restore

- **Status:** todo
- **Who:** agent
- **Needs:** nothing
- **Reader can then:** make a backup, restore one file, prove it matches,
  and say what the backup does not protect.
- **Claim:** the pages below, `knowledge/systems/recovery/index.html`,
  new glossary and bibliography pages, manifests if a cross-volume link
  is added, version files, ROADMAP, this plan and `work/`.
- **Pages (new, under knowledge/systems/recovery/):**
  1. backup.html — what a backup is for; backup, sync, snapshot and
     archive told apart; copies, places, versions, encryption and the
     lost-password risk.
  2. backup-in-practice.html — choose, run, schedule and prune; compare
     at least three tools with dates, export and exit; restic is the
     worked example, labelled as an example and not a Tamlinux default.
  3. restore-drill.html — restore one file, restore a folder, time it,
     and a failure catalog.
- **Also:** link the new pages from the snapper, rollback, archives and
  rescue-path pages where they already mention backup. Add a Backup
  glossary entry; none exists.
- **Sources:** restic(1), restic-backup(1), restic-restore(1) and
  restic-check(1) as installed; restic's published design document;
  the manuals of the other tools compared.
- **Exercise (run on bosgame with restic 0.20.0, W93):** in a scratch
  folder, record `sha256sum` of two files, `restic init`, `backup`,
  delete one file, `restore latest --target`, then `sha256sum -c`.
  Next, change one byte in a copy of the repository: `restic check`
  still exits 0, and `restic check --read-data` exits 1. Teach that
  difference; it is the reason for the drill. Use a throwaway
  repository and password, never the reader's real ones.
- **Leave out:** sync tools, password managers, calendars (later P13
  slices), whole-machine bare-metal restore, any one person's setup.
- **Done when:** the exercise runs as printed on the page and the
  checksums match; the damaged-copy result is reproduced; no page calls
  a tool the Tamlinux default; `make lint` and `make corpus-check` pass;
  the reviewer block is filled.

## Acceptance

- Backup, restore, sync and password-manager pages exist.
- The path ends in a timed, verified restore, not in reading.
- Every tool recommendation is dated and covers export and exit.
- `make lint` and `make corpus-check` pass.

## Dependencies

None added.

## Risks

- Inventing a Tamlinux default that does not exist. Teach the general
  practice; Tamlinux has no backup tool yet.
- Pages that name one person's setup. Keep examples generic.

## Decisions

- Decided by Fred, 2026-12-21: Tamlinux ships and recommends no backup tool yet. The
  pages teach the practice and compare tools, and name none as the
  Tamlinux default.

## Open points

- None.
