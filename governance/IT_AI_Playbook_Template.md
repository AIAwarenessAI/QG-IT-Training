# IT team AI playbook (template)

Quellmoor Group (fictional) · Training exercise · Lesson: Build your IT team's AI playbook

Keep each section to one screen. Review the playbook every three months.

---

## 1. Approved tools by task

| Task | Chat assistant | Editor assistant | Coding agent |
|---|---|---|---|
| Explain an error, draft a message | ✓ | | |
| Write or change one script | | ✓ | |
| Multi-file change with tests | | | ✓ (pull request only) |

*Fill in:* the approved tool names for your team.

## 2. Data rules

- **Never:** passwords, keys, tokens, connection strings, personal data, customer data.
- **Mask first:** internal hostnames, IP addresses, user names.
- **OK:** masked logs, configuration without secrets, public documentation.

## 3. Verify before you run

1. Read every command. 2. Check it against the vendor's documentation. 3. Run it in a sandbox or with WhatIf / dry run. 4. Peer review. 5. Run in the change window.

## 4. Agent permission rules

- Least privilege, scoped to named repositories or resources.
- Agents open pull requests; people review and merge.
- No agent changes production without a reviewed pull request.
- Every agent action is logged.

## 5. Prompt snippets

- **Environment block:** OS and version, system, environment, change window, access level, output format.
- **Review:** "Review this for destructive or unsafe patterns. Quote the line, explain the risk, give a safer version."
- **Runbook:** "Write numbered steps with exact commands and expected output. Mark anything you inferred."
- **Outage update:** "Under 80 words. What's affected, what we're doing, next update time. No cause or fix time unless confirmed."

## 6. Escalation contacts

| Topic | Contact |
|---|---|
| Data or secret pasted into an AI tool | Security team |
| New AI tool request | IT director |
| Agent permissions | Platform lead and security team |

---

## Worked example: Quellmoor Group (fictional)

- **Tools:** Microsoft 365 Copilot (all staff), GitHub Copilot Business (engineers), ChatGPT Enterprise including Codex (IT and engineering), Claude Team including Claude Code (platform team). No other AI tools approved.
- **Data:** logs are masked with the team's masking script before any AI use; secrets found in a log are rotated, not just deleted.
- **Agents:** GitHub App per team, three repositories each, pull requests only; actions logged to the security log store.
- **Change control:** standard changes pre-approved; normal changes need a ticket, peer review, rollback plan and CAB approval.
- **Escalation:** security team (security incidents), IT director (new tools), platform lead (agent permissions).

## 90-day plan

| Weeks | Action | Owner (role) | Measure |
|---|---|---|---|
| 1-2 | Publish the playbook; brief every team | IT director | All teams briefed |
| 3-6 | Masking script and environment blocks in the shared repository | Infrastructure lead | Used in 80% of AI-assisted incidents |
| 7-10 | Coding agent pilot on three repositories with GitHub App permissions | Platform lead | Pull requests reviewed within one working day |
| 11-13 | Review: what worked, what to change; update the playbook | IT director | Playbook version 2 |

---

Fictional training material – Quellmoor Group (fictional).
