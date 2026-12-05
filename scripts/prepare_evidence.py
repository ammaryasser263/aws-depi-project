#!/usr/bin/env python3
"""
AWS Enterprise Security & SOC Architecture — Automated Evidence Processor
=========================================================================
Extracts the 26 curated hero screenshots directly from the original lossless
PNG screenshots folder (recommended for 100% native Full-HD pixel sharpness)
or from AWS.pdf as a high-resolution fallback.

Automatically:
  1. Applies OPSEC redactions BEFORE cropping (e.g., X-Origin-Verify secret token).
  2. Crops out browser sidebars, personal bookmarks bars, and the Windows taskbar.
  3. On browser proof pages (Portal, SQLi 403, S3 Direct 403), stitches the clean
     URL address bar directly onto the viewport so personal bookmarks are removed
     while the exact attack/bypass URL remains 100% visible.
  4. Strips Dark Reader CSS artifacts on S3 XML error pages.
  5. Saves 100% lossless native-resolution PNGs (no downscaling blur) into ./evidence/.

Usage (Windows PowerShell — Native Lossless Quality):
  python prepare_evidence.py --screenshots Screenshots --out evidence

Fallback Usage (from PDF):
  python prepare_evidence.py --pdf AWS.pdf --out evidence
"""

from __future__ import annotations

import argparse
import io
import sys
from dataclasses import dataclass, field
from pathlib import Path
from typing import List, Optional, Tuple

try:
    from PIL import Image, ImageDraw, ImageFont
except ImportError:
    print("[ERROR] Pillow is not installed. Run: python -m pip install pillow")
    sys.exit(1)

# Optional PyMuPDF import (only required if running in --pdf fallback mode)
try:
    import fitz  # type: ignore
except ImportError:
    fitz = None


# Normalized bounding box: (left, top, right, bottom) in range [0.0, 1.0]
BBox = Tuple[float, float, float, float]

# Removes left browser sidebar (~3.0%), top URL + bookmarks bar (~9.4%), and bottom taskbar (~4.7%)
DEFAULT_CROP: BBox = (0.030, 0.094, 0.996, 0.953)

# Clean browser address bar strip ONLY (strictly excludes personal bookmarks bar below y=0.047)
URL_BAR_Y: Tuple[float, float] = (0.002, 0.047)

SUPPORTED_IMG_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".bmp"}


@dataclass
class RedactionBox:
    """Defines a normalized rectangle and optional PDF text search target for OPSEC masking."""
    bbox: BBox
    label: str = "[REDACTED]"
    search_text: Optional[str] = None
    fill: Tuple[int, int, int] = (24, 12, 18)
    outline: Tuple[int, int, int] = (239, 68, 68)
    text_color: Tuple[int, int, int] = (254, 202, 202)


@dataclass
class EvidenceSpec:
    """Configuration for extracting, sanitizing, and cropping a single evidence screenshot."""
    page_num: int
    filename: str
    zone: str
    description: str
    crop: BBox = DEFAULT_CROP
    keep_url_bar: bool = False
    redactions: List[RedactionBox] = field(default_factory=list)


