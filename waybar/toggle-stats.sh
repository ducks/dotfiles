#!/bin/bash
set -euo pipefail

config="$HOME/.config/waybar/stats_config.jsonc"
exec 9>"${XDG_RUNTIME_DIR:?}/waybar-stats.lock"
flock 9

# Discover the actual bars instead of trusting a stale or overwritten PID file.
pids=()
for proc in /proc/[0-9]*/cmdline; do
  [[ -O "$proc" && -r "$proc" ]] || continue
  args=()
  mapfile -d '' -t args < "$proc" 2>/dev/null || continue
  [[ ${#args[@]} -ge 3 ]] || continue
  case "${args[0]##*/}" in
    waybar|.waybar-wrapped) ;;
    *) continue ;;
  esac
  if [[ ${args[1]} == -c && ${args[2]} == "$config" ]]; then
    pid="${proc#/proc/}"
    pids+=("${pid%/cmdline}")
  fi
done

if ((${#pids[@]})); then
  for pid in "${pids[@]}"; do
    kill "$pid" || { [[ ! -d /proc/$pid ]] || exit 1; }
  done
else
  # Keep the lock until the launcher has become Waybar, but never pass it to the bar.
  nohup waybar -c "$config" 9>&- > /dev/null 2>&1 &
  pid=$!
  for ((attempt = 0; attempt < 100; attempt++)); do
    [[ -r /proc/$pid/comm ]] || { echo 'Waybar failed to start' >&2; exit 1; }
    read -r name < "/proc/$pid/comm"
    [[ $name == waybar || $name == .waybar-wrapped ]] && exit 0
    sleep 0.02
  done
  echo 'Timed out waiting for Waybar to start' >&2
  exit 1
fi
