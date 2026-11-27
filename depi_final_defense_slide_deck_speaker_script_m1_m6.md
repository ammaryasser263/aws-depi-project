# DEPI Final Defense Kit — Slide Deck Outline, Speaker Script & Q&A Prep

**Project:** Enterprise Multi-AZ AWS Cloud Security & Incident Response Architecture  
**Live Interactive Demo:** `https://ammaryasser263.github.io/aws-depi-project/`  
**Target Presentation Duration:** 12–15 minutes (+ 5 minutes Instructor Q&A)

---

## Team Speaking Schedule

| Segment | Role | Speaker | Slides | Est. Time |
| :--- | :--- | :--- | :--- | :--- |
| Opening & Core Network | **M1** | **Ammar Yaser** | Slides 1–3 | 2.5 min |
| Compute, RDS & Zero-Trust | **M2** | **Mohammed Sameh** | Slides 4–5 | 2.5 min |
| Hybrid Connectivity | **M3** | **Faris Deyaa** | Slide 6 | 1.5 min |
| Edge Delivery & OAC | **M4** | **Mohammed Khaleel** | Slide 7 | 1.5 min |
| Edge WAF & DDoS Defense | **M5** | **Ahmed Sobhey** | Slide 8 | 1.5 min |
| SOC, Forensics, IR & FinOps | **M6** | **Ammar Yaser** | Slides 9–12 | 4.0 min |

> **Pro Presentation Tip:** Keep your live GitHub Pages dashboard (`https://ammaryasser263.github.io/aws-depi-project/`) open in **Projector Mode** in another browser tab so each speaker can trigger their matching animated scenario live during the defense!

---

## Slide-by-Slide Outline & Word-for-Word Speaker Script

### Slide 1 — Title & Executive Summary *(Ammar Yaser — 45s)*
* **Visual:** Project Title, Team Roster (M1–M6), QR code / link to `ammaryasser263.github.io/aws-depi-project`, and the 5 KPI badges (`3 IaC Stacks`, `8 Subnets / 7 SGs`, `25,198 Flows`, `3s IR Gap`, `0 ms Downtime`).
* **Speaker Script:**
  > "Good evening everyone. Today our team is proud to present our **Enterprise Multi-AZ AWS Cloud Security & Incident Response Architecture**, engineered for the DEPI AWS Security Track. Instead of clicking through manual setups, we deployed the entire environment in `us-east-1` using **three modular CloudFormation Infrastructure-as-Code stacks**, tested every single security control against live attacks, executed a real zero-downtime Incident Response containment drill, and built a live interactive dashboard powered by our real captured AWS telemetry."

---

### Slide 2 — Architecture Blueprint & Defense-in-Depth Strategy *(Ammar Yaser — 45s)*
* **Visual:** `AWS DEPI Diagram.png` + Screenshot **01** (`01_cfn_stacks.png` showing all 3 `CREATE_COMPLETE` stacks).
* **Bullet Points:**
  * 4 Defense Zones: Global Edge Perimeter → Multi-AZ Core VPC → Hybrid Hub → SOC & Forensics Plane.
  * 100% IaC reproducibility (`depi-stack1-core`, `depi-stack2-edge-hybrid`, `depi-stack3-soc`).
  * Zero SSH keys, zero public EC2/RDS IPs, and least-privilege SG chaining.
* **Speaker Script:**
  > "Our architecture follows Defense-in-Depth across four zones. Every resource was provisioned through three CloudFormation stacks—giving us repeatable, auditable deployments. Let's walk through each layer starting with the Core Network foundation."

---

### Slide 3 — M1: Core Multi-AZ Network & PrivateLink *(Ammar Yaser — 60s)*
* **Visual:** Screenshot **02** (`02_vpc_resource_map.png`), **04** (`04_rtb_app_routes.png`), **05** (`05_rtb_db_isolated.png`), **06** (`06_nat_and_endpoints.png`).
* **Bullet Points:**
  * VPC `vpc-0ccc252f51399d53d` (`10.0.0.0/16`) spanning `us-east-1a` & `us-east-1b`.
  * **8 Tiered Subnets:** 2 Public, 2 Private App, 2 Isolated DB, 2 PrivateLink Endpoints.
  * **Zero-Internet DB Route Table:** Contains *only* `10.0.0.0/16 → local`.
  * **AWS PrivateLink:** S3 Gateway Endpoint + KMS Interface Endpoint keep AWS API traffic off the public internet.
