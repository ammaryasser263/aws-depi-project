# DEPI Enterprise Multi-AZ AWS Cloud Security & Incident Response Architecture

[![Live Interactive Dashboard](https://img.shields.io/badge/Live_Demo-GitHub_Pages-38bdf8?style=for-the-badge&logo=githubpages&logoColor=white)](https://ammaryasser263.github.io/aws-depi-project/)
[![AWS Region](https://img.shields.io/badge/AWS_Region-us--east--1-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](#verified-live-telemetry-summary)
[![Infrastructure as Code](https://img.shields.io/badge/CloudFormation-3_IaC_Stacks-22c55e?style=for-the-badge&logo=amazoncloudformation&logoColor=white)](#repository-structure)
[![Zero-Cost Audit](https://img.shields.io/badge/Zero--Cost_Teardown-15%2F15_Verified-10b981?style=for-the-badge)](#zero-cost-teardown-verification)

> **Digital Egypt Pioneers Initiative (DEPI) — AWS Security Cloud Computing Track**  
> An end-to-end, production-grade Multi-AZ AWS cloud security architecture built entirely via **3 CloudFormation stacks**, validated against live Layer-7 attacks, micro-segmentation tests, Nitro VXLAN Traffic Mirroring, Amazon Athena SQL threat hunting, and a real **zero-downtime Incident Response containment drill (`INC-2026-001`)**.

👉 **[Launch the Interactive Architecture & IR Replay Dashboard](https://ammaryasser263.github.io/aws-depi-project/)**

---

## Executive Highlights (Live Verified in `us-east-1`)

| Metric | Verified Result | AWS Proof Source |
| :--- | :--- | :--- |
| **Infrastructure-as-Code** | **3 CloudFormation Stacks** (`CREATE_COMPLETE`) | `depi-stack1-core`, `depi-stack2-edge-hybrid`, `depi-stack3-soc` |
| **Defense-in-Depth Network** | **8 Subnets • 7 Chained SGs • 3 Stateless NACLs** | `vpc-0ccc252f51399d53d` (`10.0.0.0/16`) |
| **Edge WAF & OAC Protection** | **403 Blocked** (SQLi, XSS, 20/20 Flood, Direct S3) | `depi-waf-acl-edge-prod` & CloudFront `E16RR6M1V2GLGW` |
| **SOC Telemetry Analyzed** | **25,198 VPC Flows** (`22,635 ACCEPT` / `2,563 REJECT`) | Amazon Athena (`depi_soc_db.vpc_flow_logs`) |
| **Packet-Level Visibility** | **8 Mirrored VXLAN Packets** (`VNI 100`, 0 dropped) | Nitro Traffic Mirroring `tms-0eb3d11de06823091` |
| **Incident Response MTTR** | **3-Second Containment → Forensic Snapshot Gap** | CloudTrail (`22:31:44Z` → `22:31:47Z`) |
| **High Availability Failover** | **0 ms Service Downtime** during IR Quarantine | Multi-AZ ALB failover to `us-east-1b` (`0.93–4.06 ms` RDS) |
| **FinOps Hygiene** | **15 / 15 Billable Resources Verified Deleted** | Automated `cleanup_all.sh` Zero-Cost Audit |

---

## Architecture Topology

```mermaid
flowchart TB
    subgraph EDGE["Zone 1: Global Edge Perimeter (Stack 2 — M4 & M5)"]
        USR["Internet Clients & Attack Vectors"] --> R53["Route 53 Health Check<br/>Healthy (4 Regions)"]
        R53 --> WAF["AWS WAFv2 (Global)<br/>6 Managed Rules + 100/5m Rate Limit"]
        WAF --> CF["Amazon CloudFront CDN<br/>E16RR6M1V2GLGW • HSTS/CSP"]
        CF -->|"/static/* (SigV4 OAC)"| S3OAC["Private S3 Origin<br/>Direct Access: 403"]
    end

    subgraph CORE["Zone 2: Core Multi-AZ VPC — 10.0.0.0/16 (Stack 1 — M1 & M2)"]
        CF -->|"Prefix List pl-3b927c52<br/>X-Origin-Verify: [REDACTED]"| ALB["Multi-AZ Public ALB<br/>10.0.1.9 & 10.0.2.246"]
        ALB --> APPA["AppEc2A (us-east-1a)<br/>10.0.11.211 • SSM Only"]
        ALB --> APPB["AppEc2B (us-east-1b)<br/>10.0.12.171 • SSM Only"]
        APPA -->|"Chained SG: 3306 (0.02s)"| RDS[("Multi-AZ Encrypted RDS MySQL<br/>10.0.21.209 • Isolated Tier")]
        APPB -->|"Chained SG: 3306"| RDS
        APPA -.->|"VXLAN UDP 4789 • VNI 100"| SENSOR["SecOps Sensor (us-east-1b)<br/>10.0.12.96 • RDS Blocked"]
        APPA --> VPCE["PrivateLink Endpoints<br/>S3 Gateway + KMS Interface"]
    end

    subgraph HYBRID["Zone 3: Hybrid Connectivity (Stack 2 — M3)"]
        CORE <-->|"Active pcx-0dff58b8..."| PEER["Partner Peer VPC<br/>10.1.0.0/16"]
        CORE <-->|"Transit Gateway Hub"| TGW["TGW + Site-to-Site IPsec VPN<br/>On-Prem HQ 192.168.0.0/16"]
        CVPN["AWS Client VPN (mTLS)<br/>172.16.0.0/22"] --> APPA
    end

    subgraph SOC["Zone 4: SOC, Threat Hunting & IR (Stack 3 — M6)"]
        CORE -->|"Dual VPC Flow Logs"| FLOG["S3 Archival + CloudWatch Logs<br/>/depi/vpc/flow-logs"]
        FLOG --> ATHENA["Amazon Athena SQL<br/>22,635 ACCEPT / 2,563 REJECT"]
        FLOG --> ALARM["CloudWatch Security Alarm<br/>State: ALARM (4.0 >= 1.0)"]
        APPA -.->|"INC-2026-001 (0/0 SG)"| SNAP["Encrypted EBS Forensic Snapshot<br/>snap-05325b5d905ed9778"]
    end
```

---

## Team Ownership Matrix (Roles M1 – M6)

| Role | Engineer | Owned AWS Services | Verified Live Proof |
| :--- | :--- | :--- | :--- |
| **M1** | **Ammar Yaser** | Multi-AZ VPC, 8 Tiered Subnets, 4 Route Tables, NAT GW, S3 Gateway & KMS Interface Endpoints | Isolated DB Route Table (`10.0.0.0/16 local` only), private backbone AWS API traffic |
| **M2** | **Mohammed Sameh** | Multi-AZ ALB, Private EC2 (Zero SSH / SSM), Multi-AZ Encrypted RDS, 7 Chained SGs, 3 NACLs | `App → RDS:3306` (`0.02s`) vs. `Sensor → RDS:3306` (`TIMEOUT`), ALB locked to `pl-3b927c52` |
| **M3** | **Faris Deyaa** | Transit Gateway Hub, VPC Peering, Customer GW + Site-to-Site IPsec VPN, mTLS Client VPN | Active VPC Peering (`10.1.0.0/16`), TGW Hub + On-Prem VPN (`192.168.0.0/16`), Client VPN (`172.16.0.0/22`) |
| **M4** | **Mohammed Khaleel** | CloudFront CDN, Private S3 OAC, Security Response Headers Policy, Route 53 Health Check | S3 OAC `200 Hit` vs. Direct S3 `403`, HTTP→HTTPS `301`, HSTS/CSP/DENY headers, 4-region `Healthy` |
| **M5** | **Ahmed Sobhey** | AWS WAFv2 (Global), 6 AWS Managed Rule Groups, Rate-Limit Rule (`100/5min`), WAF CW Logging | Verified `403` blocks on SQLi, XSS, and HTTP Flood (`20/20` blocked after burst) |
| **M6** | **Ammar Yaser** | Dual VPC Flow Logs, Nitro VXLAN Traffic Mirroring, Amazon Athena SQL, CW Alarm, IR Forensics | 8 VXLAN `VNI 100` packets (`0` dropped), 3s Quarantine + Encrypted EBS Snapshot, `25,198` Athena flows |

---

## Live Security Verification & Threat Hunting Results

### 1. Edge Defense & Zero-Trust Micro-Segmentation

| Security Control Tested | Test Vector / Command | Observed Result |
| :--- | :--- | :--- |
| **CloudFront S3 OAC** | `GET https://d38gpvd42cn0kx.cloudfront.net/static/banner.html` | `HTTP/2 200` (`x-cache: Hit from cloudfront`) |
| **Direct S3 Bypass** | Direct S3 bucket object URL | `HTTP 403 AccessDenied` |
| **Direct ALB Bypass** | Direct HTTP request to ALB DNS bypassing CloudFront | `HTTP 000 Timeout` (Prefix List `pl-3b927c52` + Default `403`) |
| **AWS WAFv2 SQLi & XSS** | SQLi (`1' OR '1'='1`) & XSS payloads via portal | `HTTP 403 Blocked` (`AWSManagedRulesSQLi` & `CommonRuleSet`) |
| **AWS WAFv2 Rate Limit** | 120-request burst + 20-request follow-up (`>100 / 5 min`) | `20 / 20` follow-up requests blocked (`HTTP 403`) |
| **Chained SG (Positive)** | SSM `nc -zv 10.0.21.209 3306` from `AppEc2A` | `Connected in 0.02 seconds` |
| **Chained SG (Negative)** | SSM `nc -zv 10.0.21.209 3306` from `SensorEc2` | `TIMEOUT` — Blocked by `sg-054124abee8835402` |

### 2. Incident Response Containment Drill (`INC-2026-001`)

1. **`22:31:37 UTC` — Deep Packet Inspection:** SecOps Sensor (`i-0f523647741bbb115`) captured **8 live VXLAN packets (`VNI 100`, UDP 4789)** mirrored from `AppEc2A` (`eni-095c39138e59cfba3`) with **0 kernel drops**.
2. **`22:31:44 UTC` — Network Quarantine (`ModifyInstanceAttribute`):** `AppEc2A` (`i-01d4395b436c650b8`) was dynamically swapped to `depi-sg-ir-quarantine` (`sg-05b8e31e1f047545a` — **0 Inbound / 0 Outbound**) while kept **running** to preserve volatile RAM.
3. **`22:31:47 UTC` — Forensic Disk Snapshot (`CreateSnapshot` — +3s):** Created encrypted EBS snapshot `snap-05325b5d905ed9778` from root volume `vol-025250a2dd58d2971` (`completed 100%`, `Encrypted: True`, tagged `IncidentID=INC-2026-001`).
4. **`22:32:34 UTC` — Zero-Downtime Multi-AZ Failover:** ALB marked `AppEc2A` `unhealthy (Target.Timeout)` and routed **100% of live traffic (4/4 requests)** to `AppEc2B` (`us-east-1b`, `10.0.12.171`) with RDS latencies between `0.93 ms` and `4.06 ms`.
5. **Post-Containment Detection & Athena Hunting:** CloudWatch Alarm `depi-soc-rejected-traffic-alarm` entered **`ALARM`** (`4.0 >= 1.0`), and Amazon Athena SQL confirmed **152 ALB REJECT flows** (`83` + `69`) and **40 outbound REJECT flows** (`24` HTTPS + `16` NTP) blocked on the quarantined host.

---

## Repository Structure

```text
aws-depi-project/
├── index.html                        # Interactive GitHub Pages Architecture & IR Replay Dashboard
├── README.md                         # Executive documentation, topology, and verified metrics
├── infrastructure/                   # 3-Stack CloudFormation IaC Templates
│   ├── stack1_core.yaml              # M1 & M2: Multi-AZ VPC, 8 Subnets, 7 SGs, 3 NACLs, ALB, EC2, RDS
│   ├── stack2_edge_hybrid.yaml       # M3, M4 & M5: CloudFront OAC, WAFv2, Route 53, TGW, Peering, VPNs
│   └── stack3_soc.yaml               # M6: Dual VPC Flow Logs, Traffic Mirroring, CloudWatch Alarm
├── scripts/                          # Automated Deployment, Verification & Teardown Scripts
│   ├── verify_stage2.sh              # Edge headers, Multi-AZ telemetry, Route 53 & WAF rate-limit tests
│   ├── run_stage3_partB_ir.sh        # SSM micro-segmentation, VXLAN tcpdump, IR quarantine & EBS snapshot
│   ├── run_stage3_partB_athena.sh    # Athena SQL threat hunting, CloudTrail lookup & telemetry export
│   └── cleanup_all.sh                # Complete reverse-order stack deletion & 15-point Zero-Cost Audit
└── evidence/                         # Sanitized AWS Telemetry & Console Verification Proof
    ├── depi_real_telemetry.json      # Exported verified resource IDs & metrics
    ├── logs/                         # Redacted CloudShell verification outputs
    └── screenshots/                  # 49 AWS Console & Live Portal verification screenshots (01–49)
```

---

## Zero-Cost Teardown Verification

Following full evidence archival, `cleanup_all.sh` emptied all versioned S3 buckets, dropped the Athena database, deleted the forensic EBS snapshot and ACM certificate, tore down all 3 CloudFormation stacks in reverse dependency order (`Stack 3 → Stack 2 → Stack 1`), and verified **0 remaining billable resources** in `us-east-1`:

- Active CloudFormation Stacks: `0` | Running EC2 Instances: `0` | RDS Instances: `0`
- NAT Gateways: `0` | Elastic IPs: `0` | Application Load Balancers: `0` | VPC Endpoints: `0`
- Transit Gateways: `0` | Site-to-Site VPNs: `0` | Client VPN Endpoints: `0`
- EBS Snapshots: `0` | CloudFront Distributions: `None` | WAF WebACLs: `0` | Route 53 Health Checks: `0` | Project S3 Buckets: `0`

---

## Security & Public Portfolio Hygiene

- All sensitive origin verification tokens (`X-Origin-Verify`) are masked as `[REDACTED]` across documentation, frontend code, and published logs.
- No AWS access keys, private certificates, or database credentials are stored in this repository.
- **Production Hardening Roadmap:** Execute IR playbooks via a dedicated least-privilege IAM `IR-Responder-Role` (hardware MFA enforced on root), automate quarantine via **EventBridge + AWS Lambda**, and manage origin header rotation via **AWS Secrets Manager**.