# Curated 26-Screenshot Manifest mapped 1:1 with Screenshots/ (sorted) and AWS.pdf pages
EVIDENCE_MANIFEST: List[EvidenceSpec] = [
    # --- ZONE 1: GLOBAL EDGE PERIMETER & WAF (6 Screenshots) ---
    EvidenceSpec(
        page_num=39,
        filename="01_edge_waf_rules.png",
        zone="Zone 1",
        description="AWS WAFv2 Protection Pack (7 Active Rules: Rate Limit + 6 Managed Rule Groups)",
    ),
    EvidenceSpec(
        page_num=45,
        filename="02_edge_waf_sqli_403.png",
        zone="Zone 1",
        description="Live SQLi Probe (?id=1' OR '1'='1) Blocked 403 at CloudFront Edge",
        crop=(0.030, 0.094, 0.996, 0.580),
        keep_url_bar=True,
    ),
    EvidenceSpec(
        page_num=34,
        filename="03_edge_s3_oac_policy.png",
        zone="Zone 1",
        description="Private S3 Origin: Block All Public Access ON + CloudFront SigV4 OAC Policy",
    ),
    EvidenceSpec(
        page_num=48,
        filename="04_edge_s3_direct_403.png",
        zone="Zone 1",
        description="Direct S3 Origin Bypass Blocked (403 AccessDenied XML — CSS Artifacts Cropped)",
        crop=(0.030, 0.094, 0.996, 0.256),
        keep_url_bar=True,
    ),
    EvidenceSpec(
        page_num=38,
        filename="05_edge_cf_headers.png",
        zone="Zone 1",
        description="CloudFront Security Headers Policy (HSTS, CSP, X-Frame-Options DENY, nosniff)",
    ),
    EvidenceSpec(
        page_num=43,
        filename="06_edge_route53_healthy.png",
        zone="Zone 1",
        description="Route 53 Multi-Region Health Check (eda2199c-...5d99 — Healthy HTTPS /health)",
    ),

    # --- ZONE 2: MULTI-AZ CORE VPC & ZERO-TRUST MICRO-SEGMENTATION (8 Screenshots) ---
    EvidenceSpec(
        page_num=1,
        filename="07_vpc_resource_map.png",
        zone="Zone 2",
        description="Core VPC Resource Map (8 Tiered Subnets, 5 RTBs, IGW, NAT GW, S3 VPCE)",
    ),
    EvidenceSpec(
        page_num=3,
        filename="08_vpc_rtb_private_app.png",
        zone="Zone 2",
        description="Private App Route Table (NAT, S3 VPCE, Peering 10.1.0.0/16, TGW 192.168.0.0/16)",
    ),
    EvidenceSpec(
        page_num=4,
        filename="09_vpc_rtb_db_isolated.png",
        zone="Zone 2",
        description="Isolated DB Route Table (10.0.0.0/16 -> local ONLY — Zero Internet Route)",
    ),
    EvidenceSpec(
        page_num=8,
        filename="10_compute_ec2_zero_ssh.png",
        zone="Zone 2",
        description="Private Zero-SSH EC2 Fleet (3 Running Instances, 3/3 Checks Passed, No Public IPs)",
    ),
    EvidenceSpec(
        page_num=9,
        filename="11_compute_alb_origin_lock.png",
        zone="Zone 2",
        description="ALB Origin Lock (X-Origin-Verify = [REDACTED] + Default 403 Action)",
        redactions=[
            RedactionBox(
                bbox=(0.413, 0.596, 0.520, 0.620),
                label="[REDACTED]",
                search_text="DEPI-AWS-Sec-2026",
            )
        ],
    ),
    EvidenceSpec(
        page_num=12,
        filename="12_db_rds_multiaz_kms.png",
        zone="Zone 2",
        description="Private Multi-AZ Encrypted RDS MySQL 8.0 (Multi-AZ: Yes, KMS aws/rds)",
    ),
    EvidenceSpec(
        page_num=26,
        filename="13_sec_nacl_public_deny.png",
        zone="Zone 2",
        description="Public Tier Stateless NACL (Explicit DENY TCP 22 SSH & TCP 3389 RDP)",
    ),
    EvidenceSpec(
        page_num=44,
        filename="14_app_live_portal_multiaz.png",
        zone="Zone 2",
        description="Live Security Portal via CloudFront (AppEc2A us-east-1a + RDS Connected 2.33 ms)",
        keep_url_bar=True,
    ),

    # --- ZONE 3: HYBRID CLOUD CONNECTIVITY (4 Screenshots) ---
    EvidenceSpec(
        page_num=29,
        filename="15_hybrid_vpc_peering.png",
        zone="Zone 3",
        description="Active VPC Peering Connection (pcx-0dff58b80a81f011e: 10.0.0.0/16 <-> 10.1.0.0/16)",
    ),
    EvidenceSpec(
        page_num=30,
        filename="16_hybrid_tgw_attachments.png",
        zone="Zone 3",
        description="AWS Transit Gateway Hub Attachments (Core VPC & Site-to-Site VPN Available)",
    ),
    EvidenceSpec(
        page_num=31,
        filename="17_hybrid_s2s_ipsec_vpn.png",
        zone="Zone 3",
        description="Site-to-Site IPsec VPN (vpn-00af7eceb57adda70, CGW 198.51.100.10, Dual Tunnels)",
    ),
    EvidenceSpec(
        page_num=32,
        filename="18_hybrid_client_vpn_mtls.png",
        zone="Zone 3",
        description="AWS Client VPN Endpoint (Mutual-TLS ACM Cert + Private App Subnet Association)",
    ),

    # --- ZONE 4: SOC FORENSICS, ATHENA SQL & INC-2026-001 IR DRILL (8 Screenshots) ---
    EvidenceSpec(
        page_num=49,
        filename="19_soc_dual_flow_logs.png",
        zone="Zone 4",
        description="Dual VPC Flow Logs (S3 Athena Archive + CloudWatch Logs, ALL Traffic)",
    ),
    EvidenceSpec(
        page_num=50,
        filename="20_soc_nitro_vxlan_mirror.png",
        zone="Zone 4",
        description="AWS Nitro Traffic Mirroring Session (tms-0eb3d11de06823091, VNI 100)",
    ),
    EvidenceSpec(
        page_num=54,
        filename="21_ir_quarantine_sg_active.png",
        zone="Zone 4",
        description="INC-2026-001 Quarantine: AppEc2A Running Under 0-In / 0-Out Quarantine SG",
    ),
    EvidenceSpec(
        page_num=55,
        filename="22_ir_alb_failover_ha.png",
        zone="Zone 4",
        description="Zero-Downtime ALB Failover (AZ-A Unhealthy Timed Out / AZ-B Healthy)",
    ),
    EvidenceSpec(
        page_num=61,
        filename="23_ir_ebs_forensic_snapshot.png",
        zone="Zone 4",
        description="Encrypted EBS Forensic Snapshot (snap-05325b5d905ed9778, INC-2026-001 Tags)",
    ),
    EvidenceSpec(
        page_num=64,
        filename="24_ir_cloudtrail_audit.png",
        zone="Zone 4",
        description="Immutable CloudTrail Audit Event (CreateSnapshot 22:31:47Z — +3s Gap)",
    ),
    EvidenceSpec(
        page_num=65,
        filename="25_soc_athena_sql_hunting.png",
        zone="Zone 4",
        description="Amazon Athena SQL Threat Hunting (AppEc2A ENI Post-Quarantine REJECT vs ACCEPT)",
    ),
    EvidenceSpec(
        page_num=66,
        filename="26_soc_cloudwatch_in_alarm.png",
        zone="Zone 4",
        description="CloudWatch Security Alarm (depi-soc-rejected-traffic-alarm — In alarm Spike)",
    ),
]


