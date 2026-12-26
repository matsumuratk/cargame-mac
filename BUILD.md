# ビルド（macOS）

C++20 / raylib 6.2（同梱）/ OpenGL 4.1。必要なものは Xcode のコマンドラインツールだけ。

    make -j8        # build/RAINRUNNER.app ができる（アドホック署名）

`Makefile.windows` は移植元の Windows 用。Mac での変更を入れた後の Windows ビルドは未確認。

文言を追加したら `python3 tools/chars.py` で `data/chars.txt`（フォントに読み込む文字）を更新する。

実行ファイルは `build/RAINRUNNER.app/Contents/MacOS/RAINRUNNER`。出力先は絶対パスで渡す。

| 確認用の起動 | 内容 |
|---|---|
| `--bot <出力先> <開始話> <終了話> <依頼数> [撮影間隔秒]` | 自動操縦で通しプレイ。話は 0〜9。改造段階は開始話で決まるので、クリア確認は `N N 0` で 1 話ずつ行う |
| `--ui <出力先>` | 全メニュー画面を画像にする |
| `--perf <出力ファイル> <話> <幅> <高さ>` | 1 フレームの処理時間（glFinish 込み）を測る |
| `--play <出力ファイル> <話> <秒>` | 通常のループを自動操縦で動かし、フレーム間隔を測る |
| `--shots <出力先>` | 通常のループを毎秒撮影する（撮影で重くなるので fps の測定には使わない） |
| `--trailer <出力先> <番号[,開始秒]> <幅> <高さ>` | トレーラーの 1 ショットを撮る（ffmpeg が必要。Mac では未確認） |

ログと記録は `~/Library/Application Support/RAINRUNNER/`。`SHADER` / `LINK` の行はシェーダーの失敗。

## 配布用ディスクイメージ

    make dist       # output/RAINRUNNER-<版>-mac.dmg（Developer ID 署名）

版は `packaging/Info.plist` の `CFBundleShortVersionString`。初回起動時の警告をなくすには、続けて Apple の公証を受けて結果を埋め込む。

    xcrun notarytool submit <dmg> --key <p8 のパス> --key-id <Key ID> --issuer <Issuer ID> --wait
    xcrun stapler staple <dmg>
    spctl -a -vv -t open --context context:primary-signature <dmg>   # accepted になれば完了
