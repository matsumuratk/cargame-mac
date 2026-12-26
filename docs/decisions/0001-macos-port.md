# 0001 RAINRUNNER を macOS の OpenGL 4.1 に移植する

日付: 2026-12-26 / 状態: 採用

## 背景
Windows 版は OpenGL 4.3〜4.5 の機能を使う。macOS の OpenGL は 4.1 まで。ゲームの内容と数値は変えない。

## 決定
- Metal に書き直さず、OpenGL 4.1 に下げる。
- 深度: 行列とシェーダーの計算は 0..1 の逆 Z のまま残し、頂点シェーダーの最後で `gl_Position.z = 2z - w` とする（`Renderer::prog` が自動で付ける）。SSR などが使う `VP` の z もそのまま正しい。射影行列の側を変える案は、SSR と逆行列の計算も直す必要があり見送った。
- `layout(binding=N)` はコンパイル前に取り除き、リンク後に同じ番号を設定する。シェーダーのファイルは Windows 版と同じ。
- 画面への出力は raylib の DPI 拡大を使わず、物理ピクセルで `glBlitFramebuffer` する。
- フルスクリーンは `ToggleFullscreen`。枠なしウィンドウはメニューバーの下に残るため。
- 記録とログは `~/Library/Application Support/RAINRUNNER/`。アプリの中に書くと署名が壊れるため。

## 影響
OpenGL は macOS で非推奨。将来 OS から外された場合は Metal への移植が要る。
