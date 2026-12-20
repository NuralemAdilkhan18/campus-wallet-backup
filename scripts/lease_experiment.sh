#!/usr/bin/env bash
# Backup-worker lease-recovery experiment (B5).
#
#   bash scripts/lease_experiment.sh kill    # crash the worker that holds the job
#   bash scripts/lease_experiment.sh pause   # freeze it, then resume it after the takeover
#
# Before running: WORKER_DELAY_SECONDS=10 and LEASE_SECONDS=15 in .env, both workers
# recreated with those values, and `source scripts/final_helpers.sh` in this terminal.
#
# Why "kill" and not "stop": the worker runs as PID 1 in its container and ignores
# SIGTERM, so `docker compose stop` waits its 10 s grace period before killing it.
# With a 10 s worker delay the job would finish during that grace period and nothing
# would be recovered. `docker compose kill` sends SIGKILL at once, like a real crash.
#
# "pause" freezes the worker mid-job. After the lease expires and the other worker
# completes the job, the frozen worker is resumed: its own completion UPDATE must then
# match 0 rows and it logs "completion ignored because another worker owns job".

MODE="${1:-kill}"
EV=evidence/raw/final; mkdir -p "$EV"
OUT="$EV/B5-lease-$MODE.txt"

sql() { docker compose exec -T yb1 bin/ysqlsh -h yb1 -U yugabyte -d yugabyte -At -c "$1"; }

{
  echo "B5 lease experiment  mode=$MODE  RUN_ID=$RUN_ID  start=$(date '+%F %T %z')"
  echo "settings: WORKER_DELAY_SECONDS=$WORKER_DELAY_SECONDS LEASE_SECONDS=$LEASE_SECONDS"
  BACKLOG=$(sql "SELECT count(*) FROM backup_jobs WHERE status IN ('PENDING','RUNNING')")
  if [ "$BACKLOG" != "0" ]; then
    echo "$BACKLOG backup jobs are still unfinished. Wait until this prints 0, then run again:"
    echo "  ysql \"SELECT status, count(*) FROM backup_jobs GROUP BY status;\""
    exit 1
  fi
  printf 'Lease experiment (%s) for %s at %s\n' "$MODE" "$RUN_ID" "$(date +%T)" > "lease-$MODE.txt"
  RESP=$(curl -s -X POST "http://localhost:8000/files?owner_name=lease-$MODE" \
         -H "X-Admin-Token: $ADMIN_TOKEN" -F "file=@lease-$MODE.txt")
  echo "$(date +%T) upload: $RESP"
  FILE_ID=$(echo "$RESP" | sed -E 's/.*"file_id":"([^"]+)".*/\1/')
  JOB="SELECT status, worker_id, attempts, lease_until FROM backup_jobs WHERE file_id='$FILE_ID'"

  OWNER=""
  for i in $(seq 1 20); do
    ROW=$(sql "$JOB"); echo "$(date +%T) job: $ROW"
    case "$ROW" in RUNNING*) OWNER=$(echo "$ROW" | cut -d'|' -f2); break ;; esac
    sleep 0.5
  done
  if [ -z "$OWNER" ]; then
    echo "No worker claimed the job in time. Check that both workers run with WORKER_DELAY_SECONDS=10."
    exit 1
  fi

  SERVICE="backup-$OWNER"                      # worker-1 -> backup-worker-1
  if [ "$MODE" = pause ]; then docker compose pause "$SERVICE"; else docker compose kill "$SERVICE"; fi
  echo "$(date +%T) >>> $MODE $SERVICE (it held the lease)"

  for i in $(seq 1 45); do
    ROW=$(sql "$JOB"); echo "$(date +%T) job: $ROW"
    case "$ROW" in VERIFIED*|FAILED*) break ;; esac
    sleep 1
  done

  if [ "$MODE" = pause ]; then
    docker compose unpause "$SERVICE"; echo "$(date +%T) >>> unpause $SERVICE"; sleep 12
  else
    docker compose start "$SERVICE"; echo "$(date +%T) >>> start $SERVICE"; sleep 3
  fi

  echo "--- worker logs"
  docker compose logs --tail=8 backup-worker-1 backup-worker-2
  echo "--- final catalogue entry"
  curl -s "http://localhost:8000/files/$FILE_ID"; echo
  echo "end=$(date '+%F %T %z')"
} 2>&1 | tee "$OUT"
