#!/bin/bash
# scripts/check-metrics.sh
# Validate canary deployment metrics before full rollout

set -e

ENV=${1:-prod}
NAMESPACE=${ENV}
FAILED=0

echo "============================================"
echo "  Checking Canary Metrics on: ${ENV}"
echo "============================================"

SERVICES=("user-service" "order-service" "product-service")

for SERVICE in "${SERVICES[@]}"; do
  echo ""
  echo "📊 Metrics for ${SERVICE}-canary..."

  # Check pod is Running
  POD_STATUS=$(kubectl get pods -n ${NAMESPACE} -l app.kubernetes.io/instance=${SERVICE}-canary \
    -o jsonpath='{.items[0].status.phase}' 2>/dev/null || echo "NotFound")

  if [ "${POD_STATUS}" = "Running" ]; then
    echo "  ✅ Pod status: Running"
  else
    echo "  ❌ Pod status: ${POD_STATUS}"
    FAILED=1
  fi

  # Check restart count (fail if > 2 restarts)
  RESTARTS=$(kubectl get pods -n ${NAMESPACE} -l app.kubernetes.io/instance=${SERVICE}-canary \
    -o jsonpath='{.items[0].status.containerStatuses[0].restartCount}' 2>/dev/null || echo "99")

  if [ "${RESTARTS}" -le 2 ]; then
    echo "  ✅ Restart count: ${RESTARTS}"
  else
    echo "  ❌ Too many restarts: ${RESTARTS}"
    FAILED=1
  fi

  # Health check
  kubectl port-forward svc/${SERVICE}-canary 8083:80 -n ${NAMESPACE} &
  PF_PID=$!
  sleep 2
  HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8083/health || echo "000")
  kill ${PF_PID} 2>/dev/null || true

  if [ "${HTTP_STATUS}" = "200" ]; then
    echo "  ✅ Health check: HTTP ${HTTP_STATUS}"
  else
    echo "  ❌ Health check: HTTP ${HTTP_STATUS}"
    FAILED=1
  fi
done

echo ""
if [ ${FAILED} -eq 0 ]; then
  echo "✅ Canary metrics OK — proceeding to full rollout"
  exit 0
else
  echo "❌ Canary metrics FAILED — aborting rollout"
  exit 1
fi