def load_font(size: int) -> ImageFont.ImageFont:
    """Loads a bold monospace/sans font across Windows, Linux, and macOS with safe fallback."""
    candidates = [
        "consolab.ttf",
        "arialbd.ttf",
        "C:/Windows/Fonts/consolab.ttf",
        "C:/Windows/Fonts/arialbd.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/System/Library/Fonts/Supplemental/Arial Bold.ttf",
    ]
    for font_path in candidates:
        try:
            return ImageFont.truetype(font_path, size)
        except OSError:
            continue
    return ImageFont.load_default()


def apply_redactions(
    img: Image.Image,
    redactions: List[RedactionBox],
    page: Optional[object] = None,
) -> Image.Image:
    """Draws OPSEC redaction badges using calibrated normalized coordinates (or PDF text search)."""
    if not redactions:
        return img

    w, h = img.size
    draw = ImageDraw.Draw(img)

    for r in redactions:
        x1 = int(r.bbox[0] * w)
        y1 = int(r.bbox[1] * h)
        x2 = int(r.bbox[2] * w)
        y2 = int(r.bbox[3] * h)

        # Optional text-layer refinement when processing vector/OCR PDFs
        if page is not None and r.search_text:
            try:
                hits = page.search_for(r.search_text)  # type: ignore[attr-defined]
                if hits:
                    rect = hits[0]
                    sx = w / float(page.rect.width)   # type: ignore[attr-defined]
                    sy = h / float(page.rect.height)  # type: ignore[attr-defined]
                    pad_x, pad_y = int(6 * sx), int(3 * sy)
                    x1 = max(0, int(rect.x0 * sx) - pad_x)
                    y1 = max(0, int(rect.y0 * sy) - pad_y)
                    x2 = min(w, int(rect.x1 * sx) + pad_x)
                    y2 = min(h, int(rect.y1 * sy) + pad_y)
            except Exception:
                pass

        draw.rounded_rectangle(
            [x1, y1, x2, y2],
            radius=max(4, int((y2 - y1) * 0.22)),
            fill=r.fill,
            outline=r.outline,
            width=2,
        )

        if r.label:
            font_sz = max(12, int((y2 - y1) * 0.58))
            font = load_font(font_sz)
            tb = draw.textbbox((0, 0), r.label, font=font)
            tw, th = tb[2] - tb[0], tb[3] - tb[1]
            tx = x1 + (x2 - x1 - tw) // 2
            ty = y1 + (y2 - y1 - th) // 2 - 1
            draw.text((tx, ty), r.label, fill=r.text_color, font=font)

    return img


