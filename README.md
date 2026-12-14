<div align="center">

# 0bet □

**The anti-gambling shield built by someone who knows how the machine thinks.**

**[0bet.page](https://egorfedorov.github.io/0bet/) — live x-ray included** · [документация по-русски](#0bet--по-русски)

[![License: MPL 2.0](https://img.shields.io/badge/license-MPL--2.0-black.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-iOS%20%C2%B7%20macOS-black.svg)](#building-it-yourself)
[![Accounts](https://img.shields.io/badge/accounts-never-black.svg)](#why-open-source)
[![Protection](https://img.shields.io/badge/protection-never%20for%20sale-black.svg)](#what-it-never-does)

</div>

<br>

<p align="center">
  <img src="docs/assets/shot-day.png" width="230" alt="The day counter">
  <img src="docs/assets/shot-lab.png" width="230" alt="The laboratory">
  <img src="docs/assets/shot-x1.png" width="230" alt="An x-ray of streamer money">
</p>

## What it does

- **Application shield** — Apple's Screen Time framework holds the casino apps you choose behind a wall. No VPN, no traffic inspection, nothing leaves the phone.
- **Mirror intelligence** — a Safari content blocker fed by pattern recognition, not just domain lists. Mirrors the industry registers faster than any list can be updated.
- **DNS layer** — covers Chrome, Firefox, Edge and everything Safari cannot reach.
- **The 72-hour lock** — once the pledge is sealed, the shield cannot be lifted for 72 hours. Not by money, not by mood, not at 3am. This is not a feature. It is the point.
- **The laboratory** — interactive experiments running real casino mathematics on-device: the turnover trap, three nights of variance, the operator's chair (run the machine yourself — there is no lever position where the player wins), and a working provably-fair audit showing why *verified honest* still costs four cents a dollar.
- **The course** — thirty days inside the industry. Interactive x-rays: how streamers are insured against their own wins, how one game ships at three prices, what a VIP manager's script looks like from the inside, why the almost is manufactured.

## What it never does

- No accounts. No email. No analytics. No server that knows you exist.
- Protection is never for sale. Nobody will ever sell you the key out of your own lock.

## Why open source

A privacy product you cannot read is a promise. A privacy product you can read is a fact.
The blocklist compilation, the absence of tracking, the on-device-only design — all of it
is in these files. Audit it. If someone you love is inside this problem, fork it and build it for them.

## Supporting it

0bet is free, all of it, forever. If it bought you a morning you didn't have to fix,
you can support the work — pay what you can, from a dollar up:

**[polar.sh/0bet](https://polar.sh/0bet)** — every cent goes to mirror intelligence,
the daily hunt for new casino mirrors before they reach the people inside this problem.

Or support it by building it for someone who needs it. That counts double.

## Building it yourself

```bash
brew install xcodegen
xcodegen            # regenerates 0bet.xcodeproj from project.yml
xcodebuild -project 0bet.xcodeproj -scheme zerobet-ios build
```

A paid Apple Developer account is needed for the Screen Time entitlements on a physical device.
The lab's mathematics has a runnable check: `bash scripts/check-lab-math.sh`.

---

# 0bet — по-русски

**Анти-казино щит от человека изнутри индустрии. Бесплатно навсегда. Открытый код — потому что приватность должна проверяться, а не обещаться.**

Щит приложений через Screen Time, разведка зеркал в Safari, DNS-слой для остальных браузеров,
замок на 72 часа — не снять ни деньгами, ни настроением, ни в три ночи. Лаборатория гоняет
настоящую математику машин на устройстве. Курс — тридцать дней рентгена индустрии изнутри.

Никаких аккаунтов, аналитики, серверов. Защита не продаётся — никогда.
Поддержать можно донатом — сколько можешь, от доллара: **[polar.sh/0bet](https://polar.sh/0bet)**.

## License

Mozilla Public License 2.0 — the license Firefox uses on iOS.
Use it, fork it, protect people with it. Modifications to these files stay open.
