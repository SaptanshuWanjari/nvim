#!/usr/bin/env sh
set -eu

ROOT="/home/saptanshu/.dotfiles/.worktrees/nvim-013-treesitter-migration/nvim/.config/nvim"
OUT="$(mktemp)"
export XDG_CONFIG_HOME="/home/saptanshu/.dotfiles/.worktrees/nvim-013-treesitter-migration/nvim/.config"
export XDG_DATA_HOME="/home/saptanshu/.dotfiles/.worktrees/nvim-013-treesitter-migration/nvim/.local/share"
export XDG_STATE_HOME="/home/saptanshu/.dotfiles/.worktrees/nvim-013-treesitter-migration/nvim/.local/state"
export XDG_CACHE_HOME="/home/saptanshu/.dotfiles/.worktrees/nvim-013-treesitter-migration/nvim/.cache"
export NVIM_TS_MIGRATION="1"

if ! nvim --headless -u "$ROOT/init.lua" -l "$ROOT/scripts/ts_migration_smoke.lua" >"$OUT" 2>&1; then
  cat "$OUT"
  echo "SMOKE_FAIL: nvim exited non-zero"
  rm -f "$OUT"
  exit 1
fi

if grep -q "module 'nvim-treesitter.configs' not found" "$OUT"; then
  cat "$OUT"
  echo "SMOKE_FAIL: legacy configs module missing"
  rm -f "$OUT"
  exit 1
fi

if grep -q "attempt to call method 'range'" "$OUT"; then
  cat "$OUT"
  echo "SMOKE_FAIL: treesitter range nil error"
  rm -f "$OUT"
  exit 1
fi

if ! grep -q "SMOKE_OK" "$OUT"; then
  cat "$OUT"
  echo "SMOKE_FAIL: smoke marker missing"
  rm -f "$OUT"
  exit 1
fi

echo "SMOKE_PASS"
rm -f "$OUT"
