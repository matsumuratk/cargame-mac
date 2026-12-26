# cargame

Claude Code / Codex / Antigravity(Gemini) 共通の作業指示。
CLAUDE.md と GEMINI.md はこのファイルを参照するだけなので、指示はここにだけ書く。

## プロジェクト概要

<!-- 目的、対象システム、主要な技術スタックを書く -->

## 実行環境

- macOS 上の bash / zsh (bash は 3.2)。Orca Serve の root は `~/Project`、port は 6768。
- スクリプトは bash 3.2 で動く書き方にする (`mapfile`、連想配列、`readlink -f` などを使わない)。

## ディレクトリ

- `src/` — ソースコード
- `docs/` — 設計資料。`decisions/` に ADR、`runbooks/` に運用手順
- `knowledge/shared/` — 他プロジェクトと共有してよい知識。作業前に関連するものを読む
- `knowledge/project/` — このプロジェクト固有の知識。外部に出さない
- `output/` — 成果物の出力先。Git 管理外
- `tmp/` — 一時ファイル。Git 管理外
- `.worktrees/` — Orca の worktree。Git 管理外

## 作業ルール

- ファイルの作成・変更はプロジェクトディレクトリ配下に限る。外に書く必要があるときはユーザーに許可を求める。
- 一時ファイルは `tmp/` に置く。
- Python は uv を使い、venv は `.venv` とする。
- Orca 関連のインフラ作業をする前に `docs/ORCA_CONTEXT.md` を読む。
- 判断や設計変更は `docs/decisions/` に ADR として残す。再利用できる知見は `knowledge/` に書く。
- worktree は Orca が作る。worktree の作成時に `scripts/orca-setup.sh` が自動で走る。

## 成果物 (output/)

- 成果物・生成ファイルは `output/` に作る。
- `output/` にファイルを作成したら、絶対パスをユーザーに伝える。

## Secret の扱い

- API キー・パスワード・認証情報をリポジトリ、このファイル、`knowledge/` に書かない。
- 平文の `.env` は Git 管理外。
- 平文のキーを書くしかない場合は、そのファイルを Git 管理外にしてユーザーに確認する。
- secret の値を表示・ログ出力・ファイル保存しない。トークンをユーザーに尋ねたり、会話に貼らせたりしない。

## 共有メモリ（Basic Memory / project: shared-memory）

複数の PC とエージェントで共有するメモ。置き場所は内容の範囲で分ける。
Basic Memory はエージェント (AI) 向けの記録、`docs/` は人向けの資料として扱う。重要な決定は両方に残す (`docs/decisions/` には人が読む ADR を書く)。

- このプロジェクトだけに関すること: `projects/cargame/handoff/`、`projects/cargame/decisions/`
- 複数のプロジェクトに共通すること（Orca 環境、ツール、全体の方針など）: `common/handoff/`、`common/decisions/`

- 作業開始時: handoff/ の該当ノートを読む（`projects/cargame/handoff/`。関係するときは `common/handoff/` も）
- 重要な決定をしたとき: decisions/ に理由も含めて記録する
- 作業終了時: handoff/ の該当ノートを更新する
- handoff のノートは作業単位で 1 つにする（ノート名は worktree 名。本体での作業は `main`）
- 認証情報と個人情報は書かない
