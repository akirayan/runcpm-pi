# Raspberry Pi で CP/M（RunCPM + DEC Professional CP/M ディスク）

2026-12-11 作成。

## 背景

DEC Professional 350 の CP/M は、本体 PDP-11 用の OS ではなく、
CP/M Option Module（PC3XS-AA）という Z80-A + 64KB RAM + 4KB ROM の
拡張カード上で動く PRO-CP/M-80 でした。P/OS の上で動く形です。
Xhomer はこの Z80 カードをエミュレートしていないため、
Xhomer 上では CP/M は動きません。

一方、PRO-CP/M-80 v1.1 のシステムディスクイメージは
Don Maslin の CP/M アーカイブ（cpmarchives.classiccmp.org）に残っていました。

- `poscpms.td0`  CP/M-80 system disk for Pro-3xx
- `poscpmad.td0` applications disk, floppy system
- `poscpmah.td0` applications disk, hard disk system

TeleDisk 形式を LibDsk の dsktrans で raw 化し（409,600 バイト = RX50）、
セクタのスキュー（論理順 0,2,4,6,8,1,3,5,7,9）を戻して
CP/M ファイルシステム（boot 2 tracks, block 2048, directory 128 entries）
からファイルを抽出したのが `B/0/` の中身です。

PIP.COM / SUBMIT.COM / XSUB.COM / ED.COM / ASM.COM / DDT.COM /
LOAD.COM / STAT.COM / DUMP.COM / DUMP.ASM / SYSGEN.COM /
FILEXFER.COM / MOVCPM.COM

## Raspberry Pi でのセットアップ

前提: Raspberry Pi OS（32bit / 64bit どちらでも可）、ネットワーク接続。

```sh
sudo apt update
sudo apt install -y git build-essential unzip
sh setup-runcpm-pi.sh
~/runcpm/run-cpm.sh
```

RunCPM（Z80 CP/M エミュレータ、ホストのフォルダをドライブとして使う方式）を
Pi 上でビルドし、ドライブを配置します。

- A: RunCPM のマスターディスク（EXIT、FORMAT、Z80ASM など）
- B: 上記 PRO-CP/M-80 v1.1 のファイル

## 使い方

```
A0>DIR B:
A0>B:
B0>STAT
B0>PIP
*
B0>TYPE DUMP.ASM
```

終了は A: に戻って `EXIT`。

ファイルの出し入れは、Pi 側で `~/runcpm/A/0/`、`~/runcpm/B/0/` の
フォルダにそのままコピーするだけです。CP/M の 8.3 形式の名前で置いてください。

## 検証済み（2026-12-11、x86_64 Linux 上）

- RunCPM 6.9（commit 12fc57a）を `make posix build` でビルド成功
- B: の STAT.COM、PIP.COM が実際に起動することを確認
- DUMP.ASM が連続したテキストとして読めること（抽出の正しさ）を確認

ARM64 実機検証済み: 2026-12-12、Slackware AArch64 -current（darkstar）で
ビルド・起動を確認。Raspberry Pi 実機は未検証だが、同じ ARM64 Linux
なので通る見込みです。

同じスクリプトは ARM64 Linux（Slackware Builder VM、Kali aarch64 など）と
macOS（Apple Silicon 含む）でも使えます。macOS では自動で
`make macosx build` に切り替わります。macOS では事前に
Xcode Command Line Tools（`xcode-select --install`）が必要です。
apt の行は Linux 専用なので、Mac では読み飛ばしてください。

## ライセンス

setup スクリプトとドキュメントは MIT ライセンスです（`LICENSE` 参照）。
RunCPM 本体も作者による MIT ライセンスです。A: と B: の CP/M
プログラムファイルは対象外です。`NOTICE` を参照してください。
