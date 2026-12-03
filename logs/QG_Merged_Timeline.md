# Merged incident timeline: INC-48213, Quellmoor Connect portal outage, 12 March 2027

Quellmoor Group (fictional) · Training exercise · All times UTC · S = system log, H = incident channel (roles only)

| Time (UTC) | Type | Source / role | Event |
|---|---|---|---|
| 09:38:12 | S | Portal API | Argo CD sync started, release 4.18.0 |
| 09:38:26 | S | Portal API | New pods start with HikariCP maximumPoolSize=5 |
| 09:38:56 | S | Portal API | Argo CD sync finished, healthy |
| 09:41:06 | S | PostgreSQL | FATAL too many connections for role portal_app |
| 09:41:08 | S | Portal API | Database connection pool timeout |
| 09:41:30 | S | Portal API | First HTTP upstream timeout |
| 09:41:40 | S | Load balancer | Backends .11 and .12 DOWN, HTTP 503 |
| 09:42 | H | Monitoring | P1 alert: API 5xx rate 87%, pool-api 3/3 members DOWN |
| 09:44 | H | On-call engineer | Acknowledged; portal login page spins |
| 09:44:02 | S | Azure activity | Node pool scaled from 3 to 4; portal API 3 to 6 replicas |
| 09:44:30 | S | PostgreSQL | Role connection limit reached, 15 of 15 |
| 09:46 | H | On-call engineer | Pods up and passing liveness; 503s and timeouts in API log |
| 09:47 | H | Service desk manager | 14 customer calls, logged under INC-48213 |
| 09:49 | H | Infrastructure lead | Nodes fine, CPU under 50%; autoscaler now 6 replicas |
| 09:50 | H | Incident manager | Takes the incident; customer facts for the 09:50 update |
| 09:53 | H | Head of Platform | Asks whether the 09:20 DNS change (CHG-20931) is the cause |
| 09:55 | H | On-call engineer | DNS resolves fine from pods and outside |
| 09:57:38 | S | Azure activity | Kubernetes rollout restart |
| 09:58 | H | On-call engineer | Restart appeared to work |
| 10:00 | H | Service desk manager | Customers still calling; portal spinning again |
| 10:01 | H | On-call engineer | Errors back; restart helped for a minute or two |
| 10:02 | H | Senior sysadmin | DB pool "too many connections" before the 503s; asks about the 4.18.0 pool settings |
| 10:05 | H | On-call engineer | 4.18.0 values.yaml has poolSize 5 (was 50); scaling out makes it worse |
| 10:09 | H | On-call engineer | Proposes rollback to 4.17.3 (about five minutes) |
| 10:14 | H | Incident manager | Rollback approved |
| 10:16:27 | S | Azure activity | Rollback to release 4.17.3 |
| 10:21 | H | On-call engineer | 3 of 3 pods ready, error rate 0%, portal loading |
| 10:22 | H | Incident manager | Service restored at 10:21; watching for 30 minutes |
| 10:52 | H | Incident manager | No errors for 30 minutes; incident resolved; review Monday |

Fictional training material – Quellmoor Group (fictional).
