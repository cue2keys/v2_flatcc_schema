# v2_flatcc_schema

くっつきー2 の QMK FW、モジュールFW、Web Appの共通定義を保持するリポジトリです。

主要なファイルは、`schema/*.fbs`です。
[flatc](https://github.com/google/flatbuffers)および[flatcc](https://github.com/dvidelabs/flatcc)を使い、C言語とTypeScript向けの定義とクライアントを生成し、各リポジトリで利用します。

このリポジトリでは成果物を管理せず、利用するリポジトリにコミットしバージョン管理します。

## 必要なもの

- `flatc`
- `flatcc`
- `git`

## セットアップ

```sh
git clone --depth 1 https://github.com/dvidelabs/flatcc.git ./vendor/flatcc
make -C ./vendor/flatcc
```

## ビルド

```sh
./tools/generate.sh --ts-out ./out/ts --c-out ./out/c
```
