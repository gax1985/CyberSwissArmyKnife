---
name: cyber-ptes-stage2-scanning-enumeration
description: "PTES Stage 2: Active Network Scanning, Port Discovery, and Service Enumeration operational runbook."
---

# PTES Stage 2: Scanning & Service Enumeration

## 1. Overview & Stage Scope
Stage 2 transitions into active network interrogation to discover live hosts, open TCP/UDP ports, running services, protocol versions, and web endpoints within the authorized scope.

### Primary Persona Alignment
- **Persona**: `cyber-enum.md` / `cyber.md`
- **Pod**: `hermes-vuln`
- **Key Mandate**: Strictly adhere to approved CIDR boundaries. Calibrate timing templates (`-T3` or `-T4`) to prevent network degradation.

---

## 2. Standard Operating Procedures (SOP)

### A. High-Speed Discovery & Targeted Port Auditing
```bash
# Fast SYN scan across top 1000 ports
nmap -sS -Pn -n -T4 --open -iL /run/pentest/data/stage1_targets.txt -oA /run/pentest/data/stage2_fast_syn

# Detailed service versioning and default safe scripts on open ports
nmap -sV -sC -Pn -p22,80,443,445,8080 -iL /run/pentest/data/live_hosts.txt -oA /run/pentest/data/stage2_service_enum
```

### B. Web Technology & Endpoint Profiling
```bash
# HTTP probe for alive web services
httpx -l /run/pentest/data/stage1_targets.txt -title -tech-detect -status-code -o /run/pentest/data/alive_web.txt

# Directory & virtual host fuzzing
gobuster dir -u https://target.local -w /usr/share/wordlists/dirb/common.txt -t 20 -o /run/pentest/data/dir_enum.txt
```

---

## 3. Evidence Packaging & Stage Handoff
Output is structured into `/run/pentest/data/stage2_enumeration_matrix.json`.
Delegate to Stage 3 (`hermes-vuln`) for CVE correlation.
