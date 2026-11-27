#!/bin/bash
# DEPI Enterprise AWS Security Architecture — Stage 3B Athena SQL Hunting & Telemetry Export (M6)
# Queries VPC Flow Logs in Amazon Athena, audits CloudTrail IR actions, verifies Encrypted EBS
# Snapshot completion, and exports sanitized telemetry JSON.
set -e
REGION="us-east-1"
source ~/depi_state.env
ATHENA_OUT="s3://$SocLogsBucketName/athena-results/"
START_MS=$(( ($(date +%s) - 3600) * 1000 ))

run_athena() {
  local TITLE="$1"
  local SQL="$2"
  echo ""
  echo "--- $TITLE ---"
  QID=$(aws athena start-query-execution --region "$REGION" \
    --query-string "$SQL" \
    --query-execution-context Database=depi_soc_db \
    --result-configuration OutputLocation="$ATHENA_OUT" \
    --query 'QueryExecutionId' --output text)

  for _ in $(seq 1 20); do
    STATE=$(aws athena get-query-execution --region "$REGION" --query-execution-id "$QID" --query 'QueryExecution.Status.State' --output text)
    if [[ "$STATE" == "SUCCEEDED" ]]; then
      echo "Query ID: $QID | Status: SUCCEEDED"
      aws athena get-query-results --region "$REGION" --query-execution-id "$QID" \
        --query 'ResultSet.Rows[*].Data[*].VarCharValue' --output table
      return 0
    elif [[ "$STATE" == "FAILED" || "$STATE" == "CANCELLED" ]]; then
      echo "Query ID: $QID | Status: $STATE"
      aws athena get-query-execution --region "$REGION" --query-execution-id "$QID" --query 'QueryExecution.Status.StateChangeReason' --output text
      return 1
    fi
    sleep 2
  done
}

echo "================================================================="
echo "  PART 4: LIVE CLOUDWATCH REJECT FLOW LOGS & S3 LOG FILES"
echo "================================================================="
aws logs filter-log-events --region "$REGION" \
  --log-group-name "$FlowLogGroupName" \
  --start-time "$START_MS" \
  --filter-pattern "REJECT" \
  --limit 15 \
  --query 'events[*].message' --output text | tr '\t' '\n' | head -n 15

aws s3 ls "s3://$SocLogsBucketName/flow-logs/" --recursive | tail -n 10

echo ""
echo "================================================================="
echo "  PART 5: AMAZON ATHENA SQL THREAT HUNTING (depi_soc_db)"
echo "================================================================="
run_athena "Query 1: VPC Flow Logs Action Summary (ACCEPT vs REJECT)" \
  "SELECT action, COUNT(*) AS flow_records, SUM(packets) AS total_packets, SUM(bytes) AS total_bytes FROM vpc_flow_logs WHERE log_status = 'OK' GROUP BY action ORDER BY flow_records DESC;"

run_athena "Query 2: Top REJECTED Connections & Targeted Ports" \
  "SELECT interface_id, srcaddr, dstaddr, dstport, protocol, COUNT(*) AS reject_count FROM vpc_flow_logs WHERE action = 'REJECT' GROUP BY interface_id, srcaddr, dstaddr, dstport, protocol ORDER BY reject_count DESC LIMIT 15;"

run_athena "Query 3: Forensic Timeline on Quarantined Host AppEc2A ($AppEniId)" \
  "SELECT interface_id, action, dstport, COUNT(*) AS flows, SUM(packets) AS packets FROM vpc_flow_logs WHERE interface_id = '$AppEniId' GROUP BY interface_id, action, dstport ORDER BY action DESC, flows DESC LIMIT 15;"

echo ""
echo "================================================================="
echo "  PART 6: CLOUDTRAIL IR AUDIT TRAIL & FORENSIC SNAPSHOT VERIFY"
echo "================================================================="
aws ec2 describe-snapshots --region "$REGION" --snapshot-ids "$ForensicSnapshotId" \
  --query 'Snapshots[0].[SnapshotId,VolumeId,State,Progress,Encrypted,Description]' --output table

aws cloudtrail lookup-events --region "$REGION" --lookup-attributes AttributeKey=EventName,AttributeValue=ModifyInstanceAttribute --max-results 3 \
  --query 'Events[*].[EventTime,EventName,Username,Resources[0].ResourceName]' --output table 2>/dev/null || true

aws cloudtrail lookup-events --region "$REGION" --lookup-attributes AttributeKey=EventName,AttributeValue=CreateSnapshot --max-results 3 \
  --query 'Events[*].[EventTime,EventName,Username,Resources[0].ResourceName]' --output table 2>/dev/null || true

echo ""
echo "================================================================="
echo "  PART 7: EXPORTING SANITIZED TELEMETRY JSON"
echo "================================================================="
python3 - << 'PYEOF'
import os, json, datetime

env = {}
with open(os.path.expanduser("~/depi_state.env")) as f:
    for line in f:
        line = line.strip()
        if "=" in line and not line.startswith("#"):
            k, v = line.split("=", 1)
            env[k] = v

telemetry = {
    "project": "DEPI Enterprise AWS Security Architecture",
    "region": "us-east-1",
    "captured_utc": datetime.datetime.now(datetime.UTC).isoformat().replace("+00:00", "Z"),
    "core_network": {
        "vpc_id": env.get("VpcId"),
        "cidr": "10.0.0.0/16",
        "public_subnets": [env.get("PublicSubnetA"), env.get("PublicSubnetB")],
        "private_app_subnets": [env.get("PrivateAppSubnetA"), env.get("PrivateAppSubnetB")],
        "private_app_rtb": env.get("PrivateAppRTB")
    },
    "security_groups": {
        "sg_alb_public": env.get("SgAlbPublic"),
        "sg_app_private": env.get("SgAppPrivate"),
        "sg_db_rds": env.get("SgDbRds"),
        "sg_vpce_interface": env.get("SgVpceInterface"),
        "sg_client_vpn": env.get("SgClientVpn"),
        "sg_mirror_appliance": env.get("SgMirrorAppliance"),
        "sg_ir_quarantine": env.get("SgIrQuarantine")
    },
    "soc_and_ir": {
        "soc_logs_bucket": env.get("SocLogsBucketName"),
        "flow_log_group": env.get("FlowLogGroupName"),
        "cw_alarm_name": env.get("CwAlarmName"),
        "mirror_session_id": env.get("MirrorSessionId"),
        "quarantined_instance": env.get("AppEc2AId"),
        "forensic_volume_id": env.get("ForensicVolumeId"),
        "forensic_snapshot_id": env.get("ForensicSnapshotId")
    }
}

out_path = os.path.expanduser("~/evidence_logs/depi_real_telemetry.json")
with open(out_path, "w") as f:
    json.dump(telemetry, f, indent=2)
print("Saved sanitized telemetry JSON to:", out_path)
PYEOF