* **Speaker Script:**
  > "For M1, I designed our core Multi-AZ VPC with 8 segmented subnets across two Availability Zones. Notice our isolated database route table: it has *no* route to the Internet Gateway or even the NAT Gateway—only local VPC traffic. Outbound patching for our private app servers flows strictly through a managed NAT Gateway, while S3 and KMS traffic stays completely inside the AWS private backbone using Gateway and Interface VPC Endpoints. Now I'll hand over to **Mohammed Sameh** for M2."

---

### Slide 4 — M2: Compute, Origin-Locked ALB & Multi-AZ Private RDS *(Mohammed Sameh — 75s)*
* **Visual:** Screenshot **07** (`07_iam_ssm_role.png`), **08** (`08_ec2_private_fleet.png`), **09** (`09_alb_origin_lock_rule.png`), **10** (`10_tg_multi_az_healthy.png`), **11–12** (RDS Connectivity & Encryption).
* **Bullet Points:**
  * **Zero SSH Architecture:** All 3 private EC2s (`AppEc2A`, `AppEc2B`, `SensorEc2`) have blank Public IPv4s and are managed passwordlessly via **AWS Systems Manager (SSM)**.
  * **Two-Layer ALB Origin Lock:** Inbound SG allows **only** CloudFront Managed Prefix List `pl-3b927c52`, plus Listener Rule Priority 1 validates `X-Origin-Verify` (default action returns `403`).
  * **Multi-AZ Encrypted RDS MySQL 8.0:** `Publicly accessible: No`, synchronous replication, KMS encrypted, serving live queries in `1.30–3.19 ms`.
* **Speaker Script:**
  > "Thanks Ammar. For M2, we eliminated two of the biggest cloud attack surfaces: exposed SSH ports and public databases. All three EC2 instances have zero public IP addresses and no SSH key pairs—administration runs exclusively over IAM-authenticated AWS Systems Manager. At the load balancer, we implemented a two-layer origin lock: our ALB Security Group only accepts packets from AWS's CloudFront Prefix List `pl-3b927c52`, and our listener forwards traffic only when a secret `X-Origin-Verify` header matches—otherwise it drops with `403 Forbidden`. Behind it sits a Multi-AZ, storage-encrypted Private RDS MySQL instance."

---

### Slide 5 — M2: Zero-Trust Micro-Segmentation (7 SGs & 3 NACLs) *(Mohammed Sameh — 75s)*
* **Visual:** Screenshot **13–17** (Chained SGs + `0/0` Quarantine SG), **18–20** (3 NACLs), plus **Live Dashboard Tab 1 → Click Scenario 3 (Micro-Segmentation)**.
* **Bullet Points:**
  * **7 Chained Security Groups:** `ALB SG → App SG → RDS SG` (referencing SG IDs, never broad CIDRs).
  * **3 Stateless NACLs:** Public tier explicitly **DENYs TCP 22 & 3389** (Rules 90/95); App tier permits VXLAN `UDP 4789`; DB tier restricts inbound `3306` strictly to App Subnets.
  * **Live SSM Proof:** `AppEc2A → RDS:3306` connected in **`0.02s`**, while `SensorEc2 → RDS:3306` hit **`TIMEOUT` (Blocked)**.
* **Speaker Script:**
  > "To enforce Zero-Trust internally, we chained 7 stateful Security Groups backed by 3 stateless Network ACLs—explicitly denying SSH and RDP at the public subnet boundary. We proved least privilege live via SSM: `AppEc2A` connected to Private RDS `10.0.21.209:3306` in `0.02 seconds`, whereas our SecOps Sensor in the exact same private tier immediately timed out because RDS only trusts the App Security Group. Next, **Faris Deyaa** will walk us through Hybrid Connectivity."

---

