# 百葉箱シミュレーター（Stevenson Screen Simulator）

外気温・日射量・風速の24時間変動をもとに、**百葉箱内部の温度**と**直射日光下の温度（裸の温度計）**の推移を比較・可視化するシミュレーターです。  
CLI版（Go / Swift / JavaScript）と、リアルタイムグラフ描画を備えたGUI版（HTML Canvas / SwiftUI）を収録しています。

## 物理モデルの概要

* **日射の遮蔽と反射**: 白塗りの二重よろい戸により日射吸収を抑制。無対策の温度計は日射量に応じて大きく上昇します。
* **通風換気**: 風速が高いほど換気効率が上がり、外気温との差が縮小します。
* **熱容量（応答遅れ）**: 木製筐体の時定数により、急激な外気温変化に対してわずかな遅れを伴って追従します。
* **放射誤差の再現**: 無風・強日射の条件下では、百葉箱内部でもこもり熱によって外気温より高くなる挙動を確認できます。

## 構成

| 種別 | ファイル例 | 依存関係 | 特徴 |
| :--- | :--- | :--- | :--- |
| Go (CLI) | `main.go` | 標準ライブラリのみ | 24時間の温度推移をテーブル出力 |
| Swift (CLI) | `simulator.swift` | Foundation | CLI / Playground 向けシミュレーション |
| JavaScript (CLI) | `simulator.js` | Node.js / ブラウザ | `console.table` による比較出力 |
| HTML Canvas (GUI) | `index.html` | なし（単一HTML） | スライダー操作・再生/一時停止・無風テスト・24時間グラフ |
| SwiftUI (GUI) | `ContentView.swift` | SwiftUI, Charts | iOS 16+ / macOS 13+ 向けのリアルタイム `Chart` 描画 |

## 使い方

### CLI版

```bash
# Go
go run main.go

# Swift
swift simulator.swift

# JavaScript (Node.js)
node simulator.js
```

### GUI版（HTML Canvas）

1. HTML Canvas 版のコードを `index.html` として保存します。
2. ブラウザで `index.html` を開きます。
3. **日射ピーク**・**平均風速**・**気温振幅**・**再生時刻**を調整し、外気温・百葉箱内・直射日光下・放射誤差（`箱 - 外`）の変化を確認します。

### GUI版（SwiftUI）

1. Xcode で新規 App（SwiftUI）プロジェクトを作成します。
2. `ContentView.swift` を置き換えてビルド・実行します（iOS 16+ / macOS 13+ 推奨）。

## 実験・カスタマイズ例

* **無風テスト**: 風速を `0.0 m/s` に設定し、放射誤差がどの程度発生するか比較する。
* **Go バックエンド連携**: Go 側を `net/http` の JSON API 化し、HTML Canvas から取得する構成へ拡張する。
* **気象要素の追加**: 湿度・露点計算や、観測者による扉開閉時の熱流入イベントを組み込む。
