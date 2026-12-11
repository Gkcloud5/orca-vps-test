#!/usr/bin/env bash
# Append one row of server metrics to a CSV. Part of the Orca VPS test (see test-plan-orca.md).
#
# Usage:   RUN=R5-1 ./collect.sh
# Options (environment variables):
#   RUN       label for this run, e.g. R0-idle, R3-2         (default: manual)
#   WT_DIR    folder holding Orca's worktrees on the server  (default: ~/orca-worktrees)
#   AGENT     process name to count as an agent              (default: claude)
#   OUT       CSV file to write                              (default: ~/orca-test/metrics.csv)
set -euo pipefail

RUN="${RUN:-manual}"
WT_DIR="${WT_DIR:-$HOME/orca-worktrees}"
AGENT="${AGENT:-claude}"
OUT="${OUT:-$HOME/orca-test/metrics.csv}"
mkdir -p "$(dirname "$OUT")"

# CPU % used, sampled over 1 second from /proc/stat
read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
sleep 1
read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat
busy=$(( (u2+n2+s2+q2+sq2+st2) - (u1+n1+s1+q1+sq1+st1) ))
idle=$(( (i2+w2) - (i1+w1) ))
cpu_pct=$(awk -v b="$busy" -v i="$idle" 'BEGIN { t=b+i; printf "%.1f", (t>0 ? 100*b/t : 0) }')
iowait_pct=$(awk -v w="$(( w2 - w1 ))" -v b="$busy" -v i="$idle" 'BEGIN { t=b+i; printf "%.1f", (t>0 ? 100*w/t : 0) }')

# Memory and swap in MB
read -r mem_total mem_used mem_avail < <(free -m | awk '/^Mem:/ {print $2, $3, $7}')
read -r swap_total swap_used < <(free -m | awk '/^Swap:/ {print $2, $3}')

# Load average (1 min) and vCPU count
load1=$(cut -d' ' -f1 /proc/loadavg)
vcpus=$(nproc)

# Disk: root filesystem used (GB) and worktree folder size (MB)
disk_used_gb=$(df -BG --output=used / | tail -1 | tr -dc '0-9')
if [ -d "$WT_DIR" ]; then
  wt_mb=$(du -sm "$WT_DIR" 2>/dev/null | cut -f1)
else
  wt_mb=0
fi

# Running agent processes
agents=$(pgrep -c -x "$AGENT" || true)

if [ ! -s "$OUT" ]; then
  echo "timestamp,run,cpu_pct,iowait_pct,load1,vcpus,mem_total_mb,mem_used_mb,mem_avail_mb,swap_total_mb,swap_used_mb,disk_used_gb,worktrees_mb,agent_procs" > "$OUT"
fi
echo "$(date -u +%Y-%m-%dT%H:%M:%SZ),$RUN,$cpu_pct,$iowait_pct,$load1,$vcpus,$mem_total,$mem_used,$mem_avail,$swap_total,$swap_used,$disk_used_gb,$wt_mb,$agents" >> "$OUT"