def crop_screenshot(img: Image.Image, spec: EvidenceSpec) -> Image.Image:
    """Crops browser chrome/taskbar losslessly and optionally stitches the clean URL bar on top."""
    w, h = img.size
    cx1 = max(0, min(w - 1, int(spec.crop[0] * w)))
    cy1 = max(0, min(h - 1, int(spec.crop[1] * h)))
    cx2 = max(cx1 + 1, min(w, int(spec.crop[2] * w)))
    cy2 = max(cy1 + 1, min(h, int(spec.crop[3] * h)))

    body = img.crop((cx1, cy1, cx2, cy2))

    if not spec.keep_url_bar:
        return body

    uy1 = max(0, min(h - 1, int(URL_BAR_Y[0] * h)))
    uy2 = max(uy1 + 1, min(h, int(URL_BAR_Y[1] * h)))
    url_strip = img.crop((cx1, uy1, cx2, uy2))

    combined = Image.new("RGB", (body.width, url_strip.height + body.height))
    combined.paste(url_strip, (0, 0))
    combined.paste(body, (0, url_strip.height))
    return combined


def extract_best_pdf_image(doc: object, page: object, dpi_zoom: float) -> Image.Image:
    """Extracts the raw native embedded image from a PDF page if single-image, else renders high-DPI."""
    try:
        imgs = page.get_images(full=True)  # type: ignore[attr-defined]
        if len(imgs) == 1:
            xref = imgs[0][0]
            base = doc.extract_image(xref)  # type: ignore[attr-defined]
            if base and base.get("image"):
                return Image.open(io.BytesIO(base["image"])).convert("RGB")
    except Exception:
        pass

    pix = page.get_pixmap(matrix=fitz.Matrix(dpi_zoom, dpi_zoom), alpha=False)  # type: ignore[attr-defined]
    return Image.open(io.BytesIO(pix.tobytes("png"))).convert("RGB")


def save_processed_image(
    img: Image.Image,
    spec: EvidenceSpec,
    out_dir: Path,
    max_width: int,
    page: Optional[object] = None,
) -> Tuple[int, int, float]:
    """Applies redactions, crops, optional resize (disabled when max_width=0), and saves lossless PNG."""
    if spec.redactions:
        img = apply_redactions(img, spec.redactions, page=page)

    img = crop_screenshot(img, spec)

    # Preserve 100% native pixel sharpness when max_width <= 0
    if max_width > 0 and img.width > max_width:
        resampling_filter = getattr(Image, "Resampling", Image).LANCZOS
        ratio = max_width / float(img.width)
        new_h = int(img.height * ratio)
        img = img.resize((max_width, new_h), resampling_filter)

    out_path = out_dir / spec.filename
    img.save(out_path, format="PNG", optimize=True, compress_level=6)
    kb = out_path.stat().st_size / 1024.0
    return img.width, img.height, kb


