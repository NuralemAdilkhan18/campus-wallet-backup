# Contribution record

Individual project, CSS4004 Distributed and Cloud Computing.

STUDENT:
RUN_ID: CWFB-s23069778-RUN01
Repository: https://github.com/NuralemAdilkhan18/campus-wallet-backup

## What comes from the lab and what is mine

| Part | Origin |
| --- | --- |
| `app/`, `scripts/simulate_loss.py`, `scripts/load_transfers.py`, `tests/`, `Dockerfile`, `docker-compose.yml`, `requirements.txt` | Reference implementation, Part C of the lab tutorial. For the endterm I ran it from the lab folder and committed only evidence; it entered Git on 2026-12-20 (`app/main.py` in 106ccbd, the rest in 47a6d96). |
| Idempotent replay returns `200 OK` instead of `201 Created` (`app/main.py`, transfer route) | My change (106ccbd; the commit adds the whole file, the change itself is 4 lines, shown in Appendix C of the report). The integration suite failed 1 of 6 tests with the reference code; the fix makes all 6 pass. |
| `scripts/final_helpers.sh`, `scripts/probe_transfers.sh`, `scripts/lease_experiment.sh` | My experiment and evidence scripts |
| `.env.example`: multi-host `DATABASE_URL`, `COMPOSE_PROFILES=cluster` | My configuration for the final topology |
| `.gitattributes` (LF line endings on Windows) | My change (endterm) |
| README sections "Final project: changes, experiments and deployment guide" | Mine |
| Windows 10 setup, every run, all evidence, report and slides | Mine |
| Report (`report/`) and slides (`slides/`) | Mine, drafted with AI assistance from my own results |

## AI assistance

Claude (Anthropic) was used to prepare Windows setup and run guides, to find the idempotent-replay status bug and the `docker compose stop` timing problem by testing the reference code, to draft the experiment scripts, and to draft the report and slides from my own results. I reviewed, ran and can explain every line I submit. Every number in the report comes from my own runs.

## Work log

| Date | Work | Commits |
| --- | --- | --- |
| 2026-12-07 | Endterm: Windows 10 setup, MinIO + single-node YugabyteDB, upload/backup/loss/restore runs, evidence, tag `endterm-pre-defense` | 92fd8a7, 7649a1a, 1ebe9f7, d9c3fca |
| 2026-12-20 19:24 | Replay-status fix (adds `app/main.py`); multi-host `DATABASE_URL` and cluster profile; experiment scripts | 106ccbd, 71b3f57, a0cf8bd |
| 2026-12-20 19:30 | README deployment guide and this contribution record | ad3f9d8 |
| 2026-12-20 19:51–20:26 | Evidence: three-node cluster (B1); wallet, idempotency, race, receipts (B2–B4); lease recovery (B5); Raft failures (B6); reconciliation and 6/6 tests (B7) | db9047d, 0486661, ee648ca, f65035c, 2cb2355 |
| 2026-12-20 20:31 | Remaining application, Docker and test files; tag `final-release` | 47a6d96 |
| 2026-12-20 20:36–20:42 | Evidence: deployment from `final-release` and redeploy (B8); load tests, environment, manifest (B9) | 2bf484a, 4089dea |
| 2026-12-20 / 21 | Final report, slides, corrected manifest commit hash, this record | (this commit) |

The final commit of the graded code is `47a6d9608a5b4fe0d2dc042645623571a3b0db4b` (`git rev-parse "final-release^{commit}"`). Every commit after it changes only `evidence/`, `report/`, `slides/` and this file.
