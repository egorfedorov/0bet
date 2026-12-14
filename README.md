# 0bet

**A privacy-first anti-gambling shield for iPhone and Mac. Free forever. Open, because privacy claims should not need trust — they should need reading.**

0bet is built by someone who worked inside the gambling industry and knows exactly
how the machine thinks. It does not block casinos the way a blacklist does.
It understands them.

## What it does

- **Application shield** — Apple's Screen Time framework holds the casino apps you choose behind a wall. No VPN, no profile of your traffic, nothing leaves the phone.
- **Mirror intelligence** — a Safari content blocker fed by pattern recognition, not just domain lists. Mirrors the industry registers faster than any list can be updated.
- **DNS layer** — covers Chrome, Firefox, Edge and everything else Safari cannot reach.
- **The 72-hour lock** — once the pledge is sealed, the shield cannot be lifted for 72 hours. Not by money, not by mood, not by 3am. This is not a feature. It is the point.
- **The Laboratory** — five interactive experiments that run real casino mathematics on your device: the turnover trap, three nights of variance, the operator's chair (run the machine yourself — there is no lever position where the player wins), and a working provably-fair audit that shows why "verified honest" still costs you 4 cents a dollar.
- **The course** — thirty days inside the industry. Interactive x-rays: how streamers are insured against their own wins, how one game ships at three different prices, what a VIP manager's script looks like from the inside.

## What it never does

- No accounts. No email. No analytics. No server that knows you exist.
- Protection is never for sale. Nobody will ever sell you the key out of your own lock.

## Why open source

A privacy product you cannot read is a promise. A privacy product you can read is a fact.
The blocklist compilation, the absence of tracking, the on-device-only design — all of it
is in these files. Audit it. If someone you love is inside this problem, fork it.

## Supporting it

0bet is free, all of it, forever. If it bought you a morning you did not have to fix,
you can support the work — pay what you can, from a dollar up:

**[polar.sh/0bet](https://polar.sh/0bet)** — every cent goes to mirror intelligence,
the infrastructure that tracks new casino mirrors daily.

## Building it yourself

```bash
brew install xcodegen
xcodegen            # regenerates 0bet.xcodeproj from project.yml
xcodebuild -project 0bet.xcodeproj -scheme zerobet-ios build
```

The lab's mathematics has a runnable check: `bash scripts/check-lab-math.sh`.

---

# 0bet — по-русски

**Анти-казино щит для iPhone и Mac. Бесплатно навсегда. Открытый код — потому что приватность должна проверяться, а не обещаться.**

Приложение построено человеком изнутри индустрии. Щит приложений через Screen Time,
разведка зеркал в Safari, DNS-слой для остальных браузеров, замок на 72 часа —
не снять ни за деньги, ни настроением, ни в три ночи. Лаборатория гоняет настоящую
математику машин на устройстве. Курс — тридцать дней рентгена индустрии изнутри.

Никаких аккаунтов, аналитики, серверов. Защита не продаётся — никогда.
Поддержать работу можно донатом — сколько можешь, от доллара: **polar.sh/0bet**.

## License

Mozilla Public License 2.0 — the same license Firefox uses on iOS.
Use it, fork it, protect people with it. Modifications to these files stay open.
