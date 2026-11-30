# DNS Environment (`dns-box`)

This directory contains the authoritative BIND9 DNS server configuration for `sanitationcompany.local`, running in `dns-container` on `isolated_lab_net`. It publishes the SPF, DKIM, and DMARC TXT records used to verify email authentication defenses.

## Contents
* **`Dockerfile`** – Builds from `ubuntu:22.04`, installs `bind9`, `bind9utils`, `bind9-doc`, and `dnsutils`, copies the BIND9 configuration and zone files into `/etc/bind/`, exposes port `53` (UDP/TCP), and runs `named` in the foreground.
* **`named.conf.local`** – Declares the master DNS zone for `sanitationcompany.local` pointing to `/etc/bind/zones/db.sanitationcompany.local`.
* **`zones/db.sanitationcompany.local`** – Zone file defining `ns1.sanitationcompany.local` along with the domain's email authentication TXT records:
  * **SPF (`@`):** `"v=spf1 ip4:172.20.0.0/16 -all"`
  * **DMARC (`_dmarc`):** `"v=DMARC1; p=quarantine; rua=mailto:dmarc-reports@sanitationcompany.local"`
  * **DKIM (`mail._domainkey`):** RSA public key (`v=DKIM1; k=rsa; p=...`) for selector `mail`.
* **`dkim-public.pem` / `dkim-public.der`** – Exported RSA public key files (PEM and DER formats) for the DKIM keypair.

## Verification
Run `.\demonstration-controller\demo.ps1` (Option `[5]`) or query the live DNS records directly:
```powershell
docker exec dns-container dig "@127.0.0.1" TXT sanitationcompany.local +short
docker exec dns-container dig "@127.0.0.1" TXT mail._domainkey.sanitationcompany.local +short
docker exec dns-container dig "@127.0.0.1" TXT _dmarc.sanitationcompany.local +short