def process_from_folder(screenshots_dir: Path, out_dir: Path, max_width: int) -> None:
    """Processes the 26 curated screenshots directly from the original lossless PNGs folder."""
    if not screenshots_dir.exists() or not screenshots_dir.is_dir():
        print(f"[ERROR] Screenshots folder not found: {screenshots_dir.resolve()}")
        sys.exit(1)

    files = sorted(
        (p for p in screenshots_dir.iterdir() if p.is_file() and p.suffix.lower() in SUPPORTED_IMG_EXTS),
        key=lambda p: p.name.lower(),
    )
    total_files = len(files)
    if total_files == 0:
        print(f"[ERROR] No PNG/JPG screenshots found in: {screenshots_dir.resolve()}")
        sys.exit(1)

    out_dir.mkdir(parents=True, exist_ok=True)
    print(f"[INFO] NATIVE LOSSLESS MODE: Found {total_files} original screenshots in ./{screenshots_dir}/")
    print(f"[INFO] Exporting 26 razor-sharp PNGs to ./{out_dir}/ (Resize: {'OFF / Native 1:1' if max_width <= 0 else f'{max_width}px'})")

    if total_files < 66:
        print(f"[WARN] Expected 67 screenshots, found {total_files}. Verify file ordering!")

    total_kb = 0.0
    exported_count = 0

    for idx, spec in enumerate(EVIDENCE_MANIFEST, start=1):
        if spec.page_num > total_files:
            print(f"  [SKIP] Index {spec.page_num} exceeds folder count ({total_files})")
            continue

        src_path = files[spec.page_num - 1]
        with Image.open(src_path) as raw_img:
            img = raw_img.convert("RGB")

        w, h, kb = save_processed_image(img, spec, out_dir, max_width=max_width)
        total_kb += kb
        exported_count += 1
        print(
            f"  [{idx:02d}/26] #{spec.page_num:02d} ({src_path.name[:24]}...) -> "
            f"{spec.filename:<32} ({w}x{h}, {kb:6.1f} KB)"
        )

    print("\n" + "=" * 78)
    print(f"DONE (NATIVE LOSSLESS): Exported {exported_count}/26 screenshots into ./{out_dir}/ ({total_kb / 1024.0:.2f} MB total)")
    print("=" * 78)


def process_from_pdf(pdf_path: Path, out_dir: Path, max_width: int, dpi_zoom: float) -> None:
    """Fallback mode: extracts raw embedded images (or high-DPI renders) from AWS.pdf."""
    if fitz is None:
        print("[ERROR] PyMuPDF is not installed. Run: python -m pip install pymupdf pillow")
        sys.exit(1)

    if not pdf_path.exists():
        print(f"[ERROR] PDF file not found: {pdf_path.resolve()}")
        sys.exit(1)

    out_dir.mkdir(parents=True, exist_ok=True)
    doc = fitz.open(str(pdf_path))
    total_pages = len(doc)
    print(f"[INFO] PDF FALLBACK MODE: Opened {pdf_path.name} ({total_pages} pages) -> Exporting to ./{out_dir}/")

    total_kb = 0.0
    exported_count = 0

    try:
        for idx, spec in enumerate(EVIDENCE_MANIFEST, start=1):
            if spec.page_num > total_pages:
                print(f"  [SKIP] Page {spec.page_num} exceeds PDF length ({total_pages})")
                continue

            page = doc[spec.page_num - 1]
            img = extract_best_pdf_image(doc, page, dpi_zoom=dpi_zoom)
            w, h, kb = save_processed_image(img, spec, out_dir, max_width=max_width, page=page)
            total_kb += kb
            exported_count += 1
            print(f"  [{idx:02d}/26] p.{spec.page_num:02d} -> {spec.filename:<32} ({w}x{h}, {kb:6.1f} KB)")
    finally:
        doc.close()

    print("\n" + "=" * 78)
    print(f"DONE (PDF MODE): Exported {exported_count}/26 screenshots into ./{out_dir}/ ({total_kb / 1024.0:.2f} MB total)")
    print("=" * 78)


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Extract, crop, and OPSEC-sanitize the 26 AWS Console evidence screenshots at native lossless quality."
    )
    parser.add_argument(
        "--screenshots",
        type=Path,
        default=None,
        help="Path to the folder containing the 67 original PNG screenshots (BEST QUALITY)",
    )
    parser.add_argument(
        "--pdf",
        type=Path,
        default=Path("AWS.pdf"),
        help="Fallback path to AWS.pdf if --screenshots is not provided",
    )
    parser.add_argument("--out", type=Path, default=Path("evidence"), help="Output directory")
    parser.add_argument(
        "--max-width",
        type=int,
        default=0,
        help="Optional max width in px (0 = keep 100%% native pixel resolution, no blur)",
    )
    parser.add_argument("--zoom", type=float, default=3.5, help="High-DPI PDF fallback zoom factor")
    args = parser.parse_args()

    # Auto-prefer ./Screenshots folder if present and user didn't explicitly pass a different source
    if args.screenshots is not None:
        process_from_folder(args.screenshots, args.out, args.max_width)
    elif Path("Screenshots").is_dir():
        process_from_folder(Path("Screenshots"), args.out, args.max_width)
    else:
        process_from_pdf(args.pdf, args.out, args.max_width, args.zoom)


if __name__ == "__main__":
    main()