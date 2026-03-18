#!/bin/bash
# scripts/integration-test.sh
# Integration tests run on staging environment

set -e

ENV=${1:-staging}
NAMESPACE=${ENV}
FAILED=0

echo "============================================"
echo "  Running Integration Tests on: ${ENV}"
echo "============================================"

run_test() {
  local NAME=$1
  local SERVICE=$2
  local PATH=$3
  local METHOD=${4:-GET}
  local DATA=$5
  local EXPECTED=${6:-200}

  kubectl port-forward svc/${SERVICE} 8081:80 -n ${NAMESPACE} &
  PF_PID=$!
  sleep 2

  if [ "${METHOD}" = "POST" ]; then
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" \
      -X POST -H "Content-Type: application/json" \
      -d "${DATA}" http://localhost:8081${PATH} || echo "000")
  else
    STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8081${PATH} || echo "000")
  fi

  kill ${PF_PID} 2>/dev/null || true

  if [ "${STATUS}" = "${EXPECTED}" ]; then
    echo "  ✅ ${NAME} — HTTP ${STATUS}"
  else
    echo "  ❌ ${NAME} — Expected ${EXPECTED}, got ${STATUS}"
    FAILED=1
  fi
}

echo ""
echo "📦 User Service Tests:"
run_test "List users"       "user-service"    "/api/users"     "GET"  "" "200"
run_test "Get user by ID"   "user-service"    "/api/users/1"   "GET"  "" "200"
run_test "Create user"      "user-service"    "/api/users"     "POST" '{"name":"Test","email":"test@test.com"}' "201"
run_test "Missing fields"   "user-service"    "/api/users"     "POST" '{}' "400"

echo ""
echo "📦 Order Service Tests:"
run_test "List orders"      "order-service"   "/api/orders"    "GET"  "" "200"
run_test "Create order"     "order-service"   "/api/orders"    "POST" '{"userId":"u1","items":[{"id":"p1","qty":1}]}' "201"
run_test "Missing fields"   "order-service"   "/api/orders"    "POST" '{}' "400"

echo ""
echo "📦 Product Service Tests:"
run_test "List products"    "product-service" "/api/products"  "GET"  "" "200"
run_test "Create product"   "product-service" "/api/products"  "POST" '{"name":"Widget","price":9.99}' "201"
run_test "Delete product"   "product-service" "/api/products/1" "DELETE" "" "204"

echo ""
if [ ${FAILED} -eq 0 ]; then
  echo "✅ All integration tests passed on ${ENV}"
  exit 0
else
  echo "❌ Some integration tests FAILED on ${ENV}"
  exit 1
fi
