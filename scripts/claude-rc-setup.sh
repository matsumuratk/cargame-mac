#!/usr/bin/env bash
# Claude Code の Remote Control セッション名の接頭辞を <プロジェクト名>.<PC名> にする (冪等)。
# worktree では <プロジェクト名>.<worktree名>.<PC名> にする。
# .claude/settings.local.json (マシンごと、Git 管理外) に書く。pi と scripts/orca-setup.sh (worktree 作成時) が実行する。
# PC 名の決め方: 環境変数 ORCA_PC_ID > ~/.config/orca-pi/pc-id の 1 行目 > このスクリプトの既定値。
# Remote Control の ON 自体は Orca の設定 (Claude の起動引数 --remote-control) で行う。
set -euo pipefail
DEFAULT_PC_ID=""   # この環境の既定の PC 名 (pi が埋め込む)
cd "$(git rev-parse --show-toplevel)"
# worktree でも、メインリポジトリのディレクトリ名をプロジェクト名にする
main_dir="$(dirname "$(cd "$(git rev-parse --git-common-dir)" && pwd -P)")"
PROJECT="$(basename "$main_dir")"
# worktree のときは、そのディレクトリ名を worktree 名にする (使えない文字は _ に置き換える)
WORKTREE=""
if [[ "$(pwd -P)" != "$main_dir" ]]; then WORKTREE="$(basename "$PWD" | tr -c 'A-Za-z0-9._\n-' '_')"; fi

pc="${ORCA_PC_ID:-}"
pc_file="$HOME/.config/orca-pi/pc-id"
if [[ -z "$pc" && -f "$pc_file" ]]; then pc="$(head -n1 "$pc_file" | tr -d ' \t\r\n')"; fi
pc="${pc:-$DEFAULT_PC_ID}"
if [[ -z "$pc" ]]; then
  echo "warn: PC 名が未設定のため Remote Control の接頭辞を設定しない。設定例: mkdir -p ~/.config/orca-pi && echo pc001.mac > $pc_file" >&2
  exit 0
fi
[[ "$pc" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "invalid PC 名: $pc" >&2; exit 1; }
prefix="$PROJECT${WORKTREE:+.$WORKTREE}.$pc"

mkdir -p .claude
python3 -I - ".claude/settings.local.json" "$prefix" <<'PY'
import json, os, sys
path, prefix = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
data["remoteControlSessionNamePrefix"] = prefix
data.setdefault("env", {})["CLAUDE_REMOTE_CONTROL_SESSION_NAME_PREFIX"] = prefix
with open(path + ".tmp", "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
os.replace(path + ".tmp", path)
PY
echo "Remote Control の接頭辞: $prefix (.claude/settings.local.json)"
