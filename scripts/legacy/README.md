# hr_access_sync.pl

> Fictional training material. The hosts, addresses and database below belong to the invented Quellmoor Group and don't exist. See the [repository README](../../README.md).

## Purpose

`hr_access_sync.pl` is a nightly Perl job, written in 2021 by "mk". It keeps the physical access-control (badge) database in line with the HR staff export:

- **ADD**: staff who aren't in the badge database yet get an `active` badge record.
- **LEAVER**: staff whose `end_date` is today or earlier are marked `leaver`.
- **MOVE**: staff whose site or department changed get a new site and zone profile.
- **Duplicate check**: it reports any badge ID held by more than one active record. It doesn't fix them.
- **Housekeeping**: it permanently deletes leaver records, and their badge events, once the end date is more than 30 days ago.
- **Report**: it emails a summary to the security team.

Files in this folder:

| File | What it is |
|---|---|
| `hr_access_sync.pl` | The job itself |
| `lib/AccessUtil.pm` | Helpers: zone-profile mapping (`zone_profile`) and the deletion step (`tidy_badges`) |
| `sample_hr_staff_export.csv` | Sample HR export (7 staff) in the expected format |

## Inputs

### HR export CSV

- Path: the first command-line argument. If there's no argument, it uses `/srv/hr-export/hr_staff_export.csv`.
- Format: UTF-8, **semicolon**-separated, with a header row. Columns are found by header name, so their order doesn't matter.

| Column | Used? | Notes |
|---|---|---|
| `employee_id` | Yes | Row is skipped if empty. Key for the `badges` table |
| `display_name` | Only on ADD | Never updated for existing staff |
| `site` | Yes | `HAM`, `TOR` or `SIN`. Any other value gives the `VISITOR` profile |
| `department` | Yes | Exact, case-sensitive match. See the profile table below |
| `start_date` | No | Ignored |
| `end_date` | Yes | Must be `YYYY-MM-DD`. It's compared to today as text |
| `badge_id` | Only on ADD | Row is skipped if empty. A changed badge ID is never written for existing staff |

### Zone profiles (`AccessUtil::zone_profile`)

The profile is the site base plus any department extras:

| Site | Base |
|---|---|
| `HAM` | `HAM-OFFICE` |
| `TOR` | `TOR-OFFICE` |
| `SIN` | `SIN-OFFICE` |
| anything else | `VISITOR` |

| Department | Extra |
|---|---|
| `Production` | `+PLANT` |
| `IT` | `+SERVERROOM` |
| `Facilities` | `+PLANT+ROOF` |
| `Quality` | `+PLANT+LAB` |
| anything else | none |

Example: `HAM` + `Facilities` gives `HAM-OFFICE+PLANT+ROOF`.

### Settings in the code

These are hard-coded in `hr_access_sync.pl` (lines 15–20). There's no config file and no command-line option for them.

| Setting | Value |
|---|---|
| Database | PostgreSQL `access_control` on `acs-db.int.quellmoor.example` |
| Database user | `acs_sync` |
| Database password | Environment variable `ACS_DB_PASS`. If it isn't set, the script tries an empty password |
| Mail relay | `smtp-relay-01.int.quellmoor.example`, port 25, no TLS, no authentication |
| Mail from / to | `acs-sync@quellmoor.example` → `security-team@quellmoor.example` |
| "Today" | The server's local date, so it depends on the host's time zone |

## Outputs

- **Email** to `security-team@quellmoor.example`. The subject is `HR access sync YYYY-MM-DD`. The body has the counts (added, updated, leavers, tidied) and one line per change: `ADD`, `LEAVER`, `MOVE`, `DUPLICATE`. The message has no `From:` or `Date:` header.
- **Stdout**: `done: +<added> ~<updated> leavers <n> tidied <n>`.
- **Exit code**: 0 on success. On any failure it stops with an error message and a non-zero exit code.
- It writes no log file. The email is the only record of what changed.

## Side effects

All database changes happen in **one transaction**. They're committed together after the duplicate check and housekeeping, and before the email is sent.

| Table | Change |
|---|---|
| `badges` | INSERT for new staff (`status='active'`) |
| `badges` | UPDATE `status='leaver'`, `end_date`, `updated_on` for leavers |
| `badges` | UPDATE `site`, `zone_profile`, `updated_on` for moves |
| `badge_events` | **DELETE** every event for leaver badges whose `end_date` is more than 30 days ago |
| `badges` | **DELETE** those leaver records |

The two DELETEs can't be undone. If `badge_events` is the door-access log, each run removes audit history for people who left more than 30 days ago. Check that this fits the retention policy before relying on it.

## Schedule

The header says it runs **nightly**, but nothing in this repository schedules it. Look for it in the crontab of the account that runs it on the sync host (for example `crontab -l -u <account>`) or in the job scheduler. The run time matters:

- "Today" is the host's local date. A leaver becomes a leaver on the first run on or after their `end_date`.
- It should run after the HR export has been written to `/srv/hr-export/`. If it runs before, it works from the previous day's file.

## Dependencies

