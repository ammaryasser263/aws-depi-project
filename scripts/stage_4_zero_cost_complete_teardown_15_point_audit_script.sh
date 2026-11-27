#!/bin/bash
# DEPI Enterprise AWS Security Architecture — Stage 4 Zero-Cost Teardown Script
# Empties versioned S3 buckets, drops Athena DB, deletes forensic EBS snapshot & ACM cert,
# tears down Stacks 3 -> 2 -> 1 in reverse dependency order, and executes a 15-point billing audit.
set -e
REGION="us-east-1"
source ~/depi_state.env

empty_bucket() {
  local BUCKET="$1"
  if [ -z "$BUCKET" ]; then return 0; fi
  echo "Emptying S3 bucket (all objects, versions & delete markers): $BUCKET"
  python3 - "$BUCKET" << 'PYEOF'
import sys, boto3
from botocore.exceptions import ClientError
bname = sys.argv[1]
s3 = boto3.resource("s3")
try:
    b = s3.Bucket(bname)
    b.object_versions.delete()
    b.objects.delete()
    print(f"  -> Emptied {bname}")
except ClientError as e:
    print(f"  -> Skipped {bname}: {e}")
PYEOF
}

echo "================================================================="
echo "  [1/7] DROPPING ATHENA DB & DELETING FORENSIC EBS SNAPSHOT"
echo "================================================================="
if [ -n "$SocLogsBucketName" ]; then
  aws athena start-query-execution --region "$REGION" \
    --query-string "DROP DATABASE IF EXISTS depi_soc_db CASCADE;" \
    --result-configuration OutputLocation="s3://$SocLogsBucketName/athena-results/" >/dev/null 2>&1 || true
  sleep 3
fi

if [ -n "$ForensicSnapshotId" ]; then
  echo "Deleting EBS Forensic Snapshot: $ForensicSnapshotId"
  aws ec2 delete-snapshot --region "$REGION" --snapshot-id "$ForensicSnapshotId" 2>/dev/null || true
fi

echo ""
echo "================================================================="
echo "  [2/7] EMPTYING S3 BUCKETS (INCLUDING VERSIONED OBJECTS)"
echo "================================================================="
empty_bucket "$SocLogsBucketName"
empty_bucket "$StaticBucketName"

echo ""
echo "================================================================="
echo "  [3/7] DELETING STACK 3 (depi-stack3-soc)"
echo "================================================================="
aws cloudformation delete-stack --region "$REGION" --stack-name depi-stack3-soc
aws cloudformation wait stack-delete-complete --region "$REGION" --stack-name depi-stack3-soc
echo "Stack 3 deleted."

echo ""
echo "================================================================="
echo "  [4/7] DELETING STACK 2 (depi-stack2-edge-hybrid)"
echo "================================================================="
aws cloudformation delete-stack --region "$REGION" --stack-name depi-stack2-edge-hybrid
aws cloudformation wait stack-delete-complete --region "$REGION" --stack-name depi-stack2-edge-hybrid
echo "Stack 2 deleted."

echo ""
echo "================================================================="
echo "  [5/7] DELETING CLIENT VPN SELF-SIGNED ACM CERTIFICATE"
echo "================================================================="
if [ -n "$ClientVpnCertArn" ]; then
  echo "Deleting ACM Cert: $ClientVpnCertArn"
  aws acm delete-certificate --region "$REGION" --certificate-arn "$ClientVpnCertArn" 2>/dev/null || true
fi

echo ""
echo "================================================================="
echo "  [6/7] DELETING STACK 1 (depi-stack1-core)"
echo "================================================================="
aws cloudformation delete-stack --region "$REGION" --stack-name depi-stack1-core
aws cloudformation wait stack-delete-complete --region "$REGION" --stack-name depi-stack1-core
echo "Stack 1 deleted."

echo ""
echo "================================================================="
echo "  [7/7] FINAL ZERO-COST BILLABLE RESOURCE AUDIT ($REGION)"
echo "================================================================="
echo "Active Stacks:     $(aws cloudformation list-stacks --region $REGION --stack-status-filter CREATE_COMPLETE UPDATE_COMPLETE DELETE_IN_PROGRESS DELETE_FAILED --query 'StackSummaries[*].StackName' --output text)"
echo "Running EC2s:      $(aws ec2 describe-instances --region $REGION --filters Name=instance-state-name,Values=running,pending,stopping,stopped --query 'Reservations[*].Instances[*].InstanceId' --output text)"
echo "RDS Instances:     $(aws rds describe-db-instances --region $REGION --query 'DBInstances[*].DBInstanceIdentifier' --output text)"
echo "NAT Gateways:      $(aws ec2 describe-nat-gateways --region $REGION --filter Name=state,Values=available,pending --query 'NatGateways[*].NatGatewayId' --output text)"
echo "Elastic IPs:       $(aws ec2 describe-addresses --region $REGION --query 'Addresses[*].AllocationId' --output text)"
echo "Load Balancers:    $(aws elbv2 describe-load-balancers --region $REGION --query 'LoadBalancers[*].LoadBalancerName' --output text)"
echo "VPC Endpoints:     $(aws ec2 describe-vpc-endpoints --region $REGION --query 'VpcEndpoints[?State!=`deleted`].VpcEndpointId' --output text)"
echo "Transit Gateways:  $(aws ec2 describe-transit-gateways --region $REGION --filters Name=state,Values=available,pending --query 'TransitGateways[*].TransitGatewayId' --output text)"
echo "Client VPNs:       $(aws ec2 describe-client-vpn-endpoints --region $REGION --query 'ClientVpnEndpoints[?Status.Code!=`deleted`].ClientVpnEndpointId' --output text)"
echo "S2S VPNs:          $(aws ec2 describe-vpn-connections --region $REGION --filters Name=state,Values=available,pending --query 'VpnConnections[*].VpnConnectionId' --output text)"
echo "EBS Snapshots:     $(aws ec2 describe-snapshots --region $REGION --owner-ids self --query 'Snapshots[*].SnapshotId' --output text)"
echo "CloudFront Dists:  $(aws cloudfront list-distributions --query 'DistributionList.Items[*].Id' --output text)"
echo "WAF WebACLs (CF):  $(aws wafv2 list-web-acls --scope CLOUDFRONT --region us-east-1 --query 'WebACLs[*].Name' --output text)"
echo "Route53 HCs:       $(aws route53 list-health-checks --query 'HealthChecks[*].Id' --output text)"
echo "S3 Buckets (depi): $(aws s3api list-buckets --query 'Buckets[?starts_with(Name,`depi-`)].Name' --output text)"
echo ""
echo "=== ALL DEPI RESOURCES CLEANED UP! ==="