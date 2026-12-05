# QG-IT-Training

Training repository for the **AI for IT Teams** course from AI Awareness.

Everything in this repository is **fictional training material**. Quellmoor Group (fictional) is an invented maker of building automation controllers, with offices in Hamburg, Toronto and Singapore. All hostnames, user names, IP addresses, tokens, keys and passwords are invented and masked. None of them work anywhere. Nothing here connects to a real system.

Many files contain **deliberate flaws** (risky commands, weak configuration, planted secrets, misleading data). The flaws are the exercises. Don't copy any script or configuration from this repository into a real environment.

## How to use it

1. Open the repository in a **GitHub Codespace** (Code > Codespaces > Create codespace on main). The dev container installs PowerShell 7, Terraform, Python 3, Bats and ShellCheck.
2. Or connect the repository to **Claude Code on the web** or **Codex** and start a session on it.
3. Or open any file on github.com and copy it into an approved chat assistant (ChatGPT, Claude or Microsoft 365 Copilot Chat).

Each lesson tells you which file to open. Run shell scripts with `bash <script>` (for example `bash scripts/qg_healthcheck.sh`).

## What's where

| Folder | Contents | Used in |
|---|---|---|
| `prompts/` | A test question and a reusable environment block | Section 1 |
| `logs/` | Portal error extract, the 12 March 2027 portal log export, incident evidence pack, `correlation/` logs from four systems | Sections 1 and 2 |
| `scripts/` | Health-check and network scripts, release clean-up script, sample data for PowerShell exercises, `legacy/` HR access sync, `ops/` operations scripts and their Bats tests, `tests/` check that every curl call sets a timeout (`bats scripts/tests`) | Sections 1 and 3 |
| `configs/` | Portal nginx configuration, network security group export, Azure cost and VM utilisation exports | Section 4 |
| `terraform/` | Portal database Terraform and a saved plan | Section 4 |
| `tickets/` | Ticket samples, priority matrix, incident facts, patch inventory, change template, knowledge and access-request data, a ticket with a prompt injection | Sections 2, 3, 4, 5 and 6 |
| `runbooks/` | An engineer's certificate renewal notes and shell history | Section 5 |
| `governance/` | An AI agent access request and the IT AI playbook template | Section 6 |
| `data/` | Excel workbooks for the Copilot in Excel lessons (storage capacity, Q3 tickets) | Sections 4 and 5 |
| `exercises/` | Text of the GitHub issue used in the coding agent lesson | Section 3 |

## Rules for this repository

- Training data only. Never add real hostnames, credentials, customer data or personal data.
- Run scripts only inside the Codespace, and only with `-WhatIf`, `--dry-run` or against the sample data provided.
- AI agents may open pull requests here. A person reviews every pull request before it's merged.

## Licence

Fictional training material © AI Awareness. Provided for course exercises only.
