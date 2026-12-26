# Orca Context

Orca 環境の正本は Orca リポジトリの `orca_context.md`。
ここには、このプロジェクトでの作業に必要な最小限の情報だけを書く。

- 実行環境: Mac (Mac1 / PC001)
- Orca Serve root: `~/Project`、port: 6768
- 他環境: WSL2 は `~/WSLProject` / 6769、Windows は `C:\Project` / 6768
- このプロジェクトの worktree は `/Users/taku/Project/Games/cargame/.worktrees/` 配下に作成する
- Orca の profile や DB を直接削除・変更しない。変更が必要なときは事前にバックアップを取る
- Orca を LAN 外へ直接 port 公開しない。リモート接続は Tailscale 経由
