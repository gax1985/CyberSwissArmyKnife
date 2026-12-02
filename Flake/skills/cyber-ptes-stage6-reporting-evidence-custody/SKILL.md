---
name: cyber-ptes-stage6-reporting-evidence-custody
description: "PTES Stage 6: Technical & Executive Reporting, CVSS Scoring, and Dual-Presence Evidence Unsealing operational runbook."
---

# PTES Stage 6: Executive Reporting & Evidence Unsealing

## 1. Overview & Stage Scope
Stage 6 synthesizes technical telemetry from all prior phases into actionable, business-oriented deliverables:
1. **Executive Summary**: High-level risk posture, financial impact, and strategic remediation recommendations for executive leadership.
2. **Technical Findings Ledger**: Detailed walkthroughs, CVSS v3.1 vector strings, exact reproduction steps, and tactical patch guidance.
3. **Dual-Presence Evidence Verification**: Formal unsealing of captured evidence in front of the client's CISO and data security committee.

### Primary Persona Alignment
- **Persona**: `cyber-forensics.md` & `stasi-cyber-osint.md`
- **Pod**: `hermes-reporting`

---

## 2. Standard Operating Procedures (SOP)

### A. Dual-Presence Evidence Unsealing
During the formal client debriefing:
```bash
# Unseal dual-custody evidence in joint presence with client security officers
evidence-vault unseal evidence_capture.vault /path/to/operator_key.txt /path/to/client_ciso_key.txt ./verified_evidence_output.dump
```

### B. Report Generation Template
```markdown
# 🛡️ Executive Penetration Testing & Forensic Audit Report

## 1. Executive Summary
- **Overall Posture**: High Risk (Critical perimeter path identified)
- **Primary Attack Vector**: Unauthenticated Remote Code Execution on legacy portal.
- **Immediate Strategic Action**: Isolate legacy subnet and mandate MFA on external gateways.

## 2. Vulnerability Findings & CVSS Matrix
| Finding ID | Title | Severity | CVSS v3.1 | Status |
| :--- | :--- | :--- | :--- | :--- |
| VULN-01 | Apache Path Traversal | Critical | 9.8 | Verified |
| VULN-02 | SMB Signing Disabled | Medium | 5.9 | Verified |
```
