#!/bin/bash
input=$(cat)

# One jq call, one value per line (tr strips the CR that jq adds on Windows)
mapfile -t F < <(jq -r '
  (.model.display_name // "Claude"),
  (.workspace.current_dir // .cwd // "."),
  (.cost.total_cost_usd // 0),
  ((.context_window.used_percentage // 0) | floor),
  ((.cost.total_duration_ms // 0) | floor)
' <<<"$input" | tr -d '\r')
MODEL=${F[0]}; DIR=${F[1]//\\//}; COST=${F[2]:-0}; PCT=${F[3]:-0}; DURATION_MS=${F[4]:-0}

CYAN='\033[36m'; GREEN='\033[32m'; YELLOW='\033[33m'; RED='\033[31m'; RESET='\033[0m'

# Color the context percentage based on usage
if [ "$PCT" -ge 90 ]; then CTX_COLOR="$RED"
elif [ "$PCT" -ge 70 ]; then CTX_COLOR="$YELLOW"
else CTX_COLOR="$GREEN"; fi

MINS=$((DURATION_MS / 60000)); SECS=$(((DURATION_MS % 60000) / 1000))
COST_FMT=$(printf '$%.2f' "$COST")

BRANCH=$(git -C "$DIR" branch --show-current 2>/dev/null)
[ -n "$BRANCH" ] && BRANCH=" | Branch: $BRANCH"

echo -e "Model: ${CYAN}${MODEL}${RESET} | Folder: ${DIR##*/}${BRANCH}"
echo -e "Context used: ${CTX_COLOR}${PCT}%${RESET} | Cost: ${YELLOW}${COST_FMT}${RESET} | Session time: ${MINS} min ${SECS} sec"
