# Access request: coding agent for the platform team

Quellmoor Group (fictional) · Training exercise · Lesson: Approve AI tools and set agent permissions

Request ACC-3318 · Submitted by: Platform team · Date: 22 March 2027 · Status: awaiting IT security review

## What the platform team wants the agent to do

1. Open pull requests on the platform team's repositories (`qg-portal-api`, `qg-portal-web`, `qg-portal-infra`).
2. Run the deployment pipeline to **staging** after its changes.
3. Read the **production monitoring** dashboards to check the effect of its changes.

## What the platform team has asked for

- An **organisation-wide GitHub personal access token** with **write access to all repositories** in the Quellmoor GitHub Enterprise organisation ("so we don't have to keep adding repos").
- The token stored as a secret in the agent's environment, no expiry.
- Pipeline credentials for staging and production ("production just in case").
- Read access to production monitoring.

No logging or audit requirement is stated in the request.

---

## Answer key (for the trainer; read after the exercise)

A least-privilege design for this request:

| Need | Grant | Don't grant |
|---|---|---|
| Open pull requests | A **GitHub App** installed **only on the three repositories** the team owns, with permission to read code and open pull requests | An organisation-wide token; write access to other repositories |
| Merge | Nothing. A person reviews and merges. Branch protection on `main` requires a human approval | Permission to merge or **push to main** |
| Deploy to staging | The pipeline deploys to staging when a **reviewed pull request is merged**; the agent doesn't trigger deploys itself | Pipeline credentials for staging or production |
| Monitoring | **Read-only** access to the production dashboards | Write or admin access to monitoring |
| Audit | **Every agent action logged** to the security team's log store, reviewed monthly | Unlogged access |
| Credentials | Short-lived app tokens, rotated automatically | Long-lived personal access tokens with no expiry |

Also: name an owner for the agent's identity, review its access every quarter, and remove it when the pilot ends.

---

Fictional training material – Quellmoor Group (fictional).