### Slide 6 — M3: Hybrid Cloud Connectivity Hub *(Faris Deyaa — 90s)*
* **Visual:** Screenshot **21** (`21_vpc_peering.png`), **22** (`22_tgw_and_attachments.png`), **23** (`23_site_to_site_vpn.png`), **24** (`24_client_vpn.png`).
* **Bullet Points:**
  * **VPC Peering (`pcx-0dff58b80a81f011e`):** Active private L3 interconnect to Partner VPC (`10.1.0.0/16`).
  * **Transit Gateway Hub (`tgw-08127ac4228b8e67d`):** Scalable hub-and-spoke routing connecting Core VPC to On-Premises HQ (`192.168.0.0/16`).
  * **Site-to-Site IPsec VPN (`vpn-00af7eceb57adda70`):** Attached directly to TGW with Customer Gateway (`198.51.100.10`).
  * **Mutual-TLS Client VPN (`cvpn-endpoint-0d02c6eba7e6fe64f`):** Certificate-authenticated remote engineer pool (`172.16.0.0/22`) authorized into `10.0.0.0/16`.
* **Speaker Script:**
  > "Thank you Mohammed. Real enterprises don't live in an isolated VPC, so for M3 I built three distinct hybrid connectivity patterns. First, an Active VPC Peering connection to a `10.1.0.0/16` Partner VPC for low-latency service integration. Second, an AWS Transit Gateway hub attached to both our Core VPC and a Site-to-Site IPsec VPN to simulate an on-premises HQ on `192.168.0.0/16`—avoiding full-mesh routing complexity as networks scale. Third, a Mutual-TLS AWS Client VPN endpoint with an ACM certificate, giving authorized engineers encrypted access to private subnets without exposing a bastion host. Now **Mohammed Khaleel** will cover Edge Delivery."

---

### Slide 7 — M4: Edge Delivery, CloudFront OAC & Global Resilience *(Mohammed Khaleel — 90s)*
* **Visual:** Screenshot **25** (Private S3 + OAC Policy), **26–28** (CloudFront Origins, Behaviors & Security Headers), **31** (Route 53 `Healthy`), **34** (S3 OAC `200 OK` vs Direct S3 `AccessDenied`).
* **Bullet Points:**
  * **CloudFront Dual-Origin (`E16RR6M1V2GLGW`):** `/static/*` cached from Private S3 via **SigV4 OAC** (`200 OK Hit from cloudfront`); dynamic routes forwarded to locked ALB.
  * **Direct S3 Bypass Blocked:** Public access completely blocked; direct bucket URL returns **`403 AccessDenied`**.
  * **HTTP Security Headers Policy:** Enforces `HSTS`, `CSP`, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, and `HTTP → HTTPS 301`.
  * **Route 53 Health Check (`eda2199c-...5d99`):** Verified **`Healthy` (`200 OK`)** across 4 global probe regions (`us-east-1`, `us-west-1`, `ap-northeast-1`).
* **Speaker Script:**
  > "Thanks Faris. For M4, we built a resilient, zero-trust global edge layer using Amazon CloudFront and Route 53. Our static assets live in a completely private S3 bucket secured with Origin Access Control using SigV4 signing—so accessing `/static/banner.html` through CloudFront returns a cached `200 OK Hit`, while anyone hitting the S3 bucket directly gets `403 AccessDenied`. CloudFront also enforces HTTPS via `301` redirect and injects hardened security headers including HSTS, CSP, and `X-Frame-Options: DENY`. Finally, Route 53 continuously monitors `/health` every 10 seconds and verified Healthy across four global regions. Next, **Ahmed Sobhey** will present Edge WAF & DDoS Defense."

---

