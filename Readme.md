# AWS Enterprise Multi-AZ Cloud Security & SOC Architecture

[![Live 3D Command Center](https://img.shields.io/badge/LIVE_DEMO-3D_WEBGL_COMMAND_CENTER-00f0ff?style=for-the-badge)](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)
[![AWS Region](https://img.shields.io/badge/AWS_REGION-US--EAST--1-ED7100?style=for-the-badge)](https://aws.amazon.com/)
[![IaC](https://img.shields.io/badge/IAC-AWS_CLOUDFORMATION-8C4FFF?style=for-the-badge)](https://aws.amazon.com/cloudformation/)
[![Zero SSH](https://img.shields.io/badge/ACCESS-ZERO_SSH_(SSM)-E7157B?style=for-the-badge)](#live-attack--security-verification-matrix)
[![Teardown Audit](https://img.shields.io/badge/TEARDOWN_AUDIT-15%2F15_VERIFIED-22c55e?style=for-the-badge)](#deployment-verification--teardown-lifecycle)

**Cloud Security Architect:** [Ammar Yaser](https://www.linkedin.com/in/ammaryaserabualsoud) • [GitHub](https://github.com/ammaryasser263) • [TryHackMe](https://www.tryhackme.com/p/ammaryaser263)

An end-to-end, production-grade Multi-AZ AWS cloud security and SOC architecture provisioned via modular **AWS CloudFormation Infrastructure-as-Code**. Every defense layer—from global Edge WAFv2 and CloudFront OAC to chained Zero-Trust micro-segmentation, hybrid Transit Gateway/VPN connectivity, AWS Nitro VXLAN Traffic Mirroring, Amazon Athena SQL threat hunting, and a live **zero-downtime Incident Response containment drill (`INC-2026-001`)**—was deployed, attack-tested, and verified with real telemetry in `us-east-1`.

> 🚀 **[Launch the Interactive 3D WebGL Command Center →](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)**

---

## Architecture Blueprint

![AWS Enterprise Multi-AZ Cloud Security & SOC Architecture](./architecture-diagram.svg)

| Defense Zone | Architectural Role |
| :--- | :--- |
| **Zone 1 — Global Edge Perimeter** | Terminates TLS at the edge with AWS WAFv2 (6 Managed Rule Groups + Rate Limit), AWS Shield Standard, CloudFront SigV4 OAC for private S3 assets, hardened HTTP security headers, and multi-region Route 53 health checks. |
| **Zone 2 — Multi-AZ Core VPC** | Enforces Zero-Trust across `10.0.0.0/16` (`us-east-1a` & `us-east-1b`) with 8 tiered subnets, 7 chained Security Groups, 3 stateless NACLs, passwordless SSM compute, origin-locked ALB, isolated Multi-AZ encrypted RDS MySQL, and PrivateLink VPC Endpoints. |
| **Zone 3 — Hybrid Connectivity** | Integrates external networks via non-transitive VPC Peering (`10.1.0.0/16`), hub-and-spoke Transit Gateway + Site-to-Site IPsec VPN (`192.168.0.0/16`), and Mutual-TLS AWS Client VPN (`172.16.0.0/22`). |
| **Zone 4 — SOC & Incident Response** | Delivers out-of-band Nitro VXLAN Traffic Mirroring (`UDP 4789`, `VNI 100`), Dual VPC Flow Logs (S3 + CloudWatch), serverless Athena SQL threat hunting, CloudWatch security alarming, and live 3-second forensic containment (`INC-2026-001`). |

---

## Interactive 3D Command Center (`index.html`)

The repository ships with a full-screen **Three.js 3D WebGL Command Center** visualizing all 18 core services using official AWS architecture color taxonomy and interactive isometric hardware sculptures:

- **360° Interactive Topology & Cinematic Camera Presets:** Orbit, pan, zoom, and fly directly to any security zone (`Full Architecture`, `Global Edge & WAF`, `Multi-AZ Core VPC`, `Hybrid TGW/VPN`, `SOC & Forensics`).
- **6 Playable Attack & Defense Scenarios:** Live 3D fiber-optic packet streams with cometary trails for Normal Multi-AZ & OAC Flow, Edge WAF & Origin Bypass Defense, Zero-Trust Micro-Segmentation (SSM), Nitro VXLAN Traffic Mirroring, the 3-Second `INC-2026-001` IR Quarantine Drill (complete with an animated 3D Crimson Laser Quarantine Cage & live MTTR stopwatch), and Hybrid Connectivity.
- **Interactive Live Probes & Simulated SOC Stream:** Trigger on-demand 3D SQLi, XSS, HTTP Flood x8, RDS Lateral Movement, and Quarantine slams while inspecting live telemetry across `WSS://soc-stream.us-east-1`, the **Athena SQL & VXLAN Lab**, and the **38-ID Verified Inventory**.
- **Keyboard Shortcuts:** `1–6` switch scenarios • `Space` toggles Auto-Orbit • `R` resets camera • `H` toggles HUD.

---

## Six Security Architecture Domains

| Domain | Scope | Verified Live Controls & Evidence (`us-east-1`) |
| :--- | :--- | :--- |
| **01. Core Network & PrivateLink** | Multi-AZ VPC, Tiered Subnets, NAT GW, PrivateLink | `vpc-0ccc252f51399d53d` (`10.0.0.0/16`), 8 tiered subnets across `us-east-1a` & `us-east-1b`, isolated DB route table (`local` only), S3 Gateway + KMS Interface Endpoints. |
| **02. Compute, RDS & Micro-Segmentation** | Origin-Locked ALB, Zero-SSH EC2, Multi-AZ RDS, 7 SGs, 3 NACLs | Zero public IPv4 on EC2/RDS, passwordless SSM, ALB locked to `pl-3b927c52` + `X-Origin-Verify`, chained SG proof (`AppEc2A → RDS:3306` in `0.02s` vs. `SensorEc2 → RDS:3306 TIMEOUT`). |
| **03. Hybrid Cloud Connectivity** | VPC Peering, Transit Gateway, S2S IPsec VPN, Client VPN | Active Peering `pcx-0dff58b80a81f011e` (`10.1.0.0/16`), TGW Hub `tgw-08127ac4228b8e67d` + S2S VPN `vpn-00af7eceb57adda70` (`192.168.0.0/16`), Mutual-TLS Client VPN `cvpn-endpoint-0d02c6eba7e6fe64f` (`172.16.0.0/22`). |
| **04. Edge Delivery, OAC & Resilience** | CloudFront CDN, Private S3 OAC, Security Headers, Route 53 | CloudFront `E16RR6M1V2GLGW`, SigV4 S3 OAC (`200 OK Hit` via CF vs. `403 AccessDenied` direct), `HSTS/CSP/DENY/nosniff`, HTTP→HTTPS `301`, Route 53 HC `eda2199c-...5d99` Healthy across 4 global regions. |
| **05. Edge WAFv2 & DDoS Defense** | AWS WAFv2 Global, AWS Shield Standard, WAF Logging | 6 AWS Managed Rule Groups + Rate Limit (`100 reqs / 5 min`), live `403` blocks on SQLi, XSS, and HTTP Flood (`20/20` follow-ups blocked), logged to `aws-waf-logs-depi-edge-prod`. |
| **06. SOC, Forensics & Incident Response** | Dual Flow Logs, Nitro VXLAN, Athena SQL, CW Alarm, IR Drill | `25,198` VPC flows hunted in Athena (`22,635 ACCEPT` / `2,563 REJECT`), 8 VXLAN `VNI 100` packets captured (`0` dropped), CW Alarm `ALARM (4.0 >= 1.0)`, 3s `INC-2026-001` containment + encrypted EBS snapshot. |

---

## Live Attack & Security Verification Matrix

Every control below was validated against the live `us-east-1` deployment prior to teardown:

| Security Control | Live Test Vector | Expected Behavior | Verified Live Outcome |
| :--- | :--- | :--- | :--- |
| **WAFv2 SQL Injection** | `GET /?id=1' OR '1'='1` | Block at Edge (`403`) | ✅ **`HTTP/2 403 Forbidden`** (`AWSManagedRulesSQLiRuleSet`) |
| **WAFv2 Cross-Site Scripting** | `GET /?q=<script>alert(1)</script>` | Block at Edge (`403`) | ✅ **`HTTP/2 403 Forbidden`** (`AWSManagedRulesCommonRuleSet`) |
| **WAFv2 HTTP Flood / DDoS** | `120` burst requests (`>100 / 5 min`) | Rate-limit IP (`403`) | ✅ **`20 / 20` follow-up requests blocked (`403`)** |
| **Private S3 OAC Bypass** | Direct request to S3 bucket URL | Deny public access (`403`) | ✅ **`403 AccessDenied`** direct vs. **`200 OK (Hit from cloudfront)`** via CDN |
| **ALB Origin Lockdown** | Direct request to ALB DNS (bypassing CF) | Drop at L4 + `403` default | ✅ **`000 Timeout`** (SG `pl-3b927c52`) + Listener `X-Origin-Verify` rule |
| **Edge TLS & Headers** | `http://` request & `curl -sI https://` | `301` redirect + headers | ✅ **`301` HTTPS redirect**, `HSTS`, `CSP`, `X-Frame-Options: DENY`, `nosniff` |
| **Micro-Segmentation (Positive)** | SSM `nc -zv` `AppEc2A → RDS:3306` | Allowed via App SG | ✅ **Connected in `0.02s`** (`sg-06d704952c8a19003 → sg-054124abee8835402`) |
| **Micro-Segmentation (Negative)** | SSM `nc -zv` `SensorEc2 → RDS:3306` | Silent drop / timeout | ✅ **`TIMEOUT` (Blocked)** by least-privilege RDS Security Group |
| **Route 53 Global Health** | Synthetic HTTPS `/health` (10s interval) | Healthy globally | ✅ **`Healthy (HTTP 200)`** across 4 global probe regions |

---

## SOC Forensics: Amazon Athena SQL & Nitro VXLAN Capture

### 1. Amazon Athena Serverless Threat Hunting (`depi_soc_db.vpc_flow_logs`)
Analyzed **`25,198` live VPC Flow Log records** archived in `s3://depi-soc-logs-946656175124/flow-logs/`:
- **Baseline Traffic:** `22,635 ACCEPT` (`89.8%` • `121,061` packets) vs. `2,563 REJECT` (`10.2%` • `4,272` packets).
- **Quarantine Forensic Proof:** Verified **`152` inbound ALB `REJECT` flows** (`83` from `10.0.1.9` + `69` from `10.0.2.246`) and **`40` blocked outbound flows** (`24` HTTPS `443` + `16` NTP `123`) on isolated `eni-095c39138e59cfba3`.
- **Perimeter Threat Detection:** Identified and dropped real external internet scanners targeting Telnet (`23`) and SSH (`22`) at the public perimeter.

<details>
<summary><strong>View Verified Athena SQL Threat Hunting Queries (3 SUCCEEDED Executions)</strong></summary>

```sql
-- Query 1 (Execution ID: 879747d1-334c-4a61-8ba1-854719cca290)
-- VPC Flow Logs Baseline Summary (25,198 Flows)
SELECT action,
       COUNT(*) AS flow_records,
       SUM(packets) AS total_packets,
       SUM(bytes) AS total_bytes
FROM vpc_flow_logs
WHERE log_status = 'OK'
GROUP BY action
ORDER BY flow_records DESC;

-- Query 2 (Execution ID: d4295f67-6554-4974-a9f9-202f175fd279)
-- Top REJECTED Connections (Quarantine Blocks & External Scanners)
SELECT interface_id, srcaddr, dstaddr, dstport, protocol,
       COUNT(*) AS reject_count
FROM vpc_flow_logs
WHERE action = 'REJECT'
GROUP BY interface_id, srcaddr, dstaddr, dstport, protocol
ORDER BY reject_count DESC
LIMIT 15;

-- Query 3 (Execution ID: e38bda19-fae8-4a0d-86fc-93cb4704b147)
-- Quarantined Host Port-Shift Profile (AppEc2A: eni-095c39138e59cfba3)
SELECT interface_id, action, dstport,
       COUNT(*) AS flows,
       SUM(packets) AS packets
FROM vpc_flow_logs
WHERE interface_id = 'eni-095c39138e59cfba3'
GROUP BY interface_id, action, dstport
ORDER BY action DESC, flows DESC
LIMIT 15;
```

</details>

### 2. Out-of-Band AWS Nitro Traffic Mirroring (`VXLAN UDP 4789`, `VNI 100`)
Hypervisor-level session `tms-0eb3d11de06823091` mirrored live `AppEc2A` (`10.0.11.211`) packets out-of-band to `SensorEc2` (`10.0.12.96`) with **8 packets captured and 0 kernel drops**:

```text
tcpdump: listening on ens5, link-type EN10MB (Ethernet)
22:31:37.555629 IP (proto UDP (17), length 234)
  10.0.11.211.65516 > 10.0.12.96.vxlan: VXLAN, flags [I] (0x08), vni 100
  IP (proto TCP (6), length 184)
    10.0.2.246.62846 > 10.0.11.211.http: HTTP GET /health HTTP/1.1 (ELB-HealthChecker/2.0)

22:31:37.655418 IP (proto UDP (17), length 234)
  10.0.11.211.65511 > 10.0.12.96.vxlan: VXLAN, flags [I] (0x08), vni 100
  IP (proto TCP (6), length 184)
    10.0.1.9.45940 > 10.0.11.211.http: HTTP GET /health HTTP/1.1 (ELB-HealthChecker/2.0)

8 packets captured | 10 received by filter | 0 dropped by kernel
```

---

## Live Incident Response Drill (`INC-2026-001`)

| Timestamp (UTC) | Phase | CloudTrail / Telemetry Proof |
| :--- | :--- | :--- |
| `22:31:37Z` | **01. Capture & Detect** | Nitro Traffic Mirror Session `tms-0eb3d11de06823091` (`VXLAN UDP 4789`, `VNI 100`) captured 8 packets (`0` dropped) on `SensorEc2 (ens5)`. |
| `22:31:44Z` | **02. Dynamic Quarantine** | `ModifyInstanceAttribute` swapped `AppEc2A (i-01d4395b436c650b8)` to `sg-05b8e31e1f047545a` (**0 Inbound / 0 Outbound**) while keeping EC2 **running** to preserve volatile RAM. |
| `22:31:47Z` | **03. Forensic Snapshot (+3.0s)** | `CreateSnapshot` captured encrypted EBS snapshot `snap-05325b5d905ed9778` (`100% completed`, `Encrypted: True`) from `vol-025250a2dd58d2971`. |
| `22:32:34Z` | **04. Zero-Downtime Failover** | Multi-AZ ALB drained `us-east-1a` (`Target.Timeout`) and served **4/4 live HTTPS requests** via `AppEc2B (us-east-1b)` with `0.93–4.06 ms` RDS latency (**0 ms outage**). |
| `Post-IR` | **05. Alarm & SQL Confirmation** | `depi-soc-rejected-traffic-alarm` entered **`ALARM`** (`4.0 >= 1.0`); Athena SQL confirmed complete inbound/outbound isolation on `eni-095c39138e59cfba3`. |

---

## Architectural Design Decisions (ADRs)

1. **Two-Layer ALB Origin Lock (`pl-3b927c52` + `X-Origin-Verify`):** Restricting the ALB Security Group to AWS's CloudFront Prefix List stops direct internet scanning at Layer 4, while the custom `X-Origin-Verify` header (with a default `403` listener action) prevents another AWS tenant from pointing their own CloudFront distribution at the ALB DNS name.
2. **Quarantine Without Stopping EC2 (`INC-2026-001`):** Stopping or terminating a compromised EC2 destroys volatile RAM, active process trees, and in-memory artifacts. Swapping to a `0` Inbound / `0` Outbound Security Group halts C2 exfiltration and lateral movement instantly while preserving forensic state for encrypted EBS snapshotting.
3. **Hypervisor-Level Nitro Traffic Mirroring Over Host Agents:** Mirroring packets directly off the ENI at the AWS Nitro hypervisor layer ensures that even an attacker with root privileges inside `AppEc2A` cannot detect, tamper with, or disable the VXLAN stream sent to `SensorEc2`.
4. **Dual VPC Flow Log Destinations (CloudWatch + S3):** CloudWatch Logs powers near-real-time Metric Filters and Security Alarms (`depi-soc-rejected-traffic-alarm`), whereas S3 provides durable, encrypted forensic storage for serverless SQL threat hunting across tens of thousands of flows in Amazon Athena.
5. **Combining VPC Peering with Transit Gateway:** VPC Peering (`pcx-0dff58b80a81f011e`) serves a direct, low-latency point-to-point partner link, while Transit Gateway (`tgw-08127ac4228b8e67d`) establishes a scalable hub-and-spoke backbone for on-premises IPsec VPNs and future spoke VPCs without $O(n^2)$ peering meshes.

---

## Verified AWS Resource Inventory (38 Resources)

<details>
<summary><strong>Expand Full 38-ID Verified Inventory (us-east-1)</strong></summary>

| Layer | Resource | Verified AWS ID / Endpoint | Configuration |
| :--- | :--- | :--- | :--- |
| **Core VPC** | Core Production VPC | `vpc-0ccc252f51399d53d` | `10.0.0.0/16` • 8 Tiered Subnets • Multi-AZ |
| **Core VPC** | Public Subnets (AZ-A / AZ-B) | `subnet-04e16cff6c22bd8c3` / `subnet-05e3e06b3ee095f47` | `10.0.1.0/24` & `10.0.2.0/24` |
| **Core VPC** | Private App Subnets (AZ-A / AZ-B) | `subnet-0cfec59a4fbe54881` / `subnet-0c7d34954e0fe0d49` | `10.0.11.0/24` & `10.0.12.0/24` |
| **Core VPC** | Private App Route Table | `rtb-08aa62e833a7b22c2` | NAT GW, S3 VPCE, Peering & TGW Routes |
| **Core VPC** | Security Groups (7 Chained) | `sg-0b740f418c2f1f4f5` (ALB), `sg-06d704952c8a19003` (App), `sg-054124abee8835402` (RDS), `sg-002467d789375af70` (VPCE), `sg-0dd39c1faec9a0340` (CVPN), `sg-0d6835cd376bb6ca8` (Sensor), `sg-05b8e31e1f047545a` (IR Quarantine) | Least-privilege SG-to-SG chaining + `0/0` IR isolation |
| **Core VPC** | Private Compute Fleet (Zero-SSH) | `i-01d4395b436c650b8` (`AppEc2A`), `i-02d506e67619d4f92` (`AppEc2B`), `i-0f523647741bbb115` (`SensorEc2`) | Private IPs `10.0.11.211`, `10.0.12.171`, `10.0.12.96` |
| **Core VPC** | Multi-AZ ALB | `depi-alb-public-prod-1467308128.us-east-1.elb.amazonaws.com` | `pl-3b927c52` + `X-Origin-Verify` |
| **Core VPC** | Multi-AZ Encrypted RDS MySQL | `depi-ent-rds-mysql.ccviiysyyq03.us-east-1.rds.amazonaws.com` | `10.0.21.209:3306` • Public: No • KMS Encrypted |
| **Edge & Hybrid** | CloudFront Distribution | `E16RR6M1V2GLGW` (`d38gpvd42cn0kx.cloudfront.net`) | Dual-Origin (Private S3 OAC + Locked ALB) |
| **Edge & Hybrid** | Private S3 Static Origin | `depi-edge-static-946656175124` | Block All Public Access + SigV4 OAC |
| **Edge & Hybrid** | AWS WAFv2 Web ACL & Logs | `depi-waf-acl-edge-prod` / `aws-waf-logs-depi-edge-prod` | 6 Managed Rules + `100/5m` Rate Limit |
| **Edge & Hybrid** | Route 53 Health Check | `eda2199c-6776-5102-0201-221d5d655d99` | HTTPS `/health` • Healthy (4 Regions) |
| **Edge & Hybrid** | Partner VPC & Peering | `vpc-02be389490b652e8b` / `pcx-0dff58b80a81f011e` | `10.1.0.0/16` • Active Non-Transitive |
| **Edge & Hybrid** | Transit Gateway & S2S VPN | `tgw-08127ac4228b8e67d` / `vpn-00af7eceb57adda70` | On-Prem HQ `192.168.0.0/16` • CGW `198.51.100.10` |
| **Edge & Hybrid** | AWS Client VPN Endpoint | `cvpn-endpoint-0d02c6eba7e6fe64f` | `172.16.0.0/22` • Mutual-TLS ACM • Split-Tunnel |
| **SOC & IR** | SOC Logs S3 Bucket | `depi-soc-logs-946656175124` | AES256 Private • Athena `depi_soc_db` |
| **SOC & IR** | Dual VPC Flow Logs | `fl-049f520a450e78a7e` (S3) / `fl-045bb608db9d10558` (CW) | `ALL` Traffic • 60s Aggregation |
| **SOC & IR** | CloudWatch Security Alarm | `depi-soc-rejected-traffic-alarm` | Triggered `ALARM (4.0 >= 1.0)` |
| **SOC & IR** | Nitro Traffic Mirroring | `tmt-0e83ef643107f917e` / `tmf-0bc4f95d72f16dcec` / `tms-0eb3d11de06823091` | `AppEc2A` → `SensorEc2` (`VXLAN UDP 4789`, `VNI 100`) |
| **SOC & IR** | Forensic Volume & Snapshot | `vol-025250a2dd58d2971` / `snap-05325b5d905ed9778` | `100% Completed` • `Encrypted: True` • `INC-2026-001` |

</details>

---

## Deployment, Verification & Teardown Lifecycle

```bash
# 1. Deploy CloudFormation Infrastructure Modules (us-east-1)
aws cloudformation deploy --template-file stack1_core.yaml --stack-name depi-stack1-core --capabilities CAPABILITY_NAMED_IAM
aws cloudformation deploy --template-file stack2_edge_hybrid.yaml --stack-name depi-stack2-edge-hybrid
aws cloudformation deploy --template-file stack3_soc.yaml --stack-name depi-stack3-soc --capabilities CAPABILITY_NAMED_IAM

# 2. Run Automated Security & SOC Verification Suites
bash scripts/verify_stage2.sh           # Edge Headers, S3 OAC, Multi-AZ RDS & WAF Rate-Limit
bash scripts/run_stage3_partB_ir.sh     # SSM Micro-Segmentation, VXLAN Capture & INC-2026-001 Drill
bash scripts/run_stage3_partB_athena.sh # Athena SQL Threat Hunting & Sanitized Telemetry Export

# 3. Execute Reverse-Dependency Cleanup & 15-Point Teardown Audit
bash scripts/cleanup_all.sh
```

All live telemetry and verification artifacts were archived before running `scripts/cleanup_all.sh`, which emptied versioned S3 buckets, removed forensic snapshots and ACM certificates, tore down all CloudFormation modules in reverse dependency order, and passed a **15/15 resource audit** in `us-east-1` confirming zero residual active resources (`CloudFormation`, `EC2`, `RDS`, `NAT GW`, `EIP`, `ALB`, `VPCE`, `TGW`, `Client VPN`, `S2S VPN`, `EBS Snapshots`, `CloudFront`, `WAFv2`, `Route 53`, and `S3`).

---

## Tier-1 Production Hardening Roadmap

1. **Dedicated Scoped IR Identity:** Execute containment exclusively via a least-privilege IAM `IR-Responder-Role` (restricted to `ModifyInstanceAttribute` and `CreateSnapshot`) with Hardware MFA enforced on root.
2. **Event-Driven SOAR Automation:** Connect Amazon GuardDuty and CloudWatch Security Alarms to **EventBridge + AWS Lambda** for sub-second automated SG quarantine, EBS snapshotting, and volatile memory capture.
3. **Automated Secret Rotation:** Manage and rotate `X-Origin-Verify` tokens and RDS credentials automatically via **AWS Secrets Manager**.
4. **Immutable WORM Forensics:** Enable **S3 Object Lock (Compliance Mode)** on forensic log archives and centralize findings into **AWS Security Hub** across a multi-account AWS Organizations landing zone.

---

## Repository Structure

```text
aws-enterprise-security-architecture/
├── index.html                        # Full-Screen 3D WebGL Interactive Command Center (GitHub Pages)
├── architecture-diagram.svg          # High-Resolution Official AWS Vector Architecture Diagram
├── README.md                         # Architecture documentation, verification matrix & forensic evidence
├── stack1_core.yaml                  # CloudFormation IaC: Core Multi-AZ VPC, Compute, RDS & Micro-Segmentation
├── stack2_edge_hybrid.yaml           # CloudFormation IaC: Edge WAFv2, CloudFront OAC, Route 53 & Hybrid TGW/VPN
├── stack3_soc.yaml                   # CloudFormation IaC: Dual Flow Logs, Nitro VXLAN Mirroring & CW Alarm
└── scripts/
    ├── verify_stage2.sh              # Automated Edge, OAC, Multi-AZ & WAF Rate-Limit verification
    ├── run_stage3_partB_ir.sh        # SSM Micro-Segmentation, VXLAN capture & INC-2026-001 IR drill
    ├── run_stage3_partB_athena.sh    # Amazon Athena SQL threat hunting & sanitized telemetry export
    └── cleanup_all.sh                # Automated reverse-dependency teardown & 15-point audit
```
