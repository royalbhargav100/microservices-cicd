#!/bin/bash
# scripts/api-test.sh
# API contract and endpoint validation

set -e

ENV=${1:-staging}
NAMESPACE=${ENV}
FAILED=0

echo "============================================"
echo "  Running API Tests on: ${ENV}"
echo "============================================"

check_response_field() {
  local NAME=$1
  local SERVICE=$2
  local PATH=$3
  local FIELD=$4

  kubectl port-forward svc/${SERVICE} 8082:80 -n ${NAMESPACE} &
  PF_PID=$!
  sleep 2

  RESPONSE=$(curl -s http://localhost:8082${PATH} || echo "{}")
  kill ${PF_PID} 2>/dev/null || true

  if echo "${RESPONSE}" | grep -q "\"${FIELD}\""; then
    echo "  ✅ ${NAME} — field '${FIELD}' present"
  else
    echo "  ❌ ${NAME} — field '${FIELD}' MISSING in response: ${RESPONSE}"
    FAILED=1
  fi
}

echo ""
echo "🔎 API Contract Checks:"
check_response_field "User health response" "user-service" "/health" "status"
check_response_field "User health version"  "user-service" "/health" "version"
check_response_field "Order health service" "order-service" "/health" "service"
check_response_field "Product health ts"    "product-service" "/health" "timestamp"

echo ""
if [ ${FAILED} -eq 0 ]; then
  echo "✅ All API tests passed on ${ENV}"
  exit 0
else
  echo "❌ Some API tests FAILED on ${ENV}"
  exit 1
fi
