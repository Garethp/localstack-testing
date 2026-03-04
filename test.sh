#!/bin/bash

export AWS_REGION=eu-west-2

echo "## Check Health Status Before Pods"
curl https://test.localhost.localstack.cloud/health
echo ""
echo ""

localstack pod save test

docker compose exec localstack sh -c "/opt/code/localstack/.venv/bin/localstack pod save testing"

docker compose down
docker compose up -d

while [ ! "$(curl -s http://localhost:4566/_localstack/health | jq -c '.services | .[] | test("running|available") | not' | grep "false")" ]; do
  sleep 1
done

docker compose exec localstack sh -c "/opt/code/localstack/.venv/bin/localstack pod load testing"
sleep 2

echo "## Check Health Status After Pods"
curl https://test.localhost.localstack.cloud/health
echo ""
echo ""

HOSTED_ZONE_ID=$(awslocal route53 list-hosted-zones | jq -r .HostedZones[0].Id)
DIRECT_URL=$(awslocal route53 list-resource-record-sets --hosted-zone-id "${HOSTED_ZONE_ID}" | jq -r '.ResourceRecordSets[] | select(.Type == "A") | .AliasTarget.DNSName')

echo "## Check Health From CloudFront Directly"
curl "https://${DIRECT_URL}/health"
