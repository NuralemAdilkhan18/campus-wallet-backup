#!/usr/bin/env bash
# Failure-experiment probe (B6). Sends one 1.00 transfer about every 0.5 s for
# DURATION seconds and prints one line per request:
#   time  request-number  HTTP-code  seconds
# HTTP 000 means the request got no answer within PROBE_TIMEOUT seconds.
#
# Usage (after: source scripts/final_helpers.sh):
#   SENDER_ID=... RECEIVER_ID=... bash scripts/probe_transfers.sh <label> <duration-seconds>
# Every request has its own Idempotency-Key "<label>-<RUN_ID>-<n>-<nanoseconds>", so the
# transfers of one experiment can be counted in SQL afterwards with LIKE '<label>-%'.

LABEL="${1:-probe}"
DURATION="${2:-60}"
TIMEOUT="${PROBE_TIMEOUT:-10}"
: "${SENDER_ID:?set SENDER_ID}" "${RECEIVER_ID:?set RECEIVER_ID}" "${ADMIN_TOKEN:?load .env}"

echo "# probe label=$LABEL run=$RUN_ID duration=${DURATION}s timeout=${TIMEOUT}s start=$(date '+%F %T %z')"
i=0
SECONDS=0
while [ "$SECONDS" -lt "$DURATION" ]; do
  i=$((i + 1))
  now=$(date +%T.%3N)
  result=$(curl -s -o /dev/null -m "$TIMEOUT" -w '%{http_code} %{time_total}' \
    -X POST http://localhost:8000/transfers \
    -H "X-Admin-Token: $ADMIN_TOKEN" \
    -H "Idempotency-Key: $LABEL-$RUN_ID-$i-$(date +%s%N)" \
    -H 'Content-Type: application/json' \
    -d '{"from_account":"'"$SENDER_ID"'","to_account":"'"$RECEIVER_ID"'","amount":"1.00"}')
  echo "$now $i $result"
  sleep 0.5
done
echo "# probe end=$(date '+%F %T %z') requests=$i"
