# 0bet — agent instructions

0bet is a privacy-first anti-gambling instrument for iOS and macOS: protection (Screen Time shields,
Safari web shield, 72-hour commitment lock), intervention (the urge room, play-the-tape-forward),
and the Lab (the slot machine's real math, x-rayed — Turnover Trap and Three Nights run on-device).
The brand is the inversion of 1oto: five hollow squares, and nothing ever fills. Strict monochrome,
square corners, Medeo Sans + JetBrains Mono — nothing on screen may look like a casino.

## Build

XcodeGen regenerates the project — run it after adding any file:

```
xcodegen generate
xcodebuild -project 0bet.xcodeproj -scheme zerobet-ios -destination 'platform=iOS Simulator,id=<SIM>' -configuration Debug build
xcodebuild -project 0bet.xcodeproj -scheme zerobet-mac -destination 'platform=macOS' -configuration Debug build
```

Device builds need `-allowProvisioningUpdates` while profiles regenerate.

## Debug launch flags (simctl cannot tap — every screen is verifiable through these)

```
-debug-sealed           pledge sealed, day zero 11 days back (DAY 012), milestones silenced
-debug-pledged          today's morning ritual already done
-debug-scene lab|help   open on a room
-debug-sheet urge|lock  open under a sheet
-debug-lab turnover|nights|shieldPreview|operator|provablyFair   open a lab sheet over -debug-scene lab
-debug-xray 1|2|3         open a course x-ray over -debug-scene lab
```

The catalog is never pruned by matching sources: keys with %lld/%@ specifiers and multiline
keys with real newlines do not appear verbatim in Swift sources, so source-matching deletes live
translations. Dead keys cost nothing — leave them.

The lab's math has a runnable check, compiled from the live sources — run it after touching
`Shared/Lab/`: `bash scripts/check-lab-math.sh` (a few seconds, fails loudly).

Catalog note: keys are English source literals, but format-specifier keys (`%lld …`)
and multiline keys (real newlines) never match source text verbatim — never prune the
catalog by source-matching; dead keys cost nothing, a wrong prune costs translations.

Shoot states like this:

```
xcrun simctl launch <SIM> app.zerobet.ios -debug-sealed -debug-pledged
sleep 3 && xcrun simctl io <SIM> screenshot /tmp/shot.png
```

## Layout

- `Shared/` — everything both platforms compile: DesignSystem (Ink, InkFont, InkButton, BrandSquares,
  TeachingStrip), Screens, Lab, Blocker (web shield), Support (DayStore, Notify, DebugSeed).
- `iOS/` — app entry + ShieldManager (FamilyControls). `macOS/` — menu bar app entry.
- `SafariBlocker/` — content-blocker extension; reads only `blockerList.json` from the App Group.
- `Widget/` — WidgetKit extension (lock screen circular/rectangular/inline, home small/medium).
- `Shared/Blocker/casino-domains.txt` — the seed list; `WebShield.compileAndInstall()` compiles it
  into one JSON rule in the group container. The update path for a future mirror-intelligence
  backend is the same file in the same place — architecture is the point, not the seed count.

## Counting rules (product truth, never change quietly)

- DAY count = current streak; a relapse restarts it at one.
- MONEY and SPINS are lifetime and never go down — setback is information, not erasure.
- The morning ritual (one tap "today I don't bet") is the daily winnable action; it never gates the count.
- Notifications: ONE per day maximum, 09:00, factual copy. The channel is protected — never add more
  without the owner's explicit decision. No guilt copy anywhere: shame triggers relapse.

## The xcodegen entitlements trap — read before touching project.yml

xcodegen GENERATES the .entitlements files from the `entitlements:` section of project.yml.
Editing the .entitlements files by hand is a lie: the next `xcodegen generate` wipes them back
to `<dict/>`, and then every build signs gutted — no Family Controls, no App Group — while the
profiles stay perfectly fine and nothing anywhere errors. The tell: the `.xcent` request itself
contains only get-task-allow. The entitlements now live in project.yml `properties:` — never
edit the generated files; always edit project.yml. **The same trap eats Info.plist**: xcodegen
rewrites the plist at `info: path:` from the `properties:` block — a hand-written plist with
NSExtension gets silently replaced by a generated one without it, and the app then fails to
install with "Failed to create app extension placeholder" while the build stays green.
(2026-12-15: cost a debugging round on the pulse extension.) (2026-12-14: this exact trap ate a day —
the device build was "verified" one evening, then silently gutted the next morning by one
innocent xcodegen re-run for the DNS shield.)

Diagnosis chain, cheapest first:
  1. `codesign -d --entitlements - <app>` — what the binary actually carries
  2. the `.xcent` in the target's build intermediates — what was REQUESTED
     (if gutted here: it's project.yml, not the profiles)
  3. `embedded.mobileprovision` inside the product — what Apple granted
  4. profiles live in `~/Library/Developer/Xcode/UserData/Provisioning Profiles/` in modern
     Xcode — `~/Library/MobileDevice/Provisioning Profiles` is empty, deleting it does nothing

Family Controls Distribution: approved 2026-12-14 (request X7RU5MVFT9, same day). The managed
capability needed NO portal checkbox — once the xcent actually asked for it, automatic signing
minted a distribution profile with `com.apple.developer.family-controls: true` on its own.
Verified in the exported IPA: profile FC=True, binary FC=YES, get-task-allow=false.

## Signing state (as of 2026-12-14)

- Team RY5P5Y66S4. Bundle ids created: `app.zerobet.ios`, `.widget`, `.SafariBlocker`; APP_GROUPS
  capability enabled on all three via asc.
- NOT DONE (needs the owner once): `asc web auth login` (interactive, 2FA), then
  `bash scripts/finish-signing.sh` — creates group.app.zerobet.shared, assigns it, enables
  Family Controls, rebuilds. Until then entitlements strip out of the signature and the App Group,
  the widget snapshot and the shields are dead — everything else works.
- Family Controls DISTRIBUTION needs Apple's approval form per bundle id — the owner applies,
  it takes days-weeks, it is the critical path for TestFlight.


## Localization (2026-12-14)

- RU/EN live in `Shared/Localizable.xcstrings` (source language en; missing keys fall back to
  the English key itself, so the catalog only carries translations).
- The house components take `LocalizedStringKey`; data (money, counts, clock) passes as
  `InkLabel(verbatim:)`. Copy composed at runtime uses `String(localized:)` (see Notify.swift).
- Content copy in data tables (machine names in MonteCarlo) resolves through
  `InkLabel(LocalizedStringKey(...))` at render.
- Verify with: `xcrun simctl launch ... -AppleLanguages "(ru)"` and screenshot.
- Not localized yet by design: the user's own pledge (user content), the `$` currency
  (the machine's currency — casinos denominate in USD; deliberate), regional helplines
  (needs a verified per-region directory — phase 2, never invent phone numbers).

## Safari blocker fallback (2026-12-14)

- `SafariBlocker/blockerList.json` is generated by `python3 scripts/compile-blocklist.py`
  from `Shared/Blocker/casino-domains.txt` — rerun it after every list edit.
- The extension prefers the App Group rules (fresher, server-updatable) and falls back to the
  bundled seed — so blocking works on a real phone even before the App Group signing is done,
  once the person enables the extension in Settings → Safari → Extensions.

## macOS DNS shield — App Store reality (2026-12-15)

- The hosts-file shield is DEAD for App Store distribution: sandboxed apps may not use
  privilege escalation, full stop. `MacHostsShield.swift` is deleted; do not resurrect it
  in the store build. (The owner may still have the block in /etc/hosts from the experiment —
  removal: strip lines between `# 0BET-SHIELD-BEGIN/END` then `dscacheutil -flushcache`.)
- `Shared/Blocker/MacDNSShield.swift` is the replacement: NEDNSSettingsManager +
  NEDNSOverHTTPSSettings pointed at the same ControlD filtering resolver as iOS.
  Entitlements (in project.yml, never the generated file): sandbox, network.client,
  `com.apple.developer.networking.networkextension: [dns-settings]` — the NETWORK_EXTENSIONS
  capability is enabled on the bundle id in the portal; automatic signing mints the rest.
- Universal purchase = ONE bundle id: the mac target ships as `app.zerobet.ios` (same record,
  same SKU). `app.zerobet.mac` was created in the portal and abandoned — harmless clutter.
- macOS App Store REQUIRES `LSApplicationCategoryType` in the plist or the upload is rejected
  (error 90242) — iOS does not. It's in project.yml (`public.app-category.healthcare-fitness`).
- macOS device registration: use the **Provisioning UDID** (`system_profiler SPHardwareDataType`),
  NOT the Hardware UUID — Apple Silicon Macs carry both, Xcode wants the ECID-style one
  (00008122-…). Registering the Hardware UUID is silently useless: every build keeps erroring
  "device isn't registered".
- macOS screenshots: capture the debug build on the host Mac — the window sometimes spawns
  offscreen, reposition it with AppleScript (`set position of window "0bet"`), shoot at logical
  1280x800 (= physical 2560x1600, an accepted APP_DESKTOP size), flatten alpha before upload
  or asc rejects the PNGs.
- The debug launch flags (-debug-sealed etc.) work on macOS too.

## Mirror intelligence (2026-12-14)

- `Shared/Blocker/casino-domains.txt` carries two kinds of lines: plain domains and `re:`
  regex rules. The regexes cover whole rotation spaces in one expression — a mirror born
  tomorrow inside the pattern is already blocked: `stake[0-9]{4}` (their numbered series),
  `roob?[0-9]{2,3}` + `roobet[0-9]{1,3}` (roobet chaos), `playglobal[0-9]+` (bc.game).
- Regex rules serve the Safari content blocker only; /etc/hosts cannot pattern-match, so the
  Mac carries the enumerated actives (the stake numbered ranges are pre-enumerated 1017-1095
  and 3000-3099 — blocking mirrors that do not exist yet).
- After every list edit: `python3 scripts/compile-blocklist.py` then rebuild. Regex logic is
  pinned by the case table in the git-less void — re-verify against stake1021.com /
  notstake1021.com / roobet72.com / playglobal16.com before trusting a new pattern.
- Vavada/1xbet mirrors are chaotic (random .buzz/.org hosts, no honest pattern) — the daily
  mirror feed backend is the only real answer; that backend is the product's moat, phase 2.

## Helplines are locale-aware (2026-12-14)

- HelpScreen branches on `Locale.preferredLanguages`: ru gets verified Russian rows first
  (Анонимные Игроки +7 495 789-21-84, СПб +7 960 266-99-37 — verified through the
  communities' own sites, December 2026), other locales get US/UK/international.
- Never invent a number. A row enters the app only with a verifiable source.


## Signing SOLVED — no web session needed (2026-12-14)

The whole signing mystery was one stupid thing: **the entitlements files were empty dicts**.
Nothing could propagate because nothing was declared. Once they carried the group and
family-controls keys, Xcode automatic signing did EVERYTHING itself — registered the App
Group, provisioned Family Controls development — because the bundle ids already existed with
the APP_GROUPS capability enabled (done earlier through the asc API key).

- `scripts/finish-signing.sh` and the `asc web auth login` dance are OBSOLETE. Do not run them.
- Device registration also goes through the API when Xcode refuses headlessly:
  `asc devices register --name X --udid U --platform IOS` (the device UDID comes from
  `xcodebuild -showdestinations`; `xcrun devicectl list devices` shows pairing state).
- Verified in the device build signature: `com.apple.developer.family-controls` = true and
  `com.apple.security.application-groups` = group.app.zerobet.shared, in the app and both
  extensions. iPhone 16 Pro "iPhoooo" registered, app installed and launched on it 2026-12-14.
- What still needs the distribution approval (already requested, id X7RU5MVFT9): TestFlight
  and App Store only. Everything on a developer device works today.


## The icon — the owner's decision, 2026-12-14

The face of the app is the hollow cherry under a prohibition slash: the slot machine's own
symbol, drawn as an x-ray (nothing fills — the brand) and struck through. Not the plain empty
square — the owner rejected it as too abstract («связанное с казино надо»). The slash is the
falling diagonal; over the cherry it crosses the stems cleanly, while the rising brand slash
of CrossedSquareMark fights them. Source PNG master: the generator lives in the session that
made it — redraw with PIL, JetBrains Mono not needed (pure bezier + ellipse work), stroke ~24px
at 1024, slash width 40. The catalog `Shared/Assets.xcassets` serves both platforms: iOS wears
the single universal 1024, macOS the ten classic slots.

## The Witness (2026-12-15)

The first thing in the product that leaves the device: a pseudonymous heartbeat for one chosen
person. Architecture facts that are not obvious from the code:
- Backend: Cloudflare Worker + D1, `witness/worker.js`, deployed at `0bet.mom` (custom domain)
  AND `zerobet-witness.egorfdrv.workers.dev` — the app tries both, remembers which answered.
  `/beat` POSTs, `/w/<token>` is the witness page, silence > 36h is the signal. Deploy with
  wrangler — it is logged in (OAuth, egorfdrv@gmail.com): `cd witness && npx --no-install wrangler deploy`,
  D1 queries via `npx --no-install wrangler d1 execute zerobet-witness --remote --command "SQL"`.
  Do NOT resurrect the gzip+base64-through-MCP dance — it was the pre-wrangler workaround.
  UTF-8 through any atob path double-encodes — keep everything in the repo file and deploy the file.
  Public SEO contract check after touching the worker landing/sitemap/privacy routes: `node witness/check-seo.mjs`.
- DeviceActivityMonitor extension (`WitnessPulse/`, bundle `app.zerobet.ios.pulse`) does the
  background beats — networking from this extension works (6MB memory budget, blocking POST
  with a semaphore). Schedules: 4 staggered 15-min windows at 7/13/19/1h, registered in
  `PulseSchedule.ensureRegistered()`.
- Facts are mirrored flat into the App Group by `WitnessStore.refreshFacts()` — the extension
  never computes beyond the day count. `witness.lastBeatAt` only moves on server-confirmed 200.
- The URLSession must be a static — a locally-created session is deallocated with its tasks.
- iOS Simulator DNS can be dead while the host resolves fine (inherited broken resolver):
  `-debug-probe` writes per-host verdicts into the group container for truth-telling.
- Debug flags: `-debug-witness` seeds the fixed test token `testtoken_abc123456789_XYZ`,
  `-debug-witnessopen` opens the witness screen straight away (over the lock).
- Entry point: the lock screen's SECOND KEY row. Copy hook: «Mom will know.» — the domain
  0bet.mom carries the joke, the screen plays it straight.

## Typography (the floor)

The type system lives in `Shared/DesignSystem/InkType.swift` — semantic scale T1-T8, use it.
Rules that must never be broken in this product, because the audience reads at night, tired,
in distress:
- nothing a person is meant to read is ever smaller than 13pt — the legibility floor
- sentences are always Medeo Sans; mono caps is texture for tags/numerals only, a few words max
- reading copy is WHITE; grey (0x8A, 5.6:1) is for genuine footnotes and structure only
- body 16pt with lineSpacing 5; hooks and punchlines 17pt; titles 28 semibold
- the mono-caps machine-voice statements stay (they are brand) but never below 11pt, white

## Localization marathon — hard-won facts (2026-12)
- 34 target languages registered in knownRegions: ar ca cs da de el en es fi fr he hi hr hu id it ja ko ms nb nl pl pt ro ru sk sl sv th tr uk vi zh-Hans zh-Hant.
- Pipeline: `python3 scripts/loc-templates.py <lang>` writes 10 wave templates (keys as comments) into build/loc/<lang>-w01..w10.py; fill VALS positionally, apply with `python3 scripts/loc-batch.py <lang> build/loc/<lang>-wNN.py`. Waves are contiguous chunks of the alphabetically sorted key list — identical across languages, so keys never need re-reading after the first time.
- NEVER write waves from memory of keys: invented keys shift positions silently (counts can still match). Always translate against the template comments or a verified key list.
- CRITICAL: long Devin sessions can degrade generation of NON-LATIN scripts (ja/zh/ko/th/ar/he/hi/el/uk — content characters silently drop out, leaving punctuation-only garbage). Latin scripts (incl. vi, tr, fi with diacritics) stay fine. Before writing any non-Latin wave, round-trip-test one sentence; if broken, do those languages in a fresh session.
- Missing translations fall back to English — safe to ship partial coverage; garbage entries are NOT safe (purge them).
- Helpline rows route by region not language; numbers must be verified from official sources, never invented.