- Perl 5 with:
  - `DBI` and `DBD::Pg` (not part of core Perl)
  - `Text::CSV` (not part of core Perl)
  - `Net::SMTP`, `POSIX`, `FindBin`, `Time::Local` (core Perl)
- `lib/AccessUtil.pm`, which must stay next to the script in `lib/`
- Network access to the database host (PostgreSQL, port 5432) and the mail relay (port 25)
- Read access to the HR export file
- The `ACS_DB_PASS` environment variable

Debian/Ubuntu packages: `libdbi-perl`, `libdbd-pg-perl`, `libtext-csv-perl`.

## Failure modes

| What happens | Result |
|---|---|
| Database unreachable, or a wrong or missing password | Stops at connect. Nothing changes |
| CSV missing or unreadable | Stops. Nothing changes |
| A required header is missing or renamed | Perl warnings on every row, and every row is skipped or wrong. It still commits and emails |
| Any SQL error during the run | Stops. The transaction isn't committed, so nothing changes. There's no email, only the error on stderr |
| Mail relay down **after** the commit | **The changes are saved but no report is sent.** It exits with an error |
| HR export is empty, truncated or stale | Nothing is revoked. Staff missing from the file keep their access. Housekeeping still runs |
| `end_date` not in `YYYY-MM-DD` format | The text comparison gives wrong answers. Leavers can be missed, or marked too early |
| Site misspelled or new | The person gets the `VISITOR` profile, and a MOVE downgrades their access |
| Department spelled differently (`it`, `IT `) | The department extras are silently dropped |
| New hire whose `end_date` is already past | Inserted as `active`, because the leaver check only runs for existing records |
| Rehired leaver (end date cleared) | Stays `leaver`. A MOVE doesn't change their status |
| Replacement badge (new `badge_id`) or name change | Ignored for existing staff |
| Two active records share a badge ID | Reported as `DUPLICATE` only, never fixed |

## Running it safely in test

The script has **no dry-run mode**, and the database and mail hosts are **hard-coded**. If you run it as-is anywhere that can reach those hosts, it changes live data and deletes records. Don't run the original file for testing.

In this training repository, the Perl modules aren't installed and the hosts don't exist. Use the steps below only as an exercise, inside the Codespace.

1. **Copy the script and its helper into a scratch folder**, so the original stays untouched:

   ```bash
   mkdir -p /tmp/acs-test/lib
   ```

   ```bash
   cp scripts/legacy/hr_access_sync.pl /tmp/acs-test/
   ```

   ```bash
   cp scripts/legacy/lib/AccessUtil.pm /tmp/acs-test/lib/
   ```

2. **Point the copy at test systems.** In `/tmp/acs-test/hr_access_sync.pl`:
   - Set `$db_dsn` to a disposable database, for example `DBI:Pg:dbname=access_control_test;host=localhost`, and `$db_user` to its user.
   - Set `$smtp` to `localhost`, and change `Net::SMTP->new($smtp, Timeout => 30)` to `Net::SMTP->new($smtp, Port => 1025, Timeout => 30)`.
   - Set `$notify` to a test address.
   - For a first run that keeps nothing, change `$dbh->commit;` to `$dbh->rollback;`. You still see the full report in the email and on stdout.

   Then check that no live hostname is left in the copy:

   ```bash
   grep -n 'quellmoor.example' /tmp/acs-test/hr_access_sync.pl
   ```

   Only the sender address `acs-sync@quellmoor.example` should remain.

3. **Create a disposable test database.** The real schema isn't in this repository. The tables below are worked out from the columns the script uses, and are enough to run it:

   ```sql
   CREATE TABLE badges (
       employee_id  text PRIMARY KEY,
       badge_id     text NOT NULL,
       holder_name  text,
       site         text,
       zone_profile text,
       status       text,
       end_date     date,
       updated_on   date
   );
   CREATE TABLE badge_events (
       badge_id   text,
       event_time timestamp,
       door       text
   );
   ```

   To test each path, add a few rows before the run:
   - an existing employee with a different site, to test MOVE
   - an existing employee whose `end_date` in the CSV is in the past, to test LEAVER
   - a `leaver` row with an `end_date` more than 30 days ago, plus some `badge_events` rows, to test the deletes

4. **Start a local mail catcher** in a second terminal:

   ```bash
   pip install aiosmtpd
   ```

   ```bash
   python3 -m aiosmtpd -n -l localhost:1025
   ```

5. **Run the copy against a copy of the sample data.** Edit the `end_date` values in your copy as needed:

   ```bash
   cp scripts/legacy/sample_hr_staff_export.csv /tmp/acs-test/test_export.csv
   ```

   ```bash
   ACS_DB_PASS='<test password>' perl /tmp/acs-test/hr_access_sync.pl /tmp/acs-test/test_export.csv
   ```

6. **Check the result.** Compare the email and stdout with the `badges` and `badge_events` tables. With `rollback`, the tables should be unchanged. With `commit`, they should match the report.

Note: every `end_date` in `sample_hr_staff_export.csv` is in 2027. On any earlier date, a run with the unedited sample produces no LEAVER lines.
