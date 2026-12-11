# Orca IDE on a VPS: test scripts and data

This repo holds the scripts and data from ServaRica's hands-on test of [Orca](https://github.com/stablyai/orca), an open-source IDE for running AI coding agents in parallel, on a ServaRica VPS in Montreal.

**Status:** test not run yet. Results will be added here after the test.

## What we test

1. **Hardware performance:** setup time, RAM and CPU with 1, 3 and 5 agents, build and test speed compared with a laptop, and how responsive Orca feels when the agents run on the server.
2. **How to use Orca on a VPS:** connecting over SSH, running agents in parallel, reviewing changes, and keeping work running when the laptop is closed.

## Files

| File | What it is |
|---|---|
| `collect.sh` | Writes one row of server metrics (CPU, RAM, swap, load, disk, worktree size, agent count) to a CSV. Run it every minute during a test |
| `metrics.csv` | The cleaned results (added after the test) |
| `task-prompt.md` | The exact prompt given to every agent (added before the test) |

## Run the metrics script yourself

```bash
chmod +x collect.sh
while true; do RUN=my-test ./collect.sh; sleep 60; done
```

Set `WT_DIR` to the folder that holds your worktrees, and `AGENT` to your agent's process name (default `claude`). Output goes to `~/orca-test/metrics.csv`.

## Notes

- All numbers come from our own test, unless marked "official".
- Hostnames, IP addresses and usernames are removed from published data.
- The full write-up will be linked here once it is published.

---

*ServaRica is a Montreal-based hosting provider, running its own hardware and network since 2010, powered by Hydro-Québec.*
