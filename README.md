# AWS Enterprise Multi-AZ Cloud Security & SOC Architecture

[![Live Demo](https://img.shields.io/badge/LIVE_DEMO-3D_WEBGL_COMMAND_CENTER-00f0ff?style=for-the-badge)](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)
[![AWS Region](https://img.shields.io/badge/AWS_REGION-US--EAST--1-ff9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)
[![IaC](https://img.shields.io/badge/IAC-AWS_CLOUDFORMATION-8c4fff?style=for-the-badge)](./stack1_core.yaml)
[![Console Evidence](https://img.shields.io/badge/CONSOLE_EVIDENCE-26_SCREENSHOTS-3b82f6?style=for-the-badge)](./EVIDENCE.md)
[![Teardown Audit](https://img.shields.io/badge/TEARDOWN_AUDIT-15%2F15_VERIFIED-22c55e?style=for-the-badge)](./scripts/cleanup_all.sh)

**Cloud Security Architect:** [Ammar Yaser](https://www.linkedin.com/in/ammaryaserabualsoud) • [GitHub](https://github.com/ammaryasser263) • [TryHackMe](https://tryhackme.com/p/ammaryasser263)

An end-to-end, production-grade Multi-AZ AWS cloud security and SOC architecture provisioned via modular **AWS CloudFormation Infrastructure-as-Code**. Every layer—from global Edge WAFv2 and CloudFront OAC to chained Zero-Trust micro-segmentation, hybrid Transit Gateway/VPN connectivity, AWS Nitro VXLAN Traffic Mirroring, Amazon Athena SQL threat hunting, and a live **zero-downtime Incident Response containment drill (`INC-2026-001`)**—was deployed, attack-tested, and verified with real telemetry in `us-east-1`.

👉 [**Launch the Interactive 3D WebGL Command Center**](https://ammaryasser263.github.io/aws-enterprise-security-architecture/) • 📂 [**Browse All 26 Live AWS Console Screenshots (`EVIDENCE.md`)**](./EVIDENCE.md)

---

## Architecture Topology

![AWS Enterprise Multi-AZ Cloud Security & SOC Architecture](./architecture-diagram.svg)

---

## Interactive 3D Command Center (`index.html`)

The repository ships with a full-screen **Three.js 3D WebGL Command Center** visualizing all 18 core services using official AWS architecture color taxonomy and interactive isometric hardware sculptures:

- **360° Interactive Topology & Cinematic Camera Presets:** Orbit, pan, zoom, and fly directly to any security zone (`Full Architecture`, `Global Edge & WAF`, `Multi-AZ Core VPC`, `Hybrid TGW/VPN`, `SOC & Forensics`).
- **6 Playable Attack & Defense Scenarios:** Live 3D fiber-optic packet streams with cometary trails for Normal Multi-AZ & OAC Flow, Edge WAF & Origin Bypass Defense, Zero-Trust Micro-Segmentation (SSM), Nitro VXLAN Traffic Mirroring, the 3-Second `INC-2026-001` IR Quarantine Drill (complete with an animated 3D Crimson Laser Quarantine Cage & live MTTR stopwatch), and Hybrid Connectivity.
- **Live Attack Probe Controls & SOC Stream:** Inject live SQLi, XSS, HTTP Flood, and lateral RDS probes to trigger real-time 3D shockwave blocks and filterable WebSocket SOC logs.
- **Interactive Forensics Labs:** Built-in Amazon Athena SQL Query Explorer (`25,198` live flows), Nitro VXLAN Packet Inspector (`VNI 100`), `INC-2026-001` Playbook Replay, and a searchable 38-ID AWS Resource Inventory with automated 15-point teardown audit simulation.

---

## Live Attack & Security Verification Matrix

Every control below was validated against the live `us-east-1` deployment prior to automated teardown:

| Security Layer | Live Test / Attack Vector | Expected Control | Verified Live Result |
| :--- | :--- | :--- | :--- |
| **Edge WAFv2 (OWASP)** | SQL Injection (`?id=1' OR '1'='1`) | `AWSManagedRulesSQLiRuleSet` | **`403 Forbidden`** blocked at CloudFront Edge |
| **Edge WAFv2 (OWASP)** | Cross-Site Scripting (`<script>alert(1)</script>`) | `AWSManagedRulesCommonRuleSet` | **`403 Forbidden`** blocked at CloudFront Edge |
| **Edge WAFv2 (DDoS)** | 120-request HTTP Flood burst | Rate Limit (`100 reqs / 5 min / IP`) | **`20 / 20`** follow-up requests blocked (`403`) |
| **Private S3 + OAC** | Direct S3 URL bypass vs. CloudFront `/static/*` | Block Public Access + SigV4 OAC Policy | Direct S3: **`403 AccessDenied`** • CDN: **`HTTP/2 200 (Hit)`** |
| **ALB Origin Lockdown** | Direct HTTP request to ALB DNS name | SG Prefix List `pl-3b927c52` + `X-Origin-Verify` | **`HTTP 000 Timeout`** (dropped at L4 before listener) |
| **Zero-Trust Micro-Seg** | `AppEc2A` vs. `SensorEc2` → Private RDS `:3306` | Chained SG `sg-054124abee8835402` (App SG only) | `AppEc2A`: **`Connected (0.02s)`** • `SensorEc2`: **`TIMEOUT`** |
| **Zero-SSH Compute** | Public IPv4 & SSH/RDP boundary check | Private subnets + SSM IAM + Public NACL `DENY 22/3389` | **0 Public IPs**, **0 SSH Keys**, passwordless SSM verified |
| **Global Resilience** | Synthetic HTTPS `/health` monitoring (10s) | Route 53 Health Check (`eda2199c-...5d99`) | **`Healthy (200 OK)`** across 4 global checker regions |

---

## Live Incident Response Drill (`INC-2026-001`)

Executed live against compromised workload `AppEc2A (i-01d4395b436c650b8)` with immutable AWS CloudTrail audit timestamps:

| Timestamp (UTC) | IR Phase | Verified Execution & Forensic Impact |
| :--- | :--- | :--- |
| `22:31:37Z` | **01. Out-of-Band Capture** | AWS Nitro Traffic Mirroring (`tms-0eb3d11de06823091`, VXLAN UDP 4789 `VNI 100`) captured **8 live packets (0 dropped)** on `SensorEc2 (ens5)`. |
| `22:31:44Z` | **02. Dynamic Quarantine** | CloudTrail `ModifyInstanceAttribute` swapped `AppEc2A` to `depi-sg-ir-quarantine (sg-05b8e31e1f047545a)` (**0 Inbound / 0 Outbound**) while keeping EC2 **running** to preserve volatile RAM. |
| `22:31:47Z` | **03. Forensic Snapshot (+3.0s)** | CloudTrail `CreateSnapshot` captured KMS-encrypted root snapshot `snap-05325b5d905ed9778` (`100% Completed`, tagged `IncidentID=INC-2026-001`). |
| `22:32:34Z` | **04. Zero-Downtime Failover** | Multi-AZ ALB drained `us-east-1a` (`Target.Timeout`) and served **4/4 live HTTPS requests** via `AppEc2B (us-east-1b)` with `0.93–4.06 ms` RDS latency (**0 ms outage**). |
| `Post-IR` | **05. Alarm & SQL Confirmation** | `depi-soc-rejected-traffic-alarm` entered **`ALARM`** (`4.0 >= 1.0`); Athena SQL confirmed complete inbound/outbound isolation on `eni-095c39138e59cfba3`. |

---

## Live AWS Console Evidence Highlights

All live deployment controls, attack blocks, and incident response steps were captured directly from AWS Management Console in `us-east-1` and OPSEC-sanitized prior to teardown:

<table>
  <tr>
    <td width="50%" valign="top">
      <img src="./evidence/07_vpc_resource_map.png" alt="Core Multi-AZ VPC Resource Map" width="100%" />
      <br /><strong>Core Multi-AZ VPC Resource Map (<code>vpc-0ccc252f51399d53d</code>)</strong> — 8 tiered subnets, 5 route tables, IGW, NAT Gateway &amp; PrivateLink S3 Endpoint.
    </td>
    <td width="50%" valign="top">
      <img src="./evidence/02_edge_waf_sqli_403.png" alt="Live SQLi Blocked 403 at CloudFront Edge" width="100%" />
      <br /><strong>Live SQLi Attack Blocked (<code>403 Forbidden</code>)</strong> — <code>?id=1' OR '1'='1</code> terminated at Edge by AWS WAFv2 before reaching VPC origin.
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <img src="./evidence/21_ir_quarantine_sg_active.png" alt="INC-2026-001 Quarantine Security Group Active" width="100%" />
      <br /><strong><code>INC-2026-001</code> Dynamic Containment (<code>0 In / 0 Out</code>)</strong> — Compromised <code>AppEc2A</code> isolated under <code>sg-05b8e31e1f047545a</code> while preserving RAM.
    </td>
    <td width="50%" valign="top">
      <img src="./evidence/26_soc_cloudwatch_in_alarm.png" alt="CloudWatch Security Alarm In Alarm State" width="100%" />
      <br /><strong>Real-Time CloudWatch Security Alarm (<code>IN ALARM</code>)</strong> — <code>depi-soc-rejected-traffic-alarm</code> firing immediately on containment REJECT surge.
    </td>
  </tr>
</table>

> 📂 [**View All 26 Verified AWS Console Screenshots (`EVIDENCE.md`) →**](./EVIDENCE.md)

---

## SOC Telemetry & Forensic Evidence (`Athena SQL` + `Nitro VXLAN`)

### Amazon Athena SQL Threat Hunting (`25,198` Live VPC Flows)

- **Total Indexed Traffic:** `22,635 ACCEPT` (`89.8%`, `121,061` packets) vs. `2,563 REJECT` (`10.2%`, `4,272` packets).
- **Post-Quarantine Proof on `eni-095c39138e59cfba3`:** Confirmed **`152` inbound ALB `REJECT` flows** (`83` from AZ-A + `69` from AZ-B) and **`40` outbound `REJECT` flows** (`24` HTTPS `:443` + `16` NTP `:123`) blocked cold, alongside real internet scanners probing Telnet (`:23`) and SSH (`:22`).

<details>
<summary><strong>Click to expand the 3 Executed Amazon Athena SQL Queries</strong></summary>

```sql
-- Query 1: Traffic Action Baseline (QID: 879747d1-334c-4a61-8ba1-854719cca290)
SELECT action, COUNT(*) AS flow_records, SUM(packets) AS total_packets, SUM(bytes) AS total_bytes
FROM depi_soc_db.vpc_flow_logs
WHERE log_status = 'OK'
GROUP BY action
ORDER BY flow_records DESC;

-- Query 2: Top REJECTED Connections & Perimeter Scanners (QID: d4295f67-6554-4974-a9f9-202f175fd279)
SELECT interface_id, srcaddr, dstaddr, dstport, protocol, COUNT(*) AS reject_count
FROM depi_soc_db.vpc_flow_logs
WHERE action = 'REJECT'
GROUP BY interface_id, srcaddr, dstaddr, dstport, protocol
ORDER BY reject_count DESC
LIMIT 15;

-- Query 3: Quarantined Host AppEc2A Port-Shift Profile (QID: e38bda19-fae8-4a0d-86fc-93cb4704b147)
SELECT interface_id, action, dstport, COUNT(*) AS flows, SUM(packets) AS packets
FROM depi_soc_db.vpc_flow_logs
WHERE interface_id = 'eni-095c39138e59cfba3'
GROUP BY interface_id, action, dstport
ORDER BY action DESC, flows DESC
LIMIT 15;
```

</details>

### Out-of-Band AWS Nitro VXLAN Packet Capture (`SensorEc2 / ens5`)

```text
22:31:37.555629 IP (proto UDP (17), length 234)
  10.0.11.211.65516 > 10.0.12.96.4789: VXLAN, flags [I] (0x08), vni 100
  Inner IP (TCP): 10.0.2.246.62846 > 10.0.11.211.80: HTTP GET /health HTTP/1.1 (ELB-HealthChecker/2.0)

8 packets captured | 10 received by filter | 0 dropped by kernel
```

---

## Architectural Design Decisions (ADRs)

1. **Two-Layer ALB Origin Lock (`pl-3b927c52` + `X-Origin-Verify`):** Restricting the ALB Security Group to AWS's CloudFront Managed Prefix List blocks raw internet scans at Layer 4, while the secret `X-Origin-Verify` header prevents cross-tenant CloudFront origin hijacking since all CloudFront distributions share the same prefix list.
2. **Defense-in-Depth SG Chaining + Stateless NACLs:** Security Groups enforce fine-grained stateful `SG-to-SG` micro-segmentation (`ALB → App → RDS`), while stateless NACLs enforce immutable subnet-boundary guardrails (`Explicit DENY TCP 22 & 3389` on Public Subnets).
3. **Hypervisor-Level Nitro Traffic Mirroring over Host Agents:** Mirroring packets out-of-band at the AWS Nitro hypervisor (`VXLAN UDP 4789, VNI 100`) guarantees packet visibility even if an adversary achieves root compromise inside `AppEc2A` and attempts to tamper with local agents.
4. **Live Quarantine Without Instance Termination:** Swapping `AppEc2A` to a `0 Inbound / 0 Outbound` Security Group severs C2/exfiltration instantaneously while keeping the EC2 instance running to preserve volatile RAM and active sockets prior to KMS-encrypted EBS snapshotting.
5. **Dual-Destination VPC Flow Logs:** Streaming `ALL` VPC flows simultaneously to **CloudWatch Logs** (sub-minute Metric Filters & Security Alarms) and **Amazon S3** (cost-efficient archival & serverless Athena SQL threat hunting) satisfies both real-time SOC detection and post-incident forensics.

---

## Verified Live AWS Resource Inventory (38 IDs)

<details>
<summary><strong>Click to inspect all 38 verified live AWS Resource IDs captured in <code>us-east-1</code></strong></summary>

| Layer | Service / Resource | Verified AWS Resource ID / Endpoint |
| :--- | :--- | :--- |
| **Core VPC** | Production Multi-AZ VPC | `vpc-0ccc252f51399d53d` (`10.0.0.0/16`) |
| **Core VPC** | Public Subnets (AZ-A / AZ-B) | `subnet-04e16cff6c22bd8c3` / `subnet-05e3e06b3ee095f47` |
| **Core VPC** | Private App Subnets (AZ-A / AZ-B) | `subnet-0cfec59a4fbe54881` / `subnet-0c7d34954e0fe0d49` |
| **Core VPC** | Private App Route Table | `rtb-08aa62e833a7b22c2` |
| **Core VPC** | Chained Security Groups (7) | `sg-0b740f418c2f1f4f5` (ALB), `sg-06d704952c8a19003` (App), `sg-054124abee8835402` (RDS), `sg-002467d789375af70` (VPCE), `sg-0dd39c1faec9a0340` (Client VPN), `sg-0d6835cd376bb6ca8` (Sensor), `sg-05b8e31e1f047545a` (IR Quarantine) |
| **Core VPC** | Private EC2 Fleet (Zero SSH) | `i-01d4395b436c650b8` (`AppEc2A`), `i-02d506e67619d4f92` (`AppEc2B`), `i-0f523647741bbb115` (`SensorEc2`) |
| **Core VPC** | Origin-Locked ALB & Multi-AZ RDS | `depi-alb-public-prod-1467308128.us-east-1.elb.amazonaws.com` / `depi-ent-rds-mysql.ccviiysyyq03.us-east-1.rds.amazonaws.com` |
| **Edge & Hybrid** | CloudFront CDN & Private S3 OAC | `E16RR6M1V2GLGW` (`d38gpvd42cn0kx.cloudfront.net`) / `depi-edge-static-946656175124` |
| **Edge & Hybrid** | AWS WAFv2 Global & Log Group | `depi-waf-acl-edge-prod` / `aws-waf-logs-depi-edge-prod` |
| **Edge & Hybrid** | Route 53 Synthetic Health Check | `eda2199c-6776-5102-0201-221d5d655d99` |
| **Edge & Hybrid** | VPC Peering & Partner Peer VPC | `pcx-0dff58b80a81f011e` / `vpc-02be389490b652e8b` (`10.1.0.0/16`) |
| **Edge & Hybrid** | Transit Gateway, S2S VPN & Client VPN | `tgw-08127ac4228b8e67d` / `vpn-00af7eceb57adda70` / `cvpn-endpoint-0d02c6eba7e6fe64f` |
| **SOC & IR** | SOC Bucket & Dual VPC Flow Logs | `depi-soc-logs-946656175124` / `fl-049f520a450e78a7e` (S3) & `fl-045bb608db9d10558` (CW) |
| **SOC & IR** | CloudWatch Alarm & Traffic Mirroring | `depi-soc-rejected-traffic-alarm` / `tmt-0e83ef643107f917e`, `tmf-0bc4f95d72f16dcec`, `tms-0eb3d11de06823091` |
| **SOC & IR** | Forensic Root Volume & EBS Snapshot | `vol-025250a2dd58d2971` / `snap-05325b5d905ed9778` (`Encrypted: True`) |

</details>

---

## Deployment, Verification & Automated Teardown

```bash
# Pass required secrets & cross-stack outputs via --parameter-overrides

# 1. Deploy Core Network, Compute, RDS & Micro-Segmentation (us-east-1)
aws cloudformation deploy --region us-east-1 --stack-name depi-stack1-core \
  --template-file stack1_core.yaml --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides DbMasterPassword="<STRONG_DB_PASSWORD>" OriginVerifySecret="<SECRET_HEADER_TOKEN>"

# 2. Deploy Global Edge (WAFv2, CloudFront OAC, Route 53) & Hybrid Connectivity
aws cloudformation deploy --region us-east-1 --stack-name depi-stack2-edge-hybrid \
  --template-file stack2_edge_hybrid.yaml \
  --parameter-overrides VpcId="<VPC_ID>" PrivateAppSubnetA="<SUB_A>" PrivateAppSubnetB="<SUB_B>" \
    PrivateAppRTB="<RTB_ID>" SgClientVpn="<SG_ID>" AlbDnsName="<ALB_DNS>" \
    ClientVpnCertArn="<ACM_CERT_ARN>" OriginVerifySecret="<SECRET_HEADER_TOKEN>"

# 3. Deploy SOC Monitoring (Dual Flow Logs, Nitro VXLAN Mirroring, CW Alarm)
aws cloudformation deploy --region us-east-1 --stack-name depi-stack3-soc \
  --template-file stack3_soc.yaml --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides VpcId="<VPC_ID>" AppEniId="<APP_ENI_ID>" SensorEniId="<SENSOR_ENI_ID>"

# 4. Run Automated Edge, Micro-Segmentation, IR Drill & Athena SQL Verification
bash scripts/verify_stage2.sh
bash scripts/run_stage3_partB_ir.sh
bash scripts/run_stage3_partB_athena.sh

# 5. Execute Reverse-Dependency Teardown & 15-Point Resource Audit
bash scripts/cleanup_all.sh
```

---

## Tier-1 Production Hardening Roadmap

- **Dedicated Scoped IAM IR Role + Hardware MFA:** Restrict containment actions (`ModifyInstanceAttribute`, `CreateSnapshot`) to a least-privilege `IR-Responder-Role` with MFA enforcement.
- **Event-Driven SOAR Automation:** Connect Amazon GuardDuty & CloudWatch Security Alarms via EventBridge to AWS Lambda for sub-second automated quarantine, EBS snapshotting, and volatile memory acquisition.
- **Automated Secret Rotation & Immutable WORM Logs:** Rotate `X-Origin-Verify` and RDS credentials via AWS Secrets Manager and enforce S3 Object Lock (Compliance Mode) on forensic archival buckets.

---

## Repository Structure

```text
aws-enterprise-security-architecture/
├── index.html                        # Full-Screen 3D WebGL Interactive Command Center (GitHub Pages)
├── architecture-diagram.svg          # High-Resolution Official AWS Vector Architecture Diagram
├── README.md                         # Architecture documentation, verification matrix & forensic evidence
├── EVIDENCE.md                       # 26-Screenshot OPSEC-Sanitized AWS Console Verification Gallery
├── evidence/                         # Optimized HD PNG console evidence (01–26) generated from live run
├── stack1_core.yaml                  # CloudFormation IaC: Core Multi-AZ VPC, Compute, RDS & Micro-Segmentation
├── stack2_edge_hybrid.yaml           # CloudFormation IaC: Edge WAFv2, CloudFront OAC, Route 53 & Hybrid TGW/VPN
├── stack3_soc.yaml                   # CloudFormation IaC: Dual Flow Logs, Nitro VXLAN Mirroring & CW Alarm
└── scripts/
    ├── verify_stage2.sh              # Automated Edge, OAC, Multi-AZ & WAF Rate-Limit verification
    ├── run_stage3_partB_ir.sh        # SSM Micro-Segmentation, VXLAN capture & INC-2026-001 IR drill
    ├── run_stage3_partB_athena.sh    # Amazon Athena SQL threat hunting & sanitized telemetry export
    ├── prepare_evidence.py           # Automated PDF screenshot extractor, auto-cropper & OPSEC redactor
    └── cleanup_all.sh                # Automated reverse-dependency teardown & 15-point audit
```
