# P13 · PH11 Data survival

**Status:** Not started (corpus `0.169.7`).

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
