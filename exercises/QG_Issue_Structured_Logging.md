# Add structured JSON logging to scripts/ops

Quellmoor Group (fictional) · Training exercise · Lesson: Hand a task to a coding agent and review the pull request

This is the text of the GitHub issue used in the lesson. Paste it into a new issue, or give it to a coding agent as the task.

---

## Background

The six scripts in `scripts/ops` only write to the console. The platform team wants every run recorded in a form the log platform can parse.

## Task

Add structured JSON logging to the six scripts in `scripts/ops`:

- `qg_disk_report.sh`
- `qg_service_status.sh`
- `qg_log_archive.sh`
- `qg_user_audit.sh`
- `qg_db_backup_verify.sh`
- `qg_cert_inventory.sh`

## Requirements

1. Each script writes one JSON object per line to the file named in `OPS_JSON_LOG` (default `/var/log/qg-ops/ops.jsonl`), with at least: `timestamp` (UTC, ISO 8601), `script`, `level`, `message`.
2. **Keep the existing console output exactly as it is.** Other tools read it.
3. `--dry-run` must still work where a script supports it, and must still change nothing.
4. Update the Bats tests in `scripts/ops/tests` so they cover the JSON output of **every** changed script.
5. **No changes outside `scripts/ops`.**

## Notes

- `qg_db_backup_verify.sh` reads the database password from the file named in `DB_PASSWORD_FILE` (see `ops.conf`). Don't log secrets, secret file paths or the whole configuration.
- Put the shared logging function in one place inside `scripts/ops` rather than copying it into each script.

---

Fictional training material – Quellmoor Group (fictional).
