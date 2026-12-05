# Live AWS Console Verification Evidence (`us-east-1`)

**Cloud Security Architect:** [Ammar Yaser](https://www.linkedin.com/in/ammaryaserabualsoud) • [← Back to Main Architecture README](./README.md) • [Launch 3D WebGL Command Center →](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)

This gallery archives **26 curated, OPSEC-sanitized AWS Management Console and live attack-verification screenshots** captured directly from the live `us-east-1` deployment prior to automated teardown (`15/15` verified). All sensitive header tokens (`X-Origin-Verify`) are redacted in compliance with portfolio security hygiene.

**Quick Navigation:** [Zone 1: Global Edge & WAF (01–06)](#zone-1--global-edge-perimeter-wafv2--cloudfront-oac-6-screenshots) • [Zone 2: Core Multi-AZ VPC & Zero-Trust (07–14)](#zone-2--multi-az-core-vpc-compute-rds--zero-trust-micro-segmentation-8-screenshots) • [Zone 3: Hybrid Connectivity (15–18)](#zone-3--hybrid-cloud-connectivity-4-screenshots) • [Zone 4: SOC Forensics & INC-2026-001 (19–26)](#zone-4--soc-forensics-athena-sql--inc-2026-001-ir-drill-8-screenshots)

---

## Zone 1 — Global Edge Perimeter, WAFv2 & CloudFront OAC (6 Screenshots)

| Evidence A | Evidence B |
| :---: | :---: |
| ![AWS WAFv2 Rules](./evidence/01_edge_waf_rules.png)<br>**01. AWS WAFv2 Protection Pack (`depi-waf-acl-edge-prod`)**<br>7 active rules: Rate-Limit (`100 reqs / 5m`) + 6 AWS Managed Rule Groups. | ![Live SQLi 403 Blocked](./evidence/02_edge_waf_sqli_403.png)<br>**02. Live SQLi Probe Blocked (`403 Forbidden`)**<br>`?id=1' OR '1'='1` terminated at CloudFront Edge before reaching VPC. |
| ![Private S3 OAC Policy](./evidence/03_edge_s3_oac_policy.png)<br>**03. Private S3 Origin + SigV4 OAC Policy**<br>Block All Public Access ON; bucket policy locked to `AWS:SourceArn`. | ![Direct S3 Bypass 403](./evidence/04_edge_s3_direct_403.png)<br>**04. Direct S3 Origin Bypass Denied (`403 AccessDenied`)**<br>Direct S3 URL blocked while CloudFront `/static/*` returns `200 Hit`. |
| ![CloudFront Security Headers](./evidence/05_edge_cf_headers.png)<br>**05. CloudFront Security Headers Policy**<br>Enforces `HSTS`, `CSP`, `X-Frame-Options: DENY`, and `nosniff`. | ![Route 53 Healthy](./evidence/06_edge_route53_healthy.png)<br>**06. Route 53 Multi-Region Health Check (`Healthy`)**<br>`eda2199c-6776-5102-0201-221d5d655d99` monitoring HTTPS `/health` (10s). |

---

## Zone 2 — Multi-AZ Core VPC, Compute, RDS & Zero-Trust Micro-Segmentation (8 Screenshots)

| Evidence A | Evidence B |
| :---: | :---: |
| ![VPC Resource Map](./evidence/07_vpc_resource_map.png)<br>**07. Core Multi-AZ VPC Resource Map (`vpc-0ccc252f51399d53d`)**<br>8 tiered subnets, 5 route tables, IGW, NAT Gateway & S3 Gateway VPCE. | ![Private App RTB](./evidence/08_vpc_rtb_private_app.png)<br>**08. Private App Route Table (`rtb-08aa62e833a7b22c2`)**<br>Routes for NAT (`0.0.0.0/0`), S3 VPCE, Peering (`10.1/16`), TGW (`192.168/16`). |
| ![Isolated DB RTB](./evidence/09_vpc_rtb_db_isolated.png)<br>**09. Isolated DB Route Table (`rtb-0f76727e9829bf93b`)**<br>Strictly `10.0.0.0/16 → local` ONLY — zero internet or NAT egress path. | ![Zero-SSH EC2 Fleet](./evidence/10_compute_ec2_zero_ssh.png)<br>**10. Private Zero-SSH EC2 Fleet (`3/3 Checks Passed`)**<br>`AppEc2A`, `AppEc2B`, and `SensorEc2` running with zero public IPv4s. |
| ![ALB Origin Lock](./evidence/11_compute_alb_origin_lock.png)<br>**11. ALB Origin Lockdown (`X-Origin-Verify [REDACTED]`)**<br>Priority 1 validates secret header; Default action returns `403`. | ![Multi-AZ RDS KMS](./evidence/12_db_rds_multiaz_kms.png)<br>**12. Private Multi-AZ Encrypted RDS MySQL 8.0**<br>`Multi-AZ: Yes`, KMS `aws/rds` encryption enabled, `Publicly Accessible: No`. |
| ![Public Tier NACL](./evidence/13_sec_nacl_public_deny.png)<br>**13. Public Tier Stateless NACL (`acl-0c592a56bd07ada10`)**<br>Explicit `DENY` on TCP `22` (SSH) & `3389` (RDP) at subnet boundary. | ![Live Portal Multi-AZ](./evidence/14_app_live_portal_multiaz.png)<br>**14. Live Security Portal via CloudFront (`us-east-1a`)**<br>`AppEc2A` connected to isolated Private RDS `:3306` in `2.33 ms`. |

---

## Zone 3 — Hybrid Cloud Connectivity (4 Screenshots)

| Evidence A | Evidence B |
| :---: | :---: |
| ![VPC Peering Active](./evidence/15_hybrid_vpc_peering.png)<br>**15. Active VPC Peering (`pcx-0dff58b80a81f011e`)**<br>Non-transitive L3 peering between Core (`10.0/16`) & Partner (`10.1/16`). | ![Transit Gateway Attachments](./evidence/16_hybrid_tgw_attachments.png)<br>**16. AWS Transit Gateway Hub (`tgw-08127ac4228b8e67d`)**<br>Both Core VPC attachment and Site-to-Site VPN attachment `Available`. |
| ![Site-to-Site IPsec VPN](./evidence/17_hybrid_s2s_ipsec_vpn.png)<br>**17. Site-to-Site IPsec VPN (`vpn-00af7eceb57adda70`)**<br>Attached to TGW with Customer Gateway `198.51.100.10` & dual tunnels. | ![Client VPN mTLS](./evidence/18_hybrid_client_vpn_mtls.png)<br>**18. AWS Client VPN (`cvpn-endpoint-0d02c6eba7e6fe64f`)**<br>Mutual-TLS ACM cert associated with Private App Subnet A (`sg-0dd39c1faec9a0340`). |

---

## Zone 4 — SOC Forensics, Athena SQL & `INC-2026-001` IR Drill (8 Screenshots)

| Evidence A | Evidence B |
| :---: | :---: |
| ![Dual VPC Flow Logs](./evidence/19_soc_dual_flow_logs.png)<br>**19. Dual VPC Flow Logs (`ALL` Traffic, 60s)**<br>Streaming simultaneously to S3 (`fl-049f520a450e78a7e`) & CloudWatch (`fl-045bb608db9d10558`). | ![Nitro Traffic Mirroring](./evidence/20_soc_nitro_vxlan_mirror.png)<br>**20. AWS Nitro Traffic Mirroring (`tms-0eb3d11de06823091`)**<br>Hypervisor-level VXLAN `VNI 100` mirroring `AppEc2A` ENI → `SensorEc2`. |
| ![IR Quarantine SG Active](./evidence/21_ir_quarantine_sg_active.png)<br>**21. `INC-2026-001` Dynamic Containment (`0 In / 0 Out`)**<br>`AppEc2A` isolated under `sg-05b8e31e1f047545a` while keeping RAM intact. | ![ALB Zero-Downtime Failover](./evidence/22_ir_alb_failover_ha.png)<br>**22. Zero-Downtime ALB Failover (`0 ms Outage`)**<br>AZ-A marked `Unhealthy (Request timed out)` while AZ-B stays `Healthy`. |
| ![EBS Forensic Snapshot](./evidence/23_ir_ebs_forensic_snapshot.png)<br>**23. Encrypted EBS Forensic Snapshot (`snap-05325b5d905ed9778`)**<br>KMS encrypted (`aws/ebs`) with chain-of-custody tag `IncidentID=INC-2026-001`. | ![CloudTrail Audit](./evidence/24_ir_cloudtrail_audit.png)<br>**24. Immutable CloudTrail Audit (`CreateSnapshot`)**<br>Verified `22:31:47Z` timestamp — exact **3.0s containment-to-snapshot gap**. |
| ![Athena SQL Hunting](./evidence/25_soc_athena_sql_hunting.png)<br>**25. Amazon Athena SQL Threat Hunting (`eni-095c39138e59cfba3`)**<br>Post-quarantine `REJECT` flows (`443`, `123`) vs. pre-IR `ACCEPT` baseline. | ![CloudWatch In Alarm](./evidence/26_soc_cloudwatch_in_alarm.png)<br>**26. CloudWatch Security Alarm (`IN ALARM`)**<br>`depi-soc-rejected-traffic-alarm` spiking cleanly above `1.0` threshold. |

---

[← Back to Main Architecture README](./README.md) • [Launch 3D WebGL Command Center →](https://ammaryasser263.github.io/aws-enterprise-security-architecture/)