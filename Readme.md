# AWS Enterprise Multi-AZ Cloud Security & SOC Architecture

[![Live 3D Command Center](https://img.shields.io/badge/LIVE_DEMO-3D_WEBGL_COMMAND_CENTER-00f0ff?style=for-the-badge)](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)
[![AWS Region](https://img.shields.io/badge/AWS_REGION-US--EAST--1-ED7100?style=for-the-badge)](https://aws.amazon.com/)
[![IaC](https://img.shields.io/badge/IAC-AWS_CLOUDFORMATION-8C4FFF?style=for-the-badge)](https://aws.amazon.com/cloudformation/)
[![Teardown Audit](https://img.shields.io/badge/TEARDOWN_AUDIT-15%2F15_VERIFIED-22c55e?style=for-the-badge)](#automated-lifecycle-teardown-audit)

**Cloud Security Architect:** [Ammar Yaser](https://www.linkedin.com/in/ammaryaserabualsoud) • [GitHub](https://github.com/ammaryasser263) • [TryHackMe](https://www.tryhackme.com/p/ammaryaser263)

An end-to-end, production-grade Multi-AZ AWS cloud security and SOC architecture provisioned via modular **AWS CloudFormation Infrastructure-as-Code**. Every layer—from global Edge WAFv2 and CloudFront OAC to chained Zero-Trust micro-segmentation, hybrid Transit Gateway/VPN connectivity, AWS Nitro VXLAN Traffic Mirroring, Amazon Athena SQL threat hunting, and a live **zero-downtime Incident Response containment drill (`INC-2026-001`)**—was deployed, attack-tested, and verified with real telemetry in `us-east-1`.

👉 **[Launch the Interactive 3D WebGL Command Center](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)**

---

## Architecture Topology

![AWS Enterprise Multi-AZ Cloud Security & SOC Architecture](./architecture-diagram.svg)

---

## Interactive 3D Command Center (`index.html`)

The repository ships with a full-screen **Three.js 3D WebGL Command Center** visualizing all 18 core services using official AWS architecture color taxonomy and interactive isometric hardware sculptures:

- **360° Interactive Topology & Cinematic Camera Presets:** Orbit, pan, zoom, and fly directly to any security zone (`Full Architecture`, `Global Edge & WAF`, `Multi-AZ Core VPC`, `Hybrid TGW/VPN`, `SOC & Forensics`).
- **6 Playable Attack & Defense Scenarios:** Live 3D fiber-optic packet streams with cometary trails for Normal Multi-AZ & OAC Flow, Edge WAF & Origin Bypass Defense, Zero-Trust Micro-Segmentation (SSM), Nitro VXLAN Traffic Mirroring, the 3-Second `INC-2026-001` IR Quarantine Drill (complete with an animated 3D Crimson Laser Quarantine Cage & live MTTR stopwatch), and Hybrid Connectivity.
- **Interactive Live Probes & Simulated SOC Stream:** Trigger on-demand 3D SQLi, XSS, HTTP Flood x8, RDS Lateral Movement, and Quarantine slams while inspecting live telemetry across `WSS://soc-stream.us-east-1`, the **Athena SQL & VXLAN Lab**, and the **38-ID Verified Inventory**.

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

## Live Incident Response Drill (`INC-2026-001`)

| Timestamp (UTC) | Action | CloudTrail / Telemetry Proof |
| :--- | :--- | :--- |
| `22:31:37Z` | **Deep Packet Capture** | Nitro Traffic Mirror Session `tms-0eb3d11de06823091` (`VXLAN UDP 4789`, `VNI 100`) captured 8 packets (`0` dropped) on `SensorEc2 (ens5)`. |
| `22:31:44Z` | **Dynamic Quarantine** | `ModifyInstanceAttribute` swapped `AppEc2A (i-01d4395b436c650b8)` to `sg-05b8e31e1f047545a` (**0 Inbound / 0 Outbound**) while keeping EC2 **running** to preserve volatile RAM. |
| `22:31:47Z` | **Forensic Preservation (+3s)** | `CreateSnapshot` captured encrypted EBS snapshot `snap-05325b5d905ed9778` (`100% completed`, `Encrypted: True`) from `vol-025250a2dd58d2971`. |
| `22:32:34Z` | **Zero-Downtime Failover** | Multi-AZ ALB drained `us-east-1a` and served **4/4 live HTTPS requests** via `AppEc2B (us-east-1b)` with `0.93–4.06 ms` RDS latency (**0 ms outage**). |
| `Post-IR` | **Athena & Alarm Confirmation** | `depi-soc-rejected-traffic-alarm` entered `ALARM`; Athena SQL verified `152` ALB `REJECT` flows and `40` blocked outbound flows on `eni-095c39138e59cfba3`. |

---

## Automated Lifecycle Teardown Audit

All live telemetry and verification outputs were archived prior to executing reverse-dependency teardown via `scripts/cleanup_all.sh`, passing a **15/15 resource audit** in `us-east-1` confirming zero residual active resources (`CloudFormation`, `EC2`, `RDS`, `NAT GW`, `EIP`, `ALB`, `VPCE`, `TGW`, `Client VPN`, `S2S VPN`, `EBS Snapshots`, `CloudFront`, `WAFv2`, `Route 53`, and `S3`).

---

## Repository Structure

```text
aws-enterprise-security-architecture/
├── index.html                        # Full-Screen 3D WebGL Interactive Command Center (GitHub Pages)
├── architecture-diagram.svg          # High-Resolution Official AWS Vector Architecture Diagram
├── README.md                         # Executive architecture documentation, topology & verified telemetry
├── stack1_core.yaml                  # CloudFormation IaC: Core Multi-AZ VPC, Compute, RDS & Micro-Segmentation
├── stack2_edge_hybrid.yaml           # CloudFormation IaC: Edge WAFv2, CloudFront OAC, Route 53 & Hybrid TGW/VPN
├── stack3_soc.yaml                   # CloudFormation IaC: Dual Flow Logs, Nitro VXLAN Mirroring & CW Alarm
└── scripts/
    ├── verify_stage2.sh              # Automated Edge, OAC, Multi-AZ & WAF Rate-Limit verification
    ├── run_stage3_partB_ir.sh        # SSM Micro-Segmentation, VXLAN capture & INC-2026-001 IR drill
    ├── run_stage3_partB_athena.sh    # Amazon Athena SQL threat hunting & sanitized telemetry export
    └── cleanup_all.sh                # Automated reverse-dependency teardown & 15-point audit
```
