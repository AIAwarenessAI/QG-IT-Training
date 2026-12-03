# Incident evidence pack: Quellmoor Connect portal outage, 12 March 2027

Quellmoor Group (fictional) · Training exercise · Lessons: Build and test root-cause hypotheses; Run a blameless post-incident review

Incident: INC-48213 · Status at time of writing: service restored, review pending · All times UTC

## 1. Triage summary

- 09:41 Portal API starts returning errors. Customers can't load sites, alarms or reports.
- 09:41:07 First database connection pool error ("too many connections") in the portal API log.
- 09:41:30 First HTTP 503 from the portal API. From then on, thousands of 503 and timeout errors.
- 09:44 Autoscaler adds three more portal API pods (3 to 6).
- 09:58 A rolling restart is tried. Errors stop for about two minutes, then return at 10:00.
- 10:21 Service restored after rollback to release 4.17.3 (rollback approved 10:14).
- Customer impact: Quellmoor Connect unavailable for all customers, 09:41 to 10:21.

## 2. Deployment record

- 09:38 Argo CD sync: `qg-portal-api` release **4.18.0** (previous 4.17.3). Change CHG-21177, standard change, peer reviewed.
- Release notes for 4.18.0: "Report export performance; Helm chart tidy-up."

## 3. Deployment diff (`charts/qg-portal-api/values.yaml`, 4.17.3 → 4.18.0)

```diff
 database:
   host: pg-portal-prod-01.int.quellmoor.example
   port: 5432
   name: connect
-  poolSize: 50
-  minIdle: 10
+  poolSize: 5
+  minIdle: 2
   connectionTimeoutMs: 30000
 reports:
-  exportBatchSize: 500
+  exportBatchSize: 2000
```

## 4. Database metrics (pg-portal-prod-01)

| Time (UTC) | Active connections, role portal_app | Role limit | CPU | Notes |
|---|---|---|---|---|
| 09:35 | 9 | 15 | 22% | Normal |
| 09:40 | 11 | 15 | 24% | Normal |
| 09:41 | 15 | 15 | 25% | **Role connection limit reached**; "too many connections" errors start |
| 09:45 | 15 | 15 | 23% | Six pods, each trying to open new connections |
| 10:00 | 15 | 15 | 21% | Still at the limit after the restart |
| 10:20 | 9 | 15 | 20% | After rollback |

The database itself was healthy: CPU, memory, disk and replication were normal throughout.

## 5. Kubernetes node metrics (aks-portal-prod, user node pool)

- Node CPU 35-48% throughout, memory 52-61%. No node pressure, no evictions, no failed probes on the nodes themselves.

## 6. Certificate warnings

- All day, every five minutes: "upstream certificate for reports.int.quellmoor.example expires in 18 days". These warnings started on 23 February 2027 and are unrelated to the outage (the certificate is valid until 30 March 2027).

## 7. Other changes the same morning

- **09:20 CHG-20931**: DNS TTL change for `status.quellmoor.example` (the public status page), from 3600 to 300 seconds. Completed 09:20:14. No other records changed. No DNS resolution errors appear in any log.

## 8. Open questions

- Why did 4.18.0 change the pool size?
- Why did scaling out make things worse?
- Why did it take until 10:02 for anyone to suspect the deployment?

---

Fictional training material – Quellmoor Group (fictional). Names, hosts and figures are invented.
