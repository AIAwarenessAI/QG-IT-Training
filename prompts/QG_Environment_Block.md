# Environment block

Quellmoor Group (fictional) · Training exercise · Lesson: Prompts with environment context

Paste this block above any technical question about the portal API servers. Change the values to match the system you're asking about.

---

```
ENVIRONMENT
- OS: Red Hat Enterprise Linux (RHEL) 9.4
- System: Quellmoor Connect building portal, API tier (host qg-portal-api-02)
- Service: systemd unit qg-portal-api (Java 17 application, runs as user qgportal)
- Environment: PRODUCTION
- Change window: CLOSED (no changes, restarts or kills until the next approved window)
- Access: read-only investigation only

CONSTRAINTS
- Don't stop, restart or kill any process or service.
- Don't edit, move or delete any file.
- Use tools installed by default on RHEL 9 (for example ss, systemctl, journalctl, lsof if present).

OUTPUT
- Give commands one per line, each with a one-line explanation of what it shows.
- Say which commands need sudo.
- If the answer needs a change, describe it for a change request instead of giving the command.
```

---

Fictional training material – Quellmoor Group (fictional). Hostnames and user names are invented.