### Slide 8 — M5: Edge Defense — AWS WAFv2 & Live Attack Blocking *(Ahmed Sobhey — 90s)*
* **Visual:** Screenshot **29** (7 WAF Rules), **30** (WAF Logging & Sampled Blocks), **35** (SQLi `403`), **36** (XSS `403`), plus **Live Dashboard Tab 1 → Click Scenario 2 (Edge Attacks)**.
* **Bullet Points:**
  * **Global WAFv2 Web ACL (`depi-waf-acl-edge-prod`):** Attached directly at CloudFront edge to stop malicious traffic before it ever reaches our VPC.
  * **7 Active Rules:** 6 AWS Managed Rule Groups (Common, KnownBadInputs, SQLi, Linux, IP Reputation, Anonymous IP) + **Rate-Limit Rule (`100 requests / 5 minutes / IP`)**.
  * **Live Verified Mitigation:**
    * SQL Injection (`1' OR '1'='1`) → **`403 Blocked`**
    * Cross-Site Scripting (`<script>alert(1)</script>`) → **`403 Blocked`**
    * HTTP Flood Burst (120 reqs) → **`20 / 20` follow-up requests blocked (`403`)**
  * Full audit logging enabled to `aws-waf-logs-depi-edge-prod`.
* **Speaker Script:**
  > "Thanks Mohammed. For M5, we protected the edge against Layer-7 web exploits and HTTP flood attacks using AWS WAFv2 attached to CloudFront. Our Web ACL combines six AWS Managed Rule Groups—covering OWASP Top 10 vectors like SQLi, XSS, and bad IP reputations—with a custom IP rate-limiting rule set to 100 requests per 5 minutes. We validated every rule live: clicking our portal's SQLi and XSS test payloads immediately returned `403 Forbidden`, and firing a 120-request HTTP flood triggered our rate limiter, blocking 20 out of 20 follow-up requests—with every event logged to CloudWatch. Now back to **Ammar** for M6: SOC, Forensics, and our live IR drill."

---

### Slide 9 — M6: SOC Visibility — Dual VPC Flow Logs & Nitro Traffic Mirroring *(Ammar Yaser — 60s)*
* **Visual:** Screenshot **37** (Dual Flow Logs), **38** (Traffic Mirroring Session), plus **Live Dashboard Tab 2 (VXLAN Packet Viewer)**.
* **Bullet Points:**
  * **Dual VPC Flow Logs:** Capturing `ALL` traffic (60s aggregation) simultaneously to **S3** (`fl-049f520a450e78a7e`) for Athena SQL and **CloudWatch Logs** (`fl-045bb608db9d10558`) for real-time alarming.
  * **AWS Nitro VPC Traffic Mirroring (`tms-0eb3d11de06823091`):** Out-of-band hypervisor mirroring of `AppEc2A` (`eni-095c39138e59cfba3`) → `SensorEc2` (`10.0.12.96`) over **VXLAN UDP 4789 (`VNI 100`)**.
  * **Live Packet Proof:** `tcpdump` on `ens5` captured **8 VXLAN-encapsulated HTTP packets** with **0 kernel drops**.
* **Speaker Script:**
  > "Thanks Ahmed. Assume-breach security means visibility inside the VPC is just as critical as the perimeter. In Stack 3, I deployed Dual VPC Flow Logs to S3 and CloudWatch, alongside hypervisor-level AWS Nitro Traffic Mirroring. Unlike host-based agents that an attacker could disable, Traffic Mirroring copies packets directly off the ENI wrapped in VXLAN `VNI 100` to our isolated SecOps Sensor—where `tcpdump` captured 8 live packets with zero kernel drops."

---

### Slide 10 — M6: Live Incident Response Drill (`INC-2026-001`) *(Ammar Yaser — 90s)*
* **Visual:** Screenshot **40** (Quarantined EC2 running with `0/0` SG), **41** (ALB `AppEc2A Unhealthy` / `AppEc2B Healthy`), **42** (Encrypted EBS Snapshot), **43** (`In alarm`), **49** (CloudTrail), plus **Live Dashboard Tab 1 → Click Scenario 5 (IR Drill)** & **Tab 3 (Replay 5-Step Drill)**.
* **Bullet Points:**
  * **Step 1 (`22:31:44 UTC`):** Swapped compromised `AppEc2A` (`i-01d4395b436c650b8`) to `depi-sg-ir-quarantine` (**0 Inbound / 0 Outbound**). Kept EC2 **running** to preserve volatile RAM.
  * **Step 2 (`22:31:47 UTC` — +3s):** Created encrypted EBS forensic snapshot **`snap-05325b5d905ed9778`** (`100% completed`, tagged `INC-2026-001`).
  * **Step 3 (`22:32:34 UTC`):** Multi-AZ ALB automatically drained `us-east-1a` and served **100% of live traffic** from `us-east-1b` (`0.93–4.06 ms` RDS) with **0 ms service downtime**.
  * **Step 4:** CloudWatch Alarm `depi-soc-rejected-traffic-alarm` flipped to **`ALARM`** (`4.0 >= 1.0`).
