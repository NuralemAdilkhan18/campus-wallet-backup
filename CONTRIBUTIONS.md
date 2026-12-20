# Contribution record

Individual project, CSS4004 Distributed and Cloud Computing.

STUDENT:
RUN_ID: CWFB-s23069778-RUN01
Repository: https://github.com/NuralemAdilkhan18/campus-wallet-backup

## What comes from the lab and what is mine

| Part | Origin |
| --- | --- |
| `app/`, `scripts/simulate_loss.py`, `scripts/load_transfers.py`, `tests/`, `Dockerfile`, `docker-compose.yml`, `requirements.txt` | Reference implementation, Part C of the lab tutorial |
| Idempotent replay returns `200 OK` instead of `201 Created` (`app/main.py`, transfer route) | My change. The integration suite failed 1 of 6 tests with the reference code; the fix makes all 6 pass. |
| `scripts/final_helpers.sh`, `scripts/probe_transfers.sh`, `scripts/lease_experiment.sh` | My experiment and evidence scripts |
| `.env.example`: multi-host `DATABASE_URL`, `COMPOSE_PROFILES=cluster` | My configuration for the final topology |
| `.gitattributes` (LF line endings on Windows) | My change (endterm) |
| README sections "Final project: changes, experiments and deployment guide" | Mine |
| Windows 10 setup, every run, all evidence, report and slides | Mine |

## AI assistance

Claude (Anthropic) was used to prepare Windows setup and run guides, to find the idempotent-replay status bug and the `docker compose stop` timing problem by testing the reference code, to draft the experiment scripts, and to draft the report and slides from my own results. I reviewed, ran and can explain every line I submit. Every number in the report comes from my own runs.

## Work log

Fill in the commit hashes and times from `git log --date=iso --format="%h %ad %s"`.

| Date | Work | Commits |
| --- | --- | --- |
| 2026-12-07 | Endterm: Windows 10 setup, MinIO + single-node YugabyteDB, upload/backup/loss/restore runs, evidence, tag `endterm-pre-defense` | 92fd8a7, 7649a1a, 1ebe9f7, d9c3fca |
| 2026-12-20 | Final: replay-status fix, experiment scripts, three-node cluster (B1), wallet, idempotency and race tests (B2-B3), receipts (B4), lease recovery (B5), Raft failure experiments (B6), reconciliation and test suite (B7), deployment from `final-release` (B8), load tests (B9) | |
