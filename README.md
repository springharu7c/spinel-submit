# spinel-submit

[Spinel](https://github.com/matz/spinel) を利用し、RubyのコードからAtCoder向けのバイナリ埋め込み提出コードを生成するツールです。Windows CMDからWSLを経由して実行します。

## セットアップ

WSL2（Ubuntu 24.04推奨）が必要です。

1. このリポジトリをクローンまたはダウンロードする。
2. CMDで `setup.cmd` を実行する（WSLのsudo権限が必要）。
3. このフォルダをWindowsの環境変数 `Path` に追加する。

## 使用方法

```cmd
sp a.rb
```

`a_sub.rb` が生成されます。生成されたコードをAtCoderに提出してください。

```cmd
sp a.rb && clip < a_sub.rb
sp --help
```

## 注意事項

- 本ツールの作成にあたっては、ChatGPTを全面的に使用しました。実行時には生成AIを使用しません。
- [AtCoderの生成AI対策ルール](https://info.atcoder.jp/entry/llm-rules-ja) に従い、元ソースと使用バージョンの公開URLを確認できるようにしてください。元ソースは自動で添付されます。依存ソースの添付には `--include-source` を使用できます。
- コンテスト開始前に `sp --set-generator-url https://github.com/springharu7c/spinel-submit` を実行してください（必要に応じて実際の使用バージョンのURLに変更）。
- Spinelは通常のRubyと完全互換ではありません。動作を確認してから提出してください。
- バイナリの配布時は[Spinelのライセンス](https://github.com/matz/spinel/blob/98d39ab55875251a7104eefb69f51c7a2c468a5c/LICENSE)に従ってください。ライセンス全文は自動添付されません。

## 参考

- [AtCoder：RubyとC++と自作ツールで入青した、あと自作ツールの紹介](https://zenn.dev/mnonamer/articles/atcoder-blue)
- [NanaCLのバイナリ提出機能](https://github.com/sevenc-nanashi/nanacl/blob/d18d18635ccb7764ccd50836e82ad9c3e38f96d3/lib/nanacl/exe/binary/main.rb)