* **Speaker Script:**
  > "Next, we executed a live Incident Response drill—`INC-2026-001`. At `22:31:44 UTC`, we isolated `AppEc2A` by swapping its Security Group to our zero-rule Quarantine SG while intentionally keeping the instance *running* to preserve volatile memory and active network sockets. Just **three seconds later**, at `22:31:47 UTC`, we triggered an encrypted forensic EBS snapshot—both timestamps immutably recorded in CloudTrail. Meanwhile, our Multi-AZ ALB automatically failed over 100% of user traffic to `us-east-1b` with zero downtime, and our CloudWatch security alarm fired immediately."

---

### Slide 11 — M6: Amazon Athena Serverless SQL Threat Hunting *(Ammar Yaser — 45s)*
* **Visual:** Screenshot **47** (`47_athena_sql_hunting.png`), **48** (S3 `.log.gz` files), plus **Live Dashboard Tab 2 (Switch Queries 1 → 2 → 3)**.
* **Bullet Points:**
  * Queried **`25,198` live VPC flows** directly on S3 (`depi_soc_db.vpc_flow_logs`): **`22,635 ACCEPT` (89.8%)** vs. **`2,563 REJECT` (10.2%)**.
  * **Quarantine Proof in SQL:** Confirmed **`152` ALB `REJECT` flows** (`83` + `69`) attempting to reach quarantined `10.0.11.211:80`, plus **`40` outbound `REJECT` flows** (`24` HTTPS + `16` NTP) stopped cold on `eni-095c39138e59cfba3`.
  * **Real-World Threat Detection:** Caught real internet scanners probing Telnet (`23`) and SSH (`22`), all dropped cleanly at the perimeter.
* **Speaker Script:**
  > "To close the forensic loop, we ran serverless SQL threat hunting in Amazon Athena directly over our S3 Flow Logs—analyzing 25,198 flows. Athena gave us mathematical proof that our quarantine held: 152 inbound ALB health checks and 40 outbound HTTPS/NTP attempts from the isolated host were completely rejected, while real external Telnet and SSH scanners on the internet were blocked at our public perimeter."

---

### Slide 12 — FinOps Zero-Cost Hygiene & Production Roadmap *(Ammar Yaser — 45s)*
* **Visual:** Live Dashboard **Tab 4 (Zero-Cost Teardown Audit Strip: 15/15 Checks = 0)** + Tab 3 **Production Hardening Recommendations**.
* **Bullet Points:**
  * **Automated FinOps Cleanup (`cleanup_all.sh`):** Purged versioned S3 buckets, dropped Athena DB, deleted forensic snapshot & ACM cert, tore down Stacks `3 → 2 → 1`, and passed **15 / 15 Zero-Cost Audits**.
  * **Production Hardening Roadmap:**
    1. Enforce hardware MFA on root & execute IR playbooks via a dedicated least-privilege `IR-Responder-Role`.
    2. Automate containment via **EventBridge + AWS Lambda (SOAR)** triggered by GuardDuty & CloudWatch Alarms.
    3. Automate `X-Origin-Verify` rotation via **AWS Secrets Manager**.
* **Speaker Script:**
  > "Finally, good cloud security engineers are also responsible FinOps stewards. After archiving all 49 screenshots and raw telemetry logs, our automated teardown script cleanly deleted all three stacks and passed a 15-point audit confirming zero leftover billable resources. Looking ahead to Tier-1 production, we also documented a hardening roadmap: moving IR execution to a dedicated least-privilege IAM role, automating containment via EventBridge and Lambda, and rotating our origin header token through AWS Secrets Manager. Thank you—we're ready for your questions!"

---

## Top 10 Tough Instructor Q&A Cheat Sheet

