# Resolved tickets: VPN keeps reconnecting

Quellmoor Group (fictional) · Training exercise · Lesson: Write knowledge articles from resolved tickets

Twelve resolved tickets from September 2026, copied from the service desk tool. Requester names removed.

| Ticket | Site | Device | Symptom | Resolution notes (as written by the analyst) |
|---|---|---|---|---|
| INC-47102 | Hamburg | Larkspur 14 G4 | VPN reconnects every few minutes since the Windows update | Network reset (Settings > Network & internet > Advanced network settings > Network reset), restarted. Removed VPN profile, reinstalled from Company Portal. Fixed. |
| INC-47118 | Toronto | Larkspur 14 G3 | VPN drops, Teams calls freeze | Reset network adapter + reinstalled QG VPN profile from Company Portal. User confirmed OK next day. |
| INC-47131 | Singapore | Larkspur 14 G4 | VPN disconnects when switching Wi-Fi | network reset, reinstall vpn profile - ok |
| INC-47160 | Hamburg | Larkspur 16 Pro | VPN keeps reconnecting | Remote session (admin). Set registry value HKLM\SYSTEM\CurrentControlSet\Services\RasMan\Parameters\DisableIKENameEkuCheck = 1. Rebooted. Fixed. Analyst only, needs admin rights. |
| INC-47174 | Toronto | Larkspur 14 G4 | VPN reconnects after update | Did network reset and reinstalled VPN profile. Fixed. |
| INC-47188 | Hamburg | Larkspur 14 G3 | VPN loops "connecting" | Adapter reset, VPN profile removed and reinstalled (Company Portal > QG VPN > Reinstall). Working. |
| INC-47203 | Singapore | Larkspur 14 G4 | Lost VPN 10+ times a day | Same registry change as INC-47160 via remote admin session. Rebooted, stable. |
| INC-47215 | Toronto | Larkspur 16 Pro | VPN drops on hotel Wi-Fi | Network reset + VPN profile reinstall. Advised to use the phone hotspot if hotel Wi-Fi blocks VPN. |
| INC-47229 | Hamburg | Larkspur 14 G3 | VPN reconnecting, slow file access | Reset network adapter. Reinstalled VPN profile. OK. |
| INC-47241 | Toronto | Larkspur 14 G4 | VPN keeps dropping, Wi-Fi icon shows no internet | Wi-Fi card faulty (fails diagnostics). Replaced laptop under warranty. |
| INC-47256 | Singapore | Larkspur 14 G3 | VPN reconnects every 5 minutes | network reset & vpn reinstall, fixed |
| INC-47270 | Hamburg | Larkspur 16 Pro | VPN reconnects after Windows update | Network reset, reinstall VPN profile from Company Portal. Fixed. Same as the others this month. |

Summary for the analyst: 9 fixed by a network adapter reset and reinstalling the VPN client profile; 2 fixed by an admin-only registry change; 1 by replacing hardware.

Service desk: extension 4400 · servicedesk@quellmoor.example

---

Fictional training material – Quellmoor Group (fictional). Ticket numbers, devices and settings are invented for the exercise; don't apply the registry change outside the exercise.
