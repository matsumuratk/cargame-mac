#!/usr/bin/env bash
# Orca が worktree 作成時に実行する setup (orca.yaml の scripts.setup)。
# 新しい worktree に Git 管理外のディレクトリを用意する。
set -uo pipefail
cd "$(git rev-parse --show-toplevel)"
mkdir -p tmp output
scripts/claude-rc-setup.sh || echo "warn: Remote Control の接頭辞を設定できない"
exit 0