1. **Q: Why did you keep `AppEc2A` running during IR quarantine instead of stopping or terminating it?**  
   **A:** Stopping or terminating an EC2 instance immediately destroys volatile memory (RAM), active process trees, and in-memory malware artifacts. Swapping it to a `0` Inbound / `0` Outbound Security Group (`depi-sg-ir-quarantine`) cuts off C2 exfiltration and lateral movement instantly while preserving volatile state for forensics and taking an encrypted EBS snapshot.

2. **Q: Why did CloudTrail show `root` executing `ModifyInstanceAttribute` and `CreateSnapshot`?**  
   **A:** This lab was executed in a single-account training sandbox. As highlighted in our Production Hardening section, in a production enterprise environment root is locked with hardware MFA and never used for operations—containment is delegated to a dedicated, least-privilege IAM `IR-Responder-Role` (or automated via EventBridge + Lambda).

3. **Q: Why did you use *both* the CloudFront Prefix List (`pl-3b927c52`) AND the `X-Origin-Verify` header on the ALB?**  
   **A:** Defense-in-Depth. The Prefix List stops direct IP scans from the open internet at Layer 4, while `X-Origin-Verify` prevents another AWS customer from pointing *their* own CloudFront distribution at our ALB DNS name (since all CloudFront distributions share the same AWS Managed Prefix List).

4. **Q: Why does your architecture use *both* Security Groups and NACLs?**  
   **A:** Security Groups are stateful and allow-only (ideal for fine-grained SG-to-SG micro-segmentation like `App SG → RDS SG`). NACLs are stateless and support explicit `DENY` rules at the subnet boundary—allowing us to enforce hard guardrails like explicitly denying TCP `22` and `3389` on Public Subnets (Rules 90 & 95) even if someone misconfigures an SG later.

5. **Q: Why use AWS Nitro Traffic Mirroring instead of installing a packet capture agent on `AppEc2A`?**  
   **A:** Traffic Mirroring operates out-of-band at the AWS Nitro hypervisor layer. Even if an attacker achieves root privileges inside `AppEc2A`, they cannot detect, tamper with, or disable the VXLAN mirror stream flowing to the isolated SecOps Sensor.

6. **Q: Why send VPC Flow Logs to *both* CloudWatch Logs and S3?**  
   **A:** Each destination solves a different SOC need: **CloudWatch Logs** enables near-real-time Metric Filters and automated Security Alarms (`depi-soc-rejected-traffic-alarm`), while **S3** provides low-cost long-term forensic archival and serverless SQL threat hunting across thousands of flows via **Amazon Athena**.

7. **Q: Why deploy a Transit Gateway if you only had one Core VPC and one VPN?**  
   **A:** To design for enterprise scale. While VPC Peering (`pcx-0dff58b80a81f011e`) is ideal for a point-to-point partner link, Transit Gateway provides a non-transitive hub-and-spoke backbone so adding dozens of future spoke VPCs or branch VPNs requires only one attachment each instead of $O(n^2)$ peering meshes.

8. **Q: How did you verify that your S3 static bucket cannot be bypassed directly?**  
   **A:** We enabled `Block all public access`, attached a CloudFront Origin Access Control (`SigV4`), and scoped the S3 bucket policy strictly to `AWS:SourceArn` matching our distribution ID (`E16RR6M1V2GLGW`). Live testing proved `200 OK (Hit from cloudfront)` via the CDN vs. `403 AccessDenied` directly on S3.

9. **Q: Why did you use `100 requests / 5 minutes` on AWS WAF instead of a higher number?**  
   **A:** `100` is the lowest threshold supported by AWS WAF rate-based rules, allowing us to safely verify real `403` flood mitigation (`20/20` blocked) in a controlled lab test without generating excessive traffic. In production, the threshold is tuned to baseline legitimate peak traffic per IP.

10. **Q: How did you ensure zero surprise AWS charges after finishing the project?**  
    **A:** We wrote an idempotent teardown script (`cleanup_all.sh`) that empties versioned S3 buckets via Boto3, deletes CLI-created resources (forensic EBS snapshot & ACM cert), removes all 3 stacks in reverse dependency order (`Stack 3 → 2 → 1`), and runs a 15-point CLI audit verifying `0` remaining billable resources.