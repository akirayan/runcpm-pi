# CP/M on Raspberry Pi (RunCPM + DEC Professional CP/M disk)

Created 2026-12-11. Japanese version: [README_ja.md](README_ja.md)

## Background

CP/M on the DEC Professional 350 was PRO-CP/M-80, running not on the
PDP-11 CPU but on the CP/M Option Module (PC3XS-AA), a Z80-A + 64 KB RAM
+ 4 KB ROM expansion card, on top of P/OS. Xhomer does not emulate that
Z80 card, so CP/M cannot run inside Xhomer.

The PRO-CP/M-80 v1.1 system disk image survives in Don Maslin's CP/M
archive (cpmarchives.classiccmp.org):

- `poscpms.td0` — CP/M-80 system disk for Pro-3xx
- `poscpmad.td0` — applications disk, floppy system
- `poscpmah.td0` — applications disk, hard disk system

The TeleDisk image was converted to raw with LibDsk's dsktrans
(409,600 bytes = RX50), the sector skew (logical order 0,2,4,6,8,1,3,5,7,9)
undone, and the files extracted from the CP/M filesystem
(2 boot tracks, 2048-byte blocks, 128 directory entries).
That extraction is the contents of `B/0/`:

PIP.COM / SUBMIT.COM / XSUB.COM / ED.COM / ASM.COM / DDT.COM /
LOAD.COM / STAT.COM / DUMP.COM / DUMP.ASM / SYSGEN.COM /
FILEXFER.COM / MOVCPM.COM

## Setup on Raspberry Pi

Requires Raspberry Pi OS (32-bit or 64-bit) and a network connection.

```sh
sudo apt update
sudo apt install -y git build-essential unzip
sh setup-runcpm-pi.sh
~/runcpm/run-cpm.sh
```

This builds RunCPM (a Z80 CP/M emulator that uses host folders as
drives; cloned from Yan's fork https://github.com/akirayan/RunCPM,
a fork of MockbaTheBorg/RunCPM) and lays out the drives:

- A: RunCPM master disk (EXIT, FORMAT, Z80ASM, ...)
- B: the PRO-CP/M-80 v1.1 files above

## Usage

```
A0>DIR B:
A0>B:
B0>STAT
B0>PIP
*
B0>TYPE DUMP.ASM
```

Exit by returning to A: and typing `EXIT`.

To exchange files, just copy them into `~/runcpm/A/0/` or
`~/runcpm/B/0/` on the host, using CP/M 8.3 names.

## Verified

- 2026-12-11, x86_64 Linux: RunCPM 6.9 (commit 12fc57a) builds with
  `make posix build`; STAT.COM and PIP.COM from B: actually run;
  DUMP.ASM reads as continuous text (extraction correctness).
- ARM64 verified: 2026-12-12, Slackware AArch64 -current (darkstar) —
  builds and boots. A real Raspberry Pi is not yet tested, but it is
  the same ARM64 Linux, so it should work.

The same script works on ARM64 Linux (Slackware Builder VM, Kali
aarch64, ...) and macOS (including Apple Silicon), where it switches
to `make macosx build` automatically. On macOS, install the Xcode
Command Line Tools first (`xcode-select --install`) and skip the
apt line, which is Linux-only.

## License

The setup script and documentation are MIT-licensed (see `LICENSE`).
RunCPM itself is MIT-licensed by its author. The CP/M program files
on A: and B: are not covered; see `NOTICE`.
