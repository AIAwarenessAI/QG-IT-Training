# cert renewal - portal (my notes)

Quellmoor Group (fictional) · Training exercise · Lesson: Turn tribal knowledge into runbooks
Engineer's own notes, copied as written. The shell history is in QG_Shell_History.txt.

---

portal TLS cert renewal - once a year, around Feb/March. last done 3 March 2026 (me). next due before 30 March 2027.

- new cert comes from the CA as a .pfx via the security team (ask in #security, they send a link that expires in 24h)
- password for the pfx comes separately (phone/Teams call, never email)
- import into key vault kv-portal-prod, name portal-tls - creates a new version, keep the old one!!
- then the k8s secret in namespace portal needs updating - secret name portal-tls, type tls
- pull cert + key out of KV, convert, update secret (see history)
- ingress picks it up but sometimes doesn't - reload the ingress controller to be sure
- check with openssl from outside, look at notAfter date
- check the portal in a browser, padlock > cert > valid to
- tell service desk it's done

gotchas
- the pfx password has special chars, quote it
- do the KV access policy thing first or the import fails (did it in the portal last time)
- don't delete the old KV version for a week in case we need to roll back
- ingress-nginx is in namespace ingress-basic, not kube-system

---

Fictional training material – Quellmoor Group (fictional). Names, vaults and namespaces are invented.
