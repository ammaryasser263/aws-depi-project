#!/bin/bash
# DEPI Enterprise AWS Security Architecture — Stage 3B SOC & IR Containment Drill (M2 & M6)
# Executes:
#   1. Zero-SSH SSM positive & negative micro-segmentation tests against Private RDS:3306
#   2. Live Nitro Traffic Mirroring capture (VXLAN UDP 4789, VNI 100) on SecOps Sensor
#   3. Live IR Quarantine (INC-2026-001), Encrypted EBS Forensic Snapshot & Multi-AZ Failover
set -e
REGION="us-east-1"
source ~/depi_state.env

wait_ssm() {
  local CMD_ID="$1"
  local INST_ID="$2"
  for _ in $(seq 1 25); do
    STATUS=$(aws ssm get-command-invocation --region "$REGION" --command-id "$CMD_ID" --instance-id "$INST_ID" --query 'Status' --output text 2>/dev/null || echo "Pending")
    if [[ "$STATUS" == "Success" || "$STATUS" == "Failed" || "$STATUS" == "TimedOut" ]]; then
      echo "SSM Status: $STATUS"
      aws ssm get-command-invocation --region "$REGION" --command-id "$CMD_ID" --instance-id "$INST_ID" --query 'StandardOutputContent' --output text
      ERR=$(aws ssm get-command-invocation --region "$REGION" --command-id "$CMD_ID" --instance-id "$INST_ID" --query 'StandardErrorContent' --output text)
      [ -n "$ERR" ] && echo "[stderr]: $ERR"
      return 0
    fi
    sleep 3
  done
  echo "SSM poll timed out for $CMD_ID"
}

echo "================================================================="
echo "  PART 1: ZERO-TRUST MICRO-SEGMENTATION PROOF (VIA SSM)"
echo "================================================================="
echo "--- [Positive Test] AppEc2A ($AppEc2AId) -> Private RDS:3306 (Expect SUCCEEDED) ---"
CMD_POS=$(aws ssm send-command --region "$REGION" \
  --instance-ids "$AppEc2AId" \
  --document-name "AWS-RunShellScript" \
  --parameters "commands=[\"nc -zv -w 3 $RdsEndpoint 3306 2>&1\"]" \
  --query 'Command.CommandId' --output text)
wait_ssm "$CMD_POS" "$AppEc2AId"

echo ""
echo "--- [Negative Test] SensorEc2 ($SensorEc2Id) -> Private RDS:3306 (Expect BLOCKED/TIMEOUT) ---"
CMD_NEG=$(aws ssm send-command --region "$REGION" \
  --instance-ids "$SensorEc2Id" \
  --document-name "AWS-RunShellScript" \
  --parameters "commands=[\"nc -zv -w 3 $RdsEndpoint 3306 2>&1 || echo 'BLOCKED AS EXPECTED BY LEAST-PRIVILEGE SG'\"]" \
  --query 'Command.CommandId' --output text)
wait_ssm "$CMD_NEG" "$SensorEc2Id"

echo ""
echo "================================================================="
echo "  PART 2: LIVE VPC TRAFFIC MIRRORING (VXLAN UDP 4789, VNI 100)"
echo "================================================================="
echo "Starting tcpdump listener on SecOps Sensor ($SensorEc2Id)..."
CMD_MIRROR=$(aws ssm send-command --region "$REGION" \
  --instance-ids "$SensorEc2Id" \
  --document-name "AWS-RunShellScript" \
  --parameters 'commands=["IFACE=$(ip route show default | awk '\''{print $5; exit}'\''); echo Listening on $IFACE for VXLAN UDP 4789...; sudo timeout 25 tcpdump -i $IFACE -n -v -c 8 udp port 4789 2>&1 || true"]' \
  --query 'Command.CommandId' --output text)

sleep 4
echo "Generating live HTTPS traffic through CloudFront -> ALB -> AppEc2A/B (8 requests)..."
for i in $(seq 1 8); do
  curl -s "https://$CloudFrontDomain/api/status" | grep -o '"az": *"[^"]*"' || true
done

echo "Waiting for mirrored VXLAN packet capture from Sensor..."
wait_ssm "$CMD_MIRROR" "$SensorEc2Id"

echo ""
echo "================================================================="
echo "  PART 3: INCIDENT RESPONSE CONTAINMENT & EBS FORENSIC SNAPSHOT"
echo "================================================================="
echo "[3.1] Isolating compromised host AppEc2A ($AppEc2AId) -> Swapping SG to $SgIrQuarantine (0 In / 0 Out)..."
aws ec2 modify-instance-attribute --region "$REGION" \
  --instance-id "$AppEc2AId" \
  --groups "$SgIrQuarantine"

echo "Verified Active Security Groups on AppEc2A:"
aws ec2 describe-instances --region "$REGION" --instance-ids "$AppEc2AId" \
  --query 'Reservations[0].Instances[0].SecurityGroups[*].[GroupId,GroupName]' --output table

echo ""
echo "[3.2] Preserving volatile state & taking Encrypted EBS Forensic Snapshot while running..."
ROOT_VOL=$(aws ec2 describe-instances --region "$REGION" --instance-ids "$AppEc2AId" \
  --query 'Reservations[0].Instances[0].BlockDeviceMappings[0].Ebs.VolumeId' --output text)
SNAP_ID=$(aws ec2 create-snapshot --region "$REGION" \
  --volume-id "$ROOT_VOL" \
  --description "FORENSIC EVIDENCE - INC-2026-001 - Quarantined AppEc2A ($AppEc2AId)" \
  --tag-specifications "ResourceType=snapshot,Tags=[{Key=Name,Value=depi-forensic-snap-app-az-a},{Key=IncidentID,Value=INC-2026-001},{Key=Classification,Value=Forensic-Evidence},{Key=SourceInstance,Value=$AppEc2AId}]" \
  --query 'SnapshotId' --output text)

echo "Root Volume ID:       $ROOT_VOL"
echo "Forensic Snapshot ID: $SNAP_ID"
echo "ForensicVolumeId=$ROOT_VOL" >> ~/depi_state.env
echo "ForensicSnapshotId=$SNAP_ID" >> ~/depi_state.env

echo ""
echo "[3.3] Waiting 45s for ALB health checks to fail on quarantined AppEc2A..."
sleep 45

TG_ARN=$(aws elbv2 describe-target-groups --region "$REGION" --names depi-tg-app-private --query 'TargetGroups[0].TargetGroupArn' --output text)
echo "--- ALB Target Group Health Post-Containment ---"
aws elbv2 describe-target-health --region "$REGION" --target-group-arn "$TG_ARN" \
  --query 'TargetHealthDescriptions[*].[Target.Id,TargetHealth.State,TargetHealth.Reason]' --output table

echo "--- Zero-Downtime Multi-AZ Failover Check (4 requests, Secret Redacted) ---"
for i in 1 2 3 4; do
  curl -s "https://$CloudFrontDomain/api/status" | sed -E 's/"origin_verify": "[^"]+"/"origin_verify": "[REDACTED]"/g'
  echo ""
done

echo ""
echo "[3.4] Checking CloudWatch Alarm State (waiting 45s for Flow Log flush)..."
sleep 45

aws cloudwatch describe-alarms --region "$REGION" --alarm-names "$CwAlarmName" \
  --query 'MetricAlarms[0].[AlarmName,StateValue,StateReason]' --output table

echo "=== STAGE 3 PART B (STEP 1: SOC & IR DRILL) COMPLETE ==="