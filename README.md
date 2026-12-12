# Orca IDE on a VPS: test scripts and data

Scripts and raw data from ServaRica's hands-on test of [Orca](https://github.com/stablyai/orca), an open-source IDE for running AI coding agents in parallel, on a ServaRica VPS in Montreal (11–12 December 2026).

## Test setup

| | |
|---|---|
| Server | ServaRica V2 KVM Slim Slice 2: 2 dedicated cores (AMD EPYC 7532, KVM), 8 GB RAM, 250 GB NVMe, no swap, $15.00/mo |
| OS | Ubuntu 24.04.5 LTS |
| Orca | Windows desktop app in SSH mode; Orca server `orcad` 0.1.0 on the VPS |
| Agent | Claude Code 2.1.341 (Claude Haiku 5.5; Claude Opus 5.5 for the 3-agent run) |
| Test project | [Fastify](https://github.com/fastify/fastify) v5.12.9 (commit `8c17506`, 2,498 tests) |

## Main results

| Test | Result |
|---|---|
| Orca server + 1 idle agent | ~860 MB RAM |
| 5 agents working at once | 1.55 GB RAM peak (whole server), 47% CPU peak |
| Agent runs (1, 3 and 5 agents) | 9 of 9 passed the tests |
| Fastify test suite, 1 copy | 93.2–93.9 s, ~42% CPU (the test runner uses one core of two) |
| 3 copies at once | 132–135 s each, CPU 100%, 2.65 GB RAM peak |
| 5 copies at once | 188–206 s each, CPU 100%, 3.69 GB RAM peak; 2 copies had 1 failing test each (`EADDRINUSE`: fixed test ports) |
| Long agent task while the laptop was offline | finished on the server (install + full test run, ~2.5 min) |
| API cost for all agent runs | $0.30 |

## Files

| File | What it is |
|---|---|
| `collect.sh` | Writes one row of server metrics to a CSV. Run it every 2–15 s during a test |
| `btest.sh` | Build-speed test: clones Fastify N times, runs `npm install`, then `npm run unit` in all copies at once, and logs metrics |
| `task-prompt.md` | The exact prompt every agent got |
| `data/metrics.csv` | All server readings (see the run labels below) |
| `data/build-tests.csv` | Per-copy results of the build-speed tests: wall time, exit code, peak memory of the npm process, test counts |
| `data/setup-log.txt` | Timestamps (UTC) of the server setup steps and build-test phases |
| `agent-diffs/` | The change each agent made, as a git diff against Fastify v5.12.9 |

### `data/metrics.csv` columns

`timestamp` (UTC) · `run` (label below) · `cpu_pct` (whole server, sampled over 1 s) · `iowait_pct` · `load1` · `vcpus` · `mem_total_mb` / `mem_used_mb` / `mem_avail_mb` · `swap_total_mb` / `swap_used_mb` · `disk_used_gb` (root filesystem) · `worktrees_mb` (0 when not measured) · `agent_procs` (running `claude` processes)

### Run labels

| Label | What was running | Interval |
|---|---|---|
| `R0-idle-noorca` | Fresh server, nothing installed by Orca yet | 15 s |
| `B1-1` | 1 copy: install + unit tests (cold npm cache) | 15 s |
| `P1-after-first-reply` | Orca server + 1 idle agent | 15 s |
| `P1-1` | 1 agent doing the standard task | 15 s |
| `P3-setup-idle` | Logger running while worktrees were set up; no agent work | ~2 s |
| `P3-2` | 3 agents doing the standard task (Opus 5.5) | ~2 s |
| `B1-2-aborted` | First attempt at B1-2; the script hung (bug), no build ran. Ignore | ~2 s |
| `B1-2`, `B1-3` | 1 copy: install + unit tests | ~2 s |
| `B3-1` | 3 copies at once | ~2 s |
| `B5-1` | 5 copies at once | ~2 s |
| `P5-1` | Worktree setup, then 5 agents doing the standard task (Haiku 5.5) at 19:14 | ~2 s |
| `U5-2` | 1 agent running `npm install` + `npm run unit` while the laptop was offline | ~2 s |

During B1-2 to B5-1, Orca's server and 3 idle agents were running in the background (~1.37 GB RAM).

## Run the metrics script yourself

```bash
chmod +x collect.sh
while true; do RUN=my-test ./collect.sh; sleep 1; done
```

Set `WT_DIR` to the folder that holds your worktrees (or `/nonexistent` to skip that column), and `AGENT` to your agent's process name (default `claude`). Output goes to `~/orca-test/metrics.csv`.

## Notes

- All numbers come from our own test, unless marked "official". One server, one test day: treat them as a data point, not a benchmark suite.
- Hostnames, IP addresses and credentials are not included.
- The agent diffs are test code written by AI agents for Fastify (MIT licence).

---

*ServaRica is a Montreal-based hosting provider, running its own hardware and network since 2010, powered by Hydro-Québec.*
