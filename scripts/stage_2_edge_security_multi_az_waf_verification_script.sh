#!/bin/bash
# DEPI Enterprise AWS Security Architecture — Stage 2 Verification Script (M4 & M5)
# Verifies CloudFront Security Headers, Multi-AZ ALB + RDS telemetry, S3 OAC Cache Hit,
# Route 53 Global Health Checks, and AWS WAFv2 Rate-Limit Blocking (>100 reqs / 5 min).
set -e
source ~/depi_state.env

echo "=== 0. LOADED STATE CHECK ==="
echo "CloudFrontDomain:     $CloudFrontDomain"
echo "Route53HealthCheckId: $Route53HealthCheckId"

echo ""
echo "=== 1. GET Live Portal Headers (Expect HTTP/2 200 + Security Headers) ==="
curl -si "https://$CloudFrontDomain/" | head -n 18

echo ""
echo "=== 2. Multi-AZ ALB + Private RDS Live Telemetry (4 Requests, Secret Redacted) ==="
for i in 1 2 3 4; do
  curl -s "https://$CloudFrontDomain/api/status" | sed -E 's/"origin_verify": "[^"]+"/"origin_verify": "[REDACTED]"/g'
  echo ""
done

echo ""
echo "=== 3. S3 OAC Cache Hit Check (Expect Hit from cloudfront) ==="
curl -sI "https://$CloudFrontDomain/static/banner.html" | grep -iE "^(HTTP/|x-cache|age|server)"

echo ""
echo "=== 4. Route 53 Health Check Status ==="
aws route53 get-health-check-status --health-check-id "$Route53HealthCheckId" \
  --query 'HealthCheckObservations[0:4].[Region,StatusReport.Status]' --output table

echo ""
echo "=== 5. AWS WAF Rate-Limit Test (>100 reqs / 5 min -> Block) ==="
echo "Sending 120 burst requests to exceed the 100-request threshold..."
BURST=$(for i in $(seq 1 120); do curl -s -o /dev/null -w "%{http_code}\n" "https://$CloudFrontDomain/static/banner.html"; done)
echo "Burst (120 reqs): 200 OK = $(echo "$BURST" | grep -c '^200$' || true) | 403 Blocked = $(echo "$BURST" | grep -c '^403$' || true)"

for round in 1 2 3; do
  echo "Waiting 30s for AWS WAF rate-counter aggregation (Check $round/3)..."
  sleep 30
  CHECK=$(for i in $(seq 1 20); do curl -s -o /dev/null -w "%{http_code}\n" "https://$CloudFrontDomain/static/banner.html"; done)
  C200=$(echo "$CHECK" | grep -c '^200$' || true)
  C403=$(echo "$CHECK" | grep -c '^403$' || true)
  echo "Check $round (20 reqs): 200 OK = $C200 | 403 WAF Blocked = $C403"
  if [ "$C403" -gt 0 ]; then
    echo ">>> WAF RATE-LIMIT BLOCK VERIFIED! <<<"
    break
  fi
done