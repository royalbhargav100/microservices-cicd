#!/bin/bash
# scripts/smoke-test.sh
# Basic health validation for all services after deployment

set -e

ENV=${1:-dev}
NAMESPACE=${ENV}

echo "============================================"
echo "  Running Smoke Tests on: ${ENV}"
echo "============================================"

SERVICES=("user-service" "order-service" "product-service")
FAILED=0

for SERVICE in "${SERVICES[@]}"; do
  echo ""
  echo "🔍 Checking ${SERVICE}..."

  # Wait for pod to be ready
  kubectl rollout status deployment/${SERVICE} -n ${NAMESPACE} --timeout=120s
  if [ $? -ne 0 ]; then
    echo "❌ ${SERVICE} rollout failed"
    FAILED=1
    continue
  fi

  # Port-forward and health check
  kubectl port-forward svc/${SERVICE} 8080:80 -n ${NAMESPACE} &
  PF_PID=$!
  sleep 3

  HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8080/health || echo "000")
  kill ${PF_PID} 2>/dev/null || true

  if [ "${HTTP_STATUS}" = "200" ]; then
    echo "✅ ${SERVICE} health check passed (HTTP ${HTTP_STATUS})"
  else
    echo "❌ ${SERVICE} health check FAILED (HTTP ${HTTP_STATUS})"
    FAILED=1
  fi
done

echo ""
if [ ${FAILED} -eq 0 ]; then
  echo "✅ All smoke tests passed on ${ENV}"
  exit 0
else
  echo "❌ Some smoke tests FAILED on ${ENV}"
  exit 1
fi
