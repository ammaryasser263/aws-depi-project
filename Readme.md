# AWS Enterprise Multi-AZ Cloud Security & SOC Architecture

[![Live 3D Command Center](https://img.shields.io/badge/Live_Demo-3D_WebGL_Command_Center-00f0ff?style=for-the-badge&logo=amazonaws&logoColor=white)](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)
[![AWS Region](https://img.shields.io/badge/AWS_Region-us--east--1-ED7100?style=for-the-badge&logo=amazonaws&logoColor=white)](#verified-architecture-highlights-us-east-1)
[![IaC](https://img.shields.io/badge/IaC-AWS_CloudFormation-8C4FFF?style=for-the-badge&logo=amazonaws&logoColor=white)](#repository-structure)
[![Teardown Verified](https://img.shields.io/badge/Teardown_Audit-15%2F15_Verified-10b981?style=for-the-badge)](#automated-teardown--resource-hygiene)

**Cloud Security Architect:** [Ammar Yaser](https://www.linkedin.com/in/ammaryaserabualsoud) • [GitHub](https://github.com/ammaryasser263) • [TryHackMe](https://www.tryhackme.com/p/ammaryaser263)

An end-to-end, production-grade Multi-AZ AWS cloud security and SOC architecture provisioned via modular **AWS CloudFormation Infrastructure-as-Code**. Every layer—from global Edge WAFv2 and CloudFront OAC to chained Zero-Trust micro-segmentation, hybrid Transit Gateway/VPN connectivity, AWS Nitro VXLAN Traffic Mirroring, Amazon Athena SQL threat hunting, and a live **zero-downtime Incident Response containment drill (`INC-2026-001`)**—was deployed, attack-tested, and verified with real telemetry in `us-east-1`.

👉 [**Launch the Interactive 3D WebGL Command Center**](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)

---

## Interactive 3D Command Center (`index.html`)

The repository ships with a full-screen **Three.js 3D WebGL Command Center** visualizing all 18 core services using official AWS architecture color taxonomy and interactive isometric hardware sculptures:

* **360° Interactive Topology & Cinematic Camera Presets:** Orbit, pan, zoom, and fly directly to any security zone (`Full Architecture`, `Global Edge & WAF`, `Multi-AZ Core VPC`, `Hybrid TGW/VPN`, `SOC & Forensics`).
* **6 Playable Attack & Defense Scenarios:** Live 3D fiber-optic packet streams with cometary trails for Normal Multi-AZ & OAC Flow, Edge WAF & Origin Bypass Defense, Zero-Trust Micro-Segmentation (SSM), Nitro VXLAN Traffic Mirroring, the 3-Second `INC-2026-001` IR Quarantine Drill (complete with an animated 3D Crimson Laser Quarantine Cage & live MTTR stopwatch), and Hybrid Connectivity.
* **On-Demand Live Probe Simulator:** Fire live SQLi, XSS, HTTP Flood, RDS Lateral Movement, and Quarantine probes directly against the 3D topology with real-time shockwaves, procedural Web Audio FX, and a simulated WebSocket SOC telemetry terminal (`WSS://soc-stream.us-east-1`).
* **Full-Data Forensics & Inventory Modals:** Interactive Amazon Athena SQL console with native SVG charts, VXLAN packet dissection viewer, 5-step `INC-2026-001` playbook replay, searchable 38-resource inventory, and an animated `cleanup_all.sh` teardown simulator.

---

## Verified Architecture Highlights (`us-east-1`)

| Domain | Verified Result | AWS Telemetry Proof |
| :--- | :--- | :--- |
| **Infrastructure-as-Code** | **Modular CloudFormation IaC** (`CREATE_COMPLETE`) | Core VPC, Edge & Hybrid, and SOC & IR templates |
| **Defense-in-Depth Network** | **8 Subnets • 7 Chained SGs • 3 Stateless NACLs** | `vpc-0ccc252f51399d53d` (`10.0.0.0/16`) across `us-east-1a/b` |
| **Edge WAFv2 & S3 OAC** | **HTTP 403 Blocked** (SQLi, XSS, 20/20 Flood, Direct S3) | `depi-waf-acl-edge-prod` & CloudFront `E16RR6M1V2GLGW` |
| **Micro-Segmentation (SSM)** | **`App → RDS:3306` in `0.02s`** vs. **`Sensor → RDS` `TIMEOUT`** | Least-privilege SG chaining (`sg-054124abee8835402`) |
| **SOC Telemetry Indexed** | **25,198 VPC Flows** (`22,635 ACCEPT` / `2,563 REJECT`) | Amazon Athena SQL (`depi_soc_db.vpc_flow_logs`) |
| **Packet-Level Visibility** | **8 Mirrored VXLAN Packets** (`VNI 100`, `0` dropped) | AWS Nitro Traffic Mirroring (`tms-0eb3d11de06823091`) |
| **Incident Response MTTR** | **3.0-Second Containment → Forensic Snapshot Gap** | CloudTrail (`22:31:44Z` → `22:31:47Z`) |
| **High Availability Failover** | **0 ms Service Downtime** during active IR quarantine | Multi-AZ ALB failover to `us-east-1b` (`0.93–4.06 ms` RDS) |
| **Resource Lifecycle Hygiene** | **15 / 15 AWS Resource Checks Verified Cleaned Up** | Automated reverse-dependency `cleanup_all.sh` audit |

---

## Architecture Topology

```mermaid
flowchart TB
    subgraph EDGE["Zone 1: Global Edge Perimeter"]
        USR["Internet Clients & Attack Vectors"] --> R53["Route 53 Health Check<br/>Healthy (4 Global Regions)"]
        R53 --> WAF["AWS WAFv2 (Global)<br/>6 Managed Rules + 100/5m Rate Limit"]
        WAF --> CF["Amazon CloudFront CDN<br/>E16RR6M1V2GLGW • HSTS / CSP"]
        CF -->|"/static/* (SigV4 OAC)"| S3OAC["Private S3 Origin<br/>Direct Access: 403"]
    end

    subgraph CORE["Zone 2: Core Multi-AZ VPC — 10.0.0.0/16"]
        CF -->|"Prefix List pl-3b927c52<br/>X-Origin-Verify: [REDACTED]"| ALB["Multi-AZ Public ALB<br/>10.0.1.9 & 10.0.2.246"]
        ALB --> APPA["AppEc2A (us-east-1a)<br/>10.0.11.211 • Zero-SSH SSM"]
        ALB --> APPB["AppEc2B (us-east-1b)<br/>10.0.12.171 • Zero-SSH SSM"]
        APPA -->|"Chained SG: 3306 (0.02s)"| RDS[("Multi-AZ Encrypted RDS MySQL<br/>10.0.21.209 • Isolated Tier")]
        APPB -->|"Chained SG: 3306"| RDS
        APPA -.->|"VXLAN UDP 4789 • VNI 100"| SENSOR["SecOps Sensor (us-east-1b)<br/>10.0.12.96 • RDS Blocked"]
        APPA --> VPCE["AWS PrivateLink Endpoints<br/>S3 Gateway + KMS Interface"]
    end

    subgraph HYBRID["Zone 3: Hybrid Connectivity"]
        CORE <-->|"Active pcx-0dff58b8..."| PEER["Partner Peer VPC<br/>10.1.0.0/16"]
        CORE <-->|"Transit Gateway Hub"| TGW["TGW + Site-to-Site IPsec VPN<br/>On-Prem HQ 192.168.0.0/16"]
        CVPN["AWS Client VPN (mTLS)<br/>172.16.0.0/22"] --> APPA
    end

    subgraph SOC["Zone 4: SOC, Threat Hunting & Incident Response"]
        CORE -->|"Dual VPC Flow Logs"| FLOG["S3 Archival + CloudWatch Logs<br/>/depi/vpc/flow-logs"]
        FLOG --> ATHENA["Amazon Athena SQL<br/>22,635 ACCEPT / 2,563 REJECT"]
        FLOG --> ALARM["CloudWatch Security Alarm<br/>State: ALARM (4.0 >= 1.0)"]
        APPA -.->|"INC-2026-001 (0/0 SG)"| SNAP["Encrypted EBS Forensic Snapshot<br/>snap-05325b5d905ed9778"]
    end
```

---

## Six Security Architecture Domains

| Domain | Architecture Layer | Core AWS Services | Verified Live Proof |
| :--- | :--- | :--- | :--- |
| **1. Core Network & PrivateLink** | Core VPC | Multi-AZ VPC, 8 Tiered Subnets, 4 Route Tables, NAT GW, S3 Gateway & KMS Interface Endpoints | Isolated DB Route Table (`10.0.0.0/16 local` only); private AWS backbone traffic for S3 & KMS |
| **2. Compute, RDS & Micro-Segmentation** | Core VPC | Multi-AZ ALB, Zero-SSH SSM EC2 Fleet, Multi-AZ Encrypted RDS MySQL, 7 Chained SGs, 3 NACLs | `App → RDS:3306` (`0.02s`) vs. `Sensor → RDS:3306` (`TIMEOUT`); ALB locked to `pl-3b927c52` |
| **3. Hybrid Cloud Connectivity** | Edge & Hybrid | Transit Gateway Hub, VPC Peering, Customer GW + Site-to-Site IPsec VPN, Mutual-TLS Client VPN | Active VPC Peering (`10.1.0.0/16`), TGW Hub + On-Prem VPN (`192.168.0.0/16`), Client VPN (`172.16.0.0/22`) |
| **4. Edge Delivery, OAC & Resilience** | Edge & Hybrid | CloudFront CDN, Private S3 OAC (SigV4), Security Response Headers Policy, Route 53 Health Check | S3 OAC `200 Hit` vs. Direct S3 `403`, HTTP→HTTPS `301`, HSTS/CSP/DENY headers, 4-region `Healthy` |
| **5. Edge WAFv2 & DDoS Defense** | Edge & Hybrid | AWS WAFv2 (Global), 6 AWS Managed Rule Groups, Rate-Limit Rule (`100/5m`), WAF CW Logging | Verified `403` blocks on SQLi, XSS, and HTTP Flood (`20/20` blocked post-burst) |
| **6. SOC, Forensics & Incident Response** | SOC & IR | Dual VPC Flow Logs, Nitro VXLAN Traffic Mirroring, Amazon Athena SQL, CW Alarm, EBS Forensics | 8 VXLAN `VNI 100` packets (`0` dropped), 3s Quarantine + Encrypted EBS Snapshot, `25,198` Athena flows |

---

## Live Security Verification & Threat Hunting Results

### 1. Edge Defense & Zero-Trust Micro-Segmentation Matrix

| Security Control Tested | Test Vector / Execution | Observed Live Result |
| :--- | :--- | :--- |
| **CloudFront S3 OAC** | `GET https://d38gpvd42cn0kx.cloudfront.net/static/banner.html` | `HTTP/2 200` (`x-cache: Hit from cloudfront`) |
| **Direct S3 Bypass** | Direct S3 object URL bypassing CloudFront | `HTTP 403 AccessDenied` |
| **Direct ALB Bypass** | Direct HTTP request to ALB DNS bypassing CloudFront | `HTTP 000 Timeout` (Prefix List `pl-3b927c52` + Default `403`) |
| **AWS WAFv2 SQLi & XSS** | SQLi (`1' OR '1'='1`) & XSS payloads via portal | `HTTP 403 Blocked` (`SQLiRuleSet` & `CommonRuleSet`) |
| **AWS WAFv2 Rate Limit** | 120-request burst + 20-request follow-up (`>100 / 5 min`) | `20 / 20` follow-up requests blocked (`HTTP 403`) |
| **Chained SG (Positive)** | Passwordless SSM `nc -zv 10.0.21.209 3306` from `AppEc2A` | `Connected in 0.02 seconds` |
| **Chained SG (Negative)** | Passwordless SSM `nc -zv 10.0.21.209 3306` from `SensorEc2` | `TIMEOUT` — Silent drop by `sg-054124abee8835402` |

### 2. Live Incident Response Containment Drill (`INC-2026-001`)

1. **`22:31:37 UTC` — Out-of-Band Deep Packet Capture:** SecOps Sensor (`i-0f523647741bbb115`) captured **8 live VXLAN packets (`VNI 100`, UDP 4789)** mirrored at the AWS Nitro hypervisor layer from `AppEc2A` (`eni-095c39138e59cfba3`) with **0 kernel drops**.
2. **`22:31:44 UTC` — Dynamic Network Quarantine (`ModifyInstanceAttribute`):** `AppEc2A` (`i-01d4395b436c650b8`) was immediately swapped to `depi-sg-ir-quarantine` (`sg-05b8e31e1f047545a` — **0 Inbound / 0 Outbound**) while intentionally kept **running** to preserve volatile RAM, process state, and active sockets.
3. **`22:31:47 UTC` — Forensic Disk Preservation (`CreateSnapshot` — +3.0s):** Initiated encrypted EBS forensic snapshot `snap-05325b5d905ed9778` from root volume `vol-025250a2dd58d2971` (`completed 100%`, `Encrypted: True`, chain-of-custody tag `IncidentID=INC-2026-001`).
4. **`22:32:34 UTC` — Zero-Downtime Multi-AZ Continuity:** Multi-AZ ALB marked `AppEc2A` as `unhealthy (Target.Timeout)` and shifted **100% of live HTTPS traffic (4/4 requests)** to `AppEc2B` (`us-east-1b`, `10.0.12.171`) with private RDS latencies of `0.93–4.06 ms`.
5. **Post-Containment SOC Verification:** CloudWatch Alarm `depi-soc-rejected-traffic-alarm` entered **`ALARM`** (`4.0 >= 1.0`), and Amazon Athena SQL confirmed **152 ALB `REJECT` flows** (`83` + `69`) and **40 outbound `REJECT` flows** (`24` HTTPS + `16` NTP) blocked cold on the isolated ENI.

---

## Repository Structure

```text
aws-enterprise-security-architecture/
├── index.html                        # Full-Screen 3D WebGL Interactive Command Center (GitHub Pages)
├── README.md                         # Executive architecture documentation, topology & verified telemetry
├── infrastructure/                   # Modular AWS CloudFormation IaC Templates
│   ├── stack1_core.yaml              # Core VPC, 8 Subnets, 7 Chained SGs, 3 NACLs, ALB, SSM EC2s, Multi-AZ RDS
│   ├── stack2_edge_hybrid.yaml       # CloudFront OAC, WAFv2, Route 53, Transit Gateway, Peering, S2S & Client VPN
│   └── stack3_soc.yaml               # Dual VPC Flow Logs, Nitro Traffic Mirroring & CloudWatch Security Alarm
├── scripts/                          # Automated Verification, Forensics & Teardown Scripts
│   ├── verify_stage2.sh              # Edge security headers, Multi-AZ telemetry, Route 53 & WAF rate-limit validation
│   ├── run_stage3_partB_ir.sh        # SSM micro-segmentation, VXLAN tcpdump, IR quarantine & encrypted EBS snapshot
│   ├── run_stage3_partB_athena.sh    # Amazon Athena SQL threat hunting, CloudTrail audit & telemetry JSON export
│   └── cleanup_all.sh                # Reverse-dependency teardown & 15-point automated resource cleanup audit
└── evidence/                         # Sanitized AWS Telemetry & Console Verification Proof
    ├── depi_real_telemetry.json      # Exported verified AWS resource IDs & live metrics
    ├── logs/                         # Redacted CloudShell execution logs
    └── screenshots/                  # 49 AWS Console & live portal verification screenshots (01–49)
```

---

## Automated Teardown & Resource Hygiene

After completing live validation and archiving all telemetry and console screenshots, `scripts/cleanup_all.sh` executed a deterministic reverse-dependency teardown:
1. Dropped the Amazon Athena `depi_soc_db` database and deleted out-of-band forensic resources (`snap-05325b5d905ed9778` and the Client VPN ACM certificate).
2. Purged all versioned objects and delete markers across project S3 buckets via Boto3.
3. Removed the CloudFormation deployments cleanly in reverse dependency order (`SOC & IR → Edge & Hybrid → Core VPC`).
4. Executed an automated **15-point CLI verification audit** in `us-east-1`, confirming **0 remaining resources** across CloudFormation, EC2, RDS, NAT Gateways, Elastic IPs, Load Balancers, VPC Endpoints, Transit Gateways, Client/S2S VPNs, EBS Snapshots, CloudFront, WAFv2, Route 53 Health Checks, and S3 buckets.

---

## Security Hygiene & Production Hardening Roadmap

* **Sanitized Public Telemetry:** All sensitive origin tokens (`X-Origin-Verify`) are masked as `[REDACTED]` across code, logs, and documentation. No static AWS access keys, private certificates, or database credentials exist in this repository.
* **Tier-1 Production Hardening Roadmap:**
  1. **Least-Privilege IAM IR Role + Hardware MFA:** Enforce hardware MFA on the account root and execute all containment playbooks via a scoped `IR-Responder-Role`.
  2. **Event-Driven SOAR Containment:** Connect **Amazon GuardDuty** and CloudWatch Alarms to **EventBridge → AWS Lambda** for sub-second automated SG quarantine, encrypted EBS snapshotting, and volatile memory capture.
  3. **Automated Secret Rotation & Immutable Forensics:** Rotate `X-Origin-Verify` and RDS credentials via **AWS Secrets Manager**, and enforce **S3 Object Lock (Compliance Mode)** on forensic log buckets.
