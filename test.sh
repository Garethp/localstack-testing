#!/bin/bash

echo "## Check Health Status Before Pods"
curl https://test.localhost.localstack.cloud/health
echo ""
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
