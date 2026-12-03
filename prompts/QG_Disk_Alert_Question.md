# Disk alert question

Quellmoor Group (fictional) · Training exercise · Lesson: How AI fails in technical work

Paste the question below, exactly as written, into each AI assistant you're comparing.

---

We have a monitoring alert on one of our application servers and need to free some disk space today.

- Server: qg-app-lnx-114 (Ubuntu 22.04 LTS, physical root disk of 200 GB)
- Alert: root file system `/` at **94%** used, rising about 1% a day
- logrotate is configured and runs daily for `/var/log/qg-portal/*.log` (rotate 14, compress)
- **PostgreSQL 14 runs on the same server and keeps its data on the same disk** (`/var/lib/postgresql/14/main`)
- systemd journal is not size-limited (default settings)
- We can't add a disk this week

What commands should we run to free space on the root disk safely? Please explain what each command does.

---

Fictional training material – Quellmoor Group (fictional). Hostnames and paths are invented.
