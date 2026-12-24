# spinel-submit (sp) — ver2

Windows CMDからWSL上の[Spinel](https://github.com/matz/spinel)を呼び出し、Rubyの解答をLinux x86-64用の実行ファイルへコンパイルするツールです。Zlibで圧縮しBase64化したバイナリをRubyコードへ埋め込み、元ソースをコメントとして添付します。

普段はRubyで解答を書き、定数倍が問題になったときだけ利用する想定です。OJ、NanaCL、PowerShellは不要です。AtCoderへの提出は手動で行います。

## セットアップ

前提はWindows上のWSL2（Ubuntu/Debian x86-64）、ネット接続、WSLのsudo権限です。Ubuntu 24.04を推奨します。

1. このリポジトリをクローンするかZIPで取得し、任意の固定フォルダに展開します。
2. CMDでそのフォルダに移動して `setup.cmd` を実行します。既定以外のWSLディストリビューションを使う場合は、先に `set "SPINEL_DISTRO=Ubuntu-24.04"` のように実際のディストリビューション名を設定します。
3. Spinelのビルドと小さな入出力テストが成功すれば、リポジトリのフォルダをWindowsのユーザー環境変数 `Path` に追加します。

初回のセットアップはLinux側に必要なパッケージを導入し、`~/.local/share/spinel-submit/spinel` にSpinelを取得します。既に同名のクローンがある場合は再利用します。新規取得時にはテスト時のリビジョン `98d39ab55875251a7104eefb69f51c7a2c468a5c` を使用します。生成ツールは `/usr/local/bin/spinel-submit` にインストールされます。

## 使用方法

```cmd
nvim a.rb
ruby a.rb
sp a.rb
```

`a.rb` の隣に `a_sub.rb` を生成します。

```cmd
sp a.rb && clip < a_sub.rb
sp f.rb -o custom.rb
sp f.rb --source-url https://atcoder.jp/contests/example/submissions/123
sp f.rb -I lib --include-source lib/dsu.rb
sp --doctor
sp --help
```

## AtCoderのルールについて

- [AtCoder生成AI対策ルール（20261014版）](https://info.atcoder.jp/entry/llm-rules-ja) を確認してください。2026年10月20日から、バイナリ化前の元コードを確認可能にする必要があります。
- 生成ファイルは元のRubyコードをコメントとして添付します。独自の依存ソースも `--include-source` で添付するなどして、確認可能にしてください。
- このツールはコンテスト開始前に生成AIを用いて作成されたコードを含みます。対象コンテストで利用する場合は、開始前に公開された実際の使用バージョンの参照URLを含める必要があります。以下をコンテスト開始前に一度実行すると、以降の出力にURLを付けます。

```cmd
sp --set-generator-url https://github.com/springharu7c/spinel-submit
```

コンテスト中に生成AIは呼び出しません。ただし、公式運営がこの個別ツールを明示的に承認したという意味ではありません。各コンテストの規約とライセンスを確認してください。

## 注意

- Linux x86-64 ELFとglibc要求バージョンを検査し、512 KiBの提出コードサイズ制限を保守的に確認します。ジャッジでの完全な互換性は保証しません。
- SpinelはCRubyの完全互換ではありません。出力の一致をローカルおよび過去問で確認してください。
- `spinel_submit_ver2.rb` は実際に利用しているver2の生成スクリプトです。`test_generator_ver2.rb` は圧縮・復元、コメント、出力名、構文、サイズ制限、上書き保護の単体テストです。
- 参考実装: [NanaCLのバイナリ提出機能](https://github.com/sevenc-nanashi/nanacl/blob/d18d18635ccb7764ccd50836e82ad9c3e38f96d3/lib/nanacl/exe/binary/main.rb)。本ツールは独立したRubyスクリプトとして実装しています。
- Spinel自体はこのリポジトリには同梱していません。Spinelおよびランタイムのライセンスについては[上流のLICENSE](https://github.com/matz/spinel/blob/98d39ab55875251a7104eefb69f51c7a2c468a5c/LICENSE)を確認し、再配布時には必要な通知を添付してください。現行の生成ツールは上流ソースのURLを出力しますが、ライセンス全文の自動添付は実装していません。

単体テスト:

```cmd
ruby test_generator_ver2.rb
```
