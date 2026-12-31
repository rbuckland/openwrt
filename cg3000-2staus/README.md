# NETGEAR CG3000-2STAUS

OpenWrt access point build. Based on [rikka0w0's BCM338x port](https://github.com/rikka0w0/openwrt/tree/bcm3380-b43)
([openwrt/openwrt#17464](https://github.com/openwrt/openwrt/pull/17464)), plus Wi-Fi, roaming and console fixes.
Unofficial, tested on one unit.

## Hardware

| Part | Chip |
|---|---|
| SoC | BCM3383, 128 MB RAM |
| Switch | BCM53125, `b53` |
| Radio | BCM4331 rev 2, HT-PHY rev 1, radio 2059, 3x3, 2.4 GHz, `b43` |

## Fixes

| Patch | What |
|---|---|
| 709 | Clients roaming in from another AP no longer stall |
| 710 | Read SPROM rev 9 per-rate power offsets |
| 864 | Correct the strong-signal clip threshold (all HT-PHY devices) |
| 865 | Correct HT-PHY TX control word (all HT-PHY devices) |
| 866 | SPROM power calibration, MCS 0-7 |
| 867 | Rate control credits the rate that was used |
| 868 | Retry limits take effect, 10 tries instead of 4 |
| 869 | Strong clients no longer lose frames in bursts |
| 870 | Large voice, video and background frames no longer stop the queue |
| 872 | Register dump in debugfs, debug builds only |
| dtsi | Readable console at 115200 |

b43 used the N-PHY layout for TX PHY control word 1. HT-PHY differs:

| Bits | N-PHY | HT-PHY |
|---|---|---|
| 0-2 | bandwidth | bandwidth |
| 3-8 | mode, coding rate | signed power offset, 0.5 dB |
| 10-14 | coding rate, modulation | spatial map |

Frame delivery at close range, 1000-byte pings:

| Rate | Before | After |
|---|---|---|
| MCS 4 | 10-16% | 100% |
| MCS 5 | 0% | 100% |
| MCS 7 | 0% | 98% |

TCP downlink went from 10.8 to 20 Mbit/s.

Patch 869, phone at -23 dBm, setting switched every 4 s:

| Core 2 gains | Frames | Failed |
|---|---|---|
| Overwritten | 10458 | 14.2% |
| Intact | 29389 | 0.1% |

## Limits

One stream, 20 MHz, no aggregation, 2.4 GHz only. No cable modem support.

## Download

Images are on the [releases page](https://github.com/rbuckland/openwrt/releases), built by GitHub Actions.

## Build

Needs a case-sensitive file system.

```sh
cp cg3000-2staus/feeds.conf feeds.conf
./scripts/feeds update -a && ./scripts/feeds install -a
cp -r cg3000-2staus/files files
cp cg3000-2staus/config.seed .config && make defconfig
make -j"$(nproc)"
```

## Install

First install needs serial and U-Boot, see [#17464](https://github.com/openwrt/openwrt/pull/17464).
Back up the whole NAND first. After that, use `sysupgrade`.
Boots with OpenWrt defaults: 192.168.1.1, DHCP on, no root password, Wi-Fi off. Set these before joining a LAN.
