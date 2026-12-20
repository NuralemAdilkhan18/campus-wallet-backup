# Helpers for the final-project runs (B1-B9). Load them in every new terminal:
#   source scripts/final_helpers.sh
# They only shorten long commands; every call still goes through docker compose,
# the API or yb-admin exactly as in the lab tutorial.

set -a; source .env; set +a                 # RUN_ID, ADMIN_TOKEN, S3_BUCKET, MinIO keys ...
EV=evidence/raw/final; mkdir -p "$EV"       # where every raw output is saved

# Run one SQL statement through yb1 (YSQL, port 5433).
ysql() { docker compose exec -T yb1 bin/ysqlsh -h yb1 -U yugabyte -d yugabyte -c "$1"; }

# Run yb-admin against the masters. While a node is down, set MASTERS to the live
# ones only, for example:  MASTERS=yb1:7100,yb3:7100 ybadmin list_all_masters
ybadmin() {
  docker compose exec -T yb1 bin/yb-admin \
    --master_addresses "${MASTERS:-yb1:7100,yb2:7100,yb3:7100}" "$@"
}

# Create an account and print only its account_id. A time suffix keeps names unique.
new_account() {
  curl -s -X POST http://localhost:8000/accounts \
    -H "X-Admin-Token: $ADMIN_TOKEN" -H 'Content-Type: application/json' \
    -d '{"owner_name":"'"$1-$RUN_ID-$(date +%H%M%S)"'","initial_balance":"'"$2"'"}' \
  | sed -E 's/.*"account_id":"([^"]+)".*/\1/'
}

# Print "time  HTTP-code  seconds" for GET /health with a 10 s limit.
health() {
  printf '%s ' "$(date +%T)"
  curl -s -o /dev/null -m 10 -w '%{http_code} %{time_total}s\n' http://localhost:8000/health
}

echo "Loaded: RUN_ID=$RUN_ID  evidence folder=$EV"
