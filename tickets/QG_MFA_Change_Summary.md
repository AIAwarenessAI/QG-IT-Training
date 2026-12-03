# Technical change summary: SMS sign-in codes retired

Quellmoor Group (fictional) · Training exercise · Lesson: Write user communications for changes and outages

Change CHG-22408 · Owner: Identity team · CAB approved

- **What:** SMS (text message) as a multi-factor authentication (MFA) method will be **disabled** in the Entra ID authentication methods policy. Microsoft Authenticator (push notification or number matching) becomes the only standard method. FIDO2 security keys stay available for exception groups.
- **When:** **2 June 2027 at 06:00 UTC.**
- **Who:** All staff in Hamburg, Toronto and Singapore. Conditional access policy CA-012 (Require MFA - all users) will require Authenticator after the change.
- **Action for users:** register **Microsoft Authenticator** before the deadline at **aka.qg/mfa**. Users without Authenticator registered after the deadline will be blocked at sign-in until the service desk helps them register.
- **Excluded:** **Contractors are excluded until July** (group GRP-Contractors-All is out of scope of this change; a separate change will follow).
- **Support:** service desk **extension 4400** (servicedesk@quellmoor.example).
- **Technical detail:** registration campaign enabled from 3 May 2027 (nudge at sign-in, snooze 3 days); SMS removed from the authentication methods policy at the change time; report "Authentication methods activity" reviewed weekly by the identity team.

---

Fictional training material – Quellmoor Group (fictional).
