#!/usr/bin/env bash
dir="${1:-$PWD}"
max_len=24
branch=$(git -C "$dir" rev-parse --abbrev-ref HEAD 2>/dev/null) || exit 0
if [ "${#branch}" -gt "$max_len" ]; then
  branch="${branch:0:$((max_len - 1))}…"
fi
dirty=""
if [ -n "$(git -C "$dir" status --porcelain --ignore-submodules=dirty 2>/dev/null | head -n 1)" ]; then
  dirty="*"
fi
printf '#[fg=#1e1428]#[bg=#1e1428,fg=#ffb59f,bold]  %s%s #[bg=default,fg=#1e1428] ' "$branch" "$dirty"
