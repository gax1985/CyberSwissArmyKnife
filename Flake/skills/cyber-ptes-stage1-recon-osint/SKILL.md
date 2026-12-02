---
name: cyber-ptes-stage1-recon-osint
description: "PTES Stage 1: Passive Reconnaissance, OSINT Footprinting, and Target Surface Mapping operational runbook."
---

# PTES Stage 1: Passive Reconnaissance & OSINT Intelligence

## 1. Overview & Stage Scope
Stage 1 of the Penetration Testing Execution Standard (PTES) focuses entirely on **passive information gathering** without triggering intrusion detection alarms on target systems.

### Primary Persona Alignment
- **Persona**: `cyber-recon.md` (Oberst Viktor Krause / Taurus ♉)
- **Pod**: `hermes-recon` (K3s namespace `pentest-fleet`)
- **Key Mandate**: Exhaust public records, CT logs, and passive repositories before transmitting packets to target boundaries.

---

## 2. Standard Operating Procedures (SOP)

### A. Subdomain & Perimeter Enumeration
```bash
# 1. Certificate Transparency Log Querying
curl -s "https://crt.sh/?q=%25.example.com&output=json" | jq -r '.[].name_value' | sort -u > subdomains_crt.txt

# 2. Passive Subdomain Aggregation
subfinder -d example.com -silent -o subdomains_subfinder.txt
amass enum -passive -d example.com -o subdomains_amass.txt

# Merge and deduplicate
cat subdomains_*.txt | sort -u > target_subdomains.txt
```

### B. ASN, IP Block & BGP Mapping
```bash
# ASN identification via WHOIS
whois -h whois.radb.net -- "-i origin AS12345" | grep -Eo "([0-9.]+){4}/[0-9]+" | sort -u > ip_blocks.txt
```

### C. Public Repository & Leak Scraping
```bash
# Scan repositories for leaked API tokens or credentials
gitleaks detect --source ./target-repo --verbose
```

---

## 3. Evidence Packaging & Stage Handoff
All mapped assets (domains, IPs, ASN blocks) are saved into volatile RAM:
`/run/pentest/data/stage1_recon_surface.json`

### Agent2Agent (A2A) Delegation:
Send task completion to `hermes-vuln`:
```json
{
  "jsonrpc": "2.0",
  "method": "tasks/create",
  "params": {
    "stage": "vuln",
    "surface_manifest": "/run/pentest/data/stage1_recon_surface.json"
  }
}
```
