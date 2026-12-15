// 0bet witness — the heartbeat endpoint and the witness page.
// One table, one capability token, no accounts: the link is the access.
// Deployed as a Cloudflare Worker with a D1 binding named DB.

const TOKEN_RE = /^[A-Za-z0-9_-]{22,48}$/;
const SILENCE_H = 36; // hours without a pulse that read as "the app is gone"

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'content-type': 'application/json', 'cache-control': 'no-store' },
  });
}

function esc(s) {
  return String(s).replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}

async function beat(request, env) {
  if (request.method !== 'POST') return json({ error: 'method' }, 405);
  let b;
  try { b = await request.json(); } catch { return json({ error: 'bad json' }, 400); }
  const t = String(b.t || '');
  if (t === DEMO_TOKEN) return json({ ok: true, demo: true });
  if (!TOKEN_RE.test(t)) return json({ error: 'bad token' }, 400);

  const now = Math.floor(Date.now() / 1000);
  const num = (v, lo, hi) => Math.max(lo, Math.min(hi, Math.floor(Number(v) || 0)));

  const row = await env.DB.prepare('SELECT last_beat, created, beats FROM beats WHERE token = ?').bind(t).first();
  if (row && now - row.last_beat < 120) return json({ ok: true, throttled: true });

  const label = String(b.label || '').slice(0, 40);
  const day = num(b.day, 0, 100000);
  const fc = b.fc ? 1 : 0;
  const safari = b.safari ? 1 : 0;
  const lockUntil = num(b.lock_until, 0, 4102444800);
  const pledged = b.pledged ? 1 : 0;
  const relapsedAt = num(b.relapsed_at, 0, 4102444800);
  const armed = num(b.armed, 0, 99);

  if (row) {
    await env.DB.prepare(
      'UPDATE beats SET label=?, day=?, fc=?, safari=?, lock_until=?, pledged=?, relapsed_at=?, armed=?, last_beat=?, beats=beats+1 WHERE token=?'
    ).bind(label, day, fc, safari, lockUntil, pledged, relapsedAt, armed, now, t).run();
  } else {
    await env.DB.prepare(
      'INSERT INTO beats (token,label,day,fc,safari,lock_until,pledged,relapsed_at,armed,last_beat,created,beats) VALUES (?,?,?,?,?,?,?,?,?,?,?,1)'
    ).bind(t, label, day, fc, safari, lockUntil, pledged, relapsedAt, armed, now, now).run();
  }
  return json({ ok: true });
}


// ---------- the landing: the face of the project on the open web ----------
// Strict monochrome, square corners, the machine x-rayed — the app's design language
// translated to HTML. EN/RU by Accept-Language, like the witness pages.
// SEO here is not keyword stuffing: the honest copy simply uses the words
// a person types at night when they search for a way out.

const OG_PNG_B64 = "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";

const CHERRY_SVG = '<svg width="76" height="76" viewBox="0 0 100 100" fill="none" stroke="#fff" stroke-linecap="round" aria-label="0bet" role="img">' +
  '<circle class="d1" cx="30" cy="70" r="15" stroke-width="7"/>' +
  '<circle class="d1" cx="67" cy="77" r="16" stroke-width="7"/>' +
  '<path class="d2" d="M 31 55 C 33 38 43 25 60 17" stroke-width="6" fill="none"/>' +
  '<path class="d2" d="M 66 61 C 64 45 62 30 60 17" stroke-width="6" fill="none"/>' +
  '<line class="d3" x1="13" y1="9" x2="91" y2="93" stroke-width="9"/></svg>';

const LAND = {
  en: {
    title: '0bet — zero bets a day. The anti-gambling instrument for iPhone.',
    desc: 'Block casinos on your iPhone with Apple\'s own Screen Time, a 72-hour lock, and one chosen person who sees your pulse. Free, open source, no accounts. Mom will know.',
    over: 'THE ANTI-GAMBLING INSTRUMENT',
    h1: 'Zero bets a day.',
    sub: '0bet blocks casinos on your iPhone with Apple\'s own Screen Time, locks the decision for 72 hours, and — if you want — quietly shows one person you trust whether your protection is still alive.',
    sections: [
      ['01 · THE SHIELD', 'The machine stops opening.',
       'Casino apps and gambling sites are blocked by Apple\'s own Screen Time and a Safari content shield — the same system parents trust, turned by your one decision. 0bet cannot switch it off for you. That is the strongest thing about it.'],
      ['02 · THE LOCK', '72 hours against the impulse.',
       'Weakening the protection takes a waiting period, not a tap. The urge peaks in minutes; the lock holds for days. You can always ask — the answer just arrives later, when you no longer need it.'],
      ['03 · THE WITNESS', 'Mom will know.',
       'One link, one person you choose. No app for them, no account — a quiet page shows your clean day, your shields, your last pulse. If the protection dies, the pulse falls silent, and silence is the message. That is the moment they promised to care about.'],
      ['04 · THE LAB', 'The machine, x-rayed.',
       'The slot machine\'s real math runs on your device: the turnover trap, three nights at the reels, the provably-fair shell game. Not warnings — the actual numbers, spinning in front of you.'],
      ['05 · THE HONESTY', 'What we cannot block.',
       'Another phone. A VPN we have never heard of. A factory reset. Your own 72 hours. No app can block these — whoever promises more is lying. 0bet is a wall with an honest door, and the door has a witness.'],
      ['06 · PRIVACY', 'Nothing leaves the device. Almost.',
       'No accounts, no analytics, no ads. The count, the money, the urge — everything lives on your phone. The one exception is the witness pulse, and only if you switch it on: a pseudonymous heartbeat — the day count and the state of the shields. Never your name, never your apps.'],
    ],
    witnessLink: 'see a live witness page',
    ossH: 'Open source.',
    ossP: 'Every line is readable: the blocking lists, the lab math, the witness worker. Audit it, fork it, or just check that we do what this page says.',
    ossBtn: 'GITHUB.COM/EGORFEDOROV/0BET',
    footer: '0bet.mom — because mom should know.',
    fine: 'free · open source · no accounts · no tracking',
  },
  ru: {
    title: '0bet — ни одной ставки. Инструмент против казино для iPhone.',
    desc: 'Блокировка казино и ставок на айфоне штатным Экранным временем Apple, замок на 72 часа и один близкий человек, который видит твой пульс. Бесплатно, open source, без аккаунтов. Мама будет знать.',
    over: 'ИНСТРУМЕНТ ПРОТИВ АЗАРТА',
    h1: 'Ни одной ставки в день.',
    sub: '0bet закрывает казино на твоём айфоне штатным Экранным временем Apple, замораживает решение на 72 часа и — если захочешь — тихо показывает одному близкому человеку, жива ли твоя защита.',
    sections: [
      ['01 · ЩИТ', 'Машина перестаёт открываться.',
       'Казино-приложения и сайты блокируются Экранным временем Apple и щитом в Safari — та же система, которой родители доверяют детей, повёрнутая твоим одним решением. 0bet не может выключить её за тебя. Это самое сильное в ней место.'],
      ['02 · ЗАМОК', '72 часа против импульса.',
       'Ослабить защиту — это ожидание, а не один тап. Тяга пиковая в минутах; замок держит днями. Попросить можно всегда — просто ответ приходит позже, когда он уже не нужен.'],
      ['03 · СВИДЕТЕЛЬ', 'Мама будет знать.',
       'Одна ссылка, один человек по твоему выбору. Ему не нужно ни приложения, ни аккаунта — тихая страница показывает твой чистый день, твои щиты, твой последний пульс. Если защита умрёт, пульс замолчит, и молчание — это и есть сообщение. Это тот момент, о котором он обещал заботиться.'],
      ['04 · ЛАБОРАТОРИЯ', 'Машина под рентгеном.',
       'Настоящая математика слот-машины считается на твоём устройстве: ловушка оборота, три ночи у барабанов, честная-честная игра. Не предупреждения — сами числа, крутящиеся перед тобой.'],
      ['05 · ЧЕСТНОСТЬ', 'Что мы не можем заблокировать.',
       'Другой телефон. VPN, о котором мы не знаем. Полный сброс. Твои собственные 72 часа. Ни одно приложение не может это — кто обещает больше, врёт. 0bet — это стена с честной дверью, а у двери есть свидетель.'],
      ['06 · ПРИВАТНОСТЬ', 'Ничего не покидает устройство. Почти.',
       'Без аккаунтов, без аналитики, без рекламы. Счёт, деньги, тяга — всё живёт на твоём телефоне. Единственное исключение — пульс свидетеля, и только если ты сам его включил: псевдонимное сердцебиение — число дня и состояние щитов. Никогда имя, никогда список приложений.'],
    ],
    witnessLink: 'посмотреть живую страницу свидетеля',
    ossH: 'Открытый код.',
    ossP: 'Каждая строка читается: списки блокировки, математика лаборатории, воркер свидетеля. Проверяй, форкай или просто убедись, что мы делаем то, что здесь написано.',
    ossBtn: 'GITHUB.COM/EGORFEDOROV/0BET',
    footer: '0bet.mom — потому что мама должна знать.',
    fine: 'бесплатно · открытый код · без аккаунтов · без слежки',
  },
};

function landing(lang) {
  const c = LAND[lang];
  const sections = c.sections.map(([cap, h, p], i) => {
    const extra = i === 2
      ? '<a class="wl" href="/w/' + DEMO_TOKEN + '>' + c.witnessLink + ' →</a>'
      : '';
    return '<section><div class="cap">' + cap + '</div><h2>' + h + '</h2><p>' + p + '</p>' + extra + '</section>';
  }).join('\n');
  const jsonld = JSON.stringify({
    '@context': 'https://schema.org', '@type': 'MobileApplication',
    name: '0bet', operatingSystem: 'iOS', applicationCategory: 'HealthApplication',
    offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' },
    description: c.desc, url: 'https://0bet.mom/',
  });
  return `<!doctype html><html lang="${lang}"><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${c.title}</title>
<meta name="description" content="${c.desc}">
<meta property="og:type" content="website">
<meta property="og:url" content="https://0bet.mom/">
<meta property="og:title" content="${c.title}">
<meta property="og:description" content="${c.desc}">
<meta property="og:image" content="https://0bet.mom/og.png">
<meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="data:image/svg+xml,${encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect width="100" height="100" fill="#000"/><g fill="none" stroke="#fff" stroke-linecap="round"><circle cx="30" cy="70" r="15" stroke-width="7"/><circle cx="67" cy="77" r="16" stroke-width="7"/><path d="M 31 55 C 33 38 43 25 60 17" stroke-width="6"/><path d="M 66 61 C 64 45 62 30 60 17" stroke-width="6"/><line x1="13" y1="9" x2="91" y2="93" stroke-width="9"/></g></svg>')}">
<link rel="canonical" href="https://0bet.mom/">
<script type="application/ld+json">${jsonld}</script>
<style>
:root { color-scheme: dark; }
* { margin: 0; box-sizing: border-box; border-radius: 0 !important; }
body { background: #000; color: #fff; font-family: -apple-system, 'Helvetica Neue', sans-serif; }
.wrap { max-width: 640px; margin: 0 auto; padding: 64px 24px 72px; }
.cap { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .14em; color: #555; }
.over { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .18em; color: #8a8a8a; margin-top: 34px; }
h1 { font-size: 44px; font-weight: 700; letter-spacing: -0.02em; margin-top: 12px; }
.sub { font-size: 17px; line-height: 1.6; color: #c9c9c9; margin-top: 18px; max-width: 33em; }
section { border-top: 1px solid #1f1f1f; margin-top: 46px; padding-top: 30px; }
h2 { font-size: 24px; font-weight: 700; margin-top: 10px; }
section p { font-size: 15.5px; line-height: 1.65; color: #8a8a8a; margin-top: 12px; max-width: 36em; }
.wl { display: inline-block; margin-top: 14px; font-family: ui-monospace, monospace; font-size: 12px; letter-spacing: .1em; color: #fff; text-decoration: none; border: 1px solid #3a3a3a; padding: 10px 14px; }
.wl:hover { background: #fff; color: #000; }
.oss { border: 1px solid #3a3a3a; margin-top: 52px; padding: 26px 22px; }
.oss h2 { margin-top: 0; }
.oss p { font-size: 15.5px; line-height: 1.65; color: #8a8a8a; margin-top: 12px; }
.gh { display: block; margin-top: 18px; background: #fff; color: #000; font-family: ui-monospace, monospace; font-size: 13px; font-weight: 700; letter-spacing: .1em; text-decoration: none; text-align: center; padding: 15px 12px; }
footer { margin-top: 64px; }
footer .f1 { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .14em; color: #555; }
footer .f2 { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .1em; color: #333; margin-top: 8px; }
/* the cherry assembles, then the slash strikes — the same second as the app's launch */
.d1, .d2 { stroke-dasharray: 130; animation: drawin 0.9s ease-out; }
.d2 { animation-delay: 0.15s; animation-fill-mode: backwards; }
.d3 { stroke-dasharray: 115; animation: drawin 0.28s ease-in 1.05s backwards; }
@keyframes drawin { from { stroke-dashoffset: 130; } to { stroke-dashoffset: 0; } }
@media (prefers-reduced-motion: reduce) { .d1, .d2, .d3 { animation: none; } }
</style></head><body><div class="wrap">
${CHERRY_SVG}
<div class="over">${c.over}</div>
<h1>${c.h1}</h1>
<p class="sub">${c.sub}</p>
${sections}
<div class="oss"><h2>${c.ossH}</h2><p>${c.ossP}</p><a class="gh" href="https://github.com/egorfedorov/0bet" rel="noopener">${c.ossBtn}</a></div>
<footer><div class="f1">${c.footer}</div><div class="f2">${c.fine}</div></footer>
</div></body></html>`;
}


// The demo witness page: synthetic, always live, never written, honest about what it is.
// It exists so the landing can show the product without exposing anyone's real channel.
const DEMO_TOKEN = 'demo-witness-page-0bet-example';

const COPY = {
  en: {
    title: 'a witness page',
    someone: 'someone who bets nothing',
    day: 'DAY',
    clean: 'days without a bet',
    shields: 'SHIELDS',
    on: 'ON', off: 'OFF',
    layerApps: 'casino apps', layerWeb: 'web shield', layerLock: '72h lock',
    pulse: 'last pulse',
    minAgo: 'min ago', hoursAgo: 'h ago', daysAgo: 'd ago', justNow: 'just now',
    silent: 'SILENT',
    silentNote: 'No pulse for over ' + SILENCE_H + ' hours. The most likely reading: the app was deleted or the protection switched off. Worth a conversation, not an accusation.',
    alive: 'the pulse is alive',
    aliveNote: 'This page updates itself. Silence here is information too — see below.',
    what: 'What is this? Someone you know uses 0bet — an instrument that keeps casinos behind a wall. They chose you as their witness: no account, no app needed, this link is the only copy. If the pulse goes silent, the protection is probably gone — that is the moment they asked you to care about.',
    relapsed: 'last relapse',
    never: 'never recorded',
    pledged: 'pledged today',
    lockOn: 'sealed until',
    momline: '0bet.mom — because mom should know.',
  },
  ru: {
    title: 'страница свидетеля',
    someone: 'человек, который не ставит',
    day: 'ДЕНЬ',
    clean: 'дней без ставки',
    shields: 'ЩИТЫ',
    on: 'ВКЛ', off: 'ВЫКЛ',
    layerApps: 'приложения казино', layerWeb: 'веб-щит', layerLock: 'замок 72ч',
    pulse: 'последний пульс',
    minAgo: 'мин назад', hoursAgo: 'ч назад', daysAgo: 'дн назад', justNow: 'только что',
    silent: 'МОЛЧИТ',
    silentNote: 'Пульса нет больше ' + SILENCE_H + ' часов. Самое вероятное чтение: приложение удалено или защита отключена. Это повод для разговора, не для обвинения.',
    alive: 'пульс живой',
    aliveNote: 'Страница обновляется сама. Молчание здесь — тоже информация, см. ниже.',
    what: 'Что это? Ваш знакомый пользуется 0bet — инструментом, который держит казино за стеной. Он выбрал вас свидетелем: без аккаунта, без приложения, эта ссылка — единственная копия. Если пульс замолчит — защита, вероятно, снята. Это тот момент, о котором он просил вас помнить.',
    relapsed: 'последний срыв',
    never: 'не зафиксирован',
    pledged: 'обет дан сегодня',
    lockOn: 'запечатан до',
    momline: '0bet.mom — потому что мама должна знать.',
  },
};

function ago(ts, now, c) {
  const d = now - ts;
  if (d < 90) return c.justNow;
  if (d < 5400) return Math.round(d / 60) + ' ' + c.minAgo;
  if (d < 172800) return Math.round(d / 3600) + ' ' + c.hoursAgo;
  return Math.round(d / 86400) + ' ' + c.daysAgo;
}

function fmtDate(ts, lang) {
  const d = new Date(ts * 1000);
  return d.toLocaleDateString(lang === 'ru' ? 'ru-RU' : 'en-GB', { day: 'numeric', month: 'short' });
}

function page(row, token, lang) {
  const c = COPY[lang] || COPY.en;
  const now = Math.floor(Date.now() / 1000);
  const silent = now - row.last_beat > SILENCE_H * 3600;
  const label = row.label || c.someone;
  const dot = on => `<span class="dot ${on ? 'on' : 'off'}"></span>`;
  const shieldRow = (name, on) => `<div class="srow">${dot(on)}<span class="sname">${name}</span><span class="sstate ${on ? 'on' : ''}">${on ? c.on : c.off}</span></div>`;
  const lockLine = row.lock_until > now ? `<div class="lockline">◻ ${c.lockOn} ${fmtDate(row.lock_until, lang)}</div>` : '';
  const stateBlock = silent
    ? `<div class="verdict silent">${c.silent}</div><p class="note">${c.silentNote}</p>`
    : `<div class="verdict">${c.alive}</div><p class="note dim">${c.aliveNote}</p>`;

  return `<!doctype html><html lang="${lang}"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="robots" content="noindex,nofollow">
<title>0bet — ${esc(label)}</title>
<style>
  :root { color-scheme: dark; }
  * { margin: 0; box-sizing: border-box; border-radius: 0 !important; }
  body { background: #0a0a0a; color: #fff; font-family: -apple-system, 'Helvetica Neue', sans-serif; padding: 32px 22px 48px; max-width: 560px; margin: 0 auto; }
  .logo { margin-bottom: 26px; }
  .tag { font-size: 11px; letter-spacing: .18em; text-transform: uppercase; color: #8a8a8a; margin-bottom: 4px; }
  h1 { font-size: 15px; font-weight: 600; margin-bottom: 28px; }
  .daynum { font-size: 96px; font-weight: 700; letter-spacing: -0.02em; line-height: 1; font-variant-numeric: tabular-nums; }
  .daycap { font-size: 13px; color: #8a8a8a; margin: 6px 0 30px; }
  .sec { font-size: 11px; letter-spacing: .18em; color: #8a8a8a; margin: 26px 0 12px; text-transform: uppercase; }
  .srow { display: flex; align-items: center; gap: 10px; padding: 9px 0; border-top: 1px solid #1f1f1f; }
  .dot { width: 9px; height: 9px; display: block; }
  .dot.on { background: #fff; }
  .dot.off { background: none; border: 1.5px solid #444; }
  .sname { flex: 1; font-size: 14px; }
  .sstate { font-size: 11px; letter-spacing: .12em; color: #555; font-family: ui-monospace, monospace; }
  .sstate.on { color: #fff; }
  .lockline { font-family: ui-monospace, monospace; font-size: 12px; color: #8a8a8a; padding-top: 10px; }
  .pulse { display: flex; justify-content: space-between; align-items: baseline; border-top: 1px solid #1f1f1f; padding-top: 14px; }
  .pulse .t { font-family: ui-monospace, monospace; font-size: 13px; }
  .verdict { font-size: 30px; font-weight: 700; letter-spacing: .02em; margin-top: 34px; }
  .verdict.silent { color: #fff; background: #161616; border: 1px solid #fff; display: inline-block; padding: 4px 12px; }
  .note { font-size: 14px; line-height: 1.55; color: #c9c9c9; margin-top: 12px; }
  .note.dim { color: #8a8a8a; }
  .what { margin-top: 44px; font-size: 13px; line-height: 1.6; color: #8a8a8a; border-top: 1px solid #1f1f1f; padding-top: 18px; }
  .meta { font-family: ui-monospace, monospace; font-size: 11px; color: #555; margin-top: 8px; }
  .demoribbon { font-family: ui-monospace, monospace; font-size: 10px; letter-spacing: .14em; color: #555; border: 1px solid #2a2a2a; display: inline-block; padding: 5px 9px; margin-top: 10px; }
  .mom { margin-top: 34px; font-size: 11px; letter-spacing: .14em; text-transform: uppercase; color: #444; font-family: ui-monospace, monospace; }
</style></head><body>
<div class="logo"><svg width="52" height="52" viewBox="0 0 100 100" fill="none" stroke="#fff" stroke-linecap="round" aria-label="0bet">
  <circle cx="30" cy="70" r="15" stroke-width="7"/>
  <circle cx="67" cy="77" r="16" stroke-width="7"/>
  <path d="M 31 55 C 33 38 43 25 60 17" stroke-width="6" fill="none"/>
  <path d="M 66 61 C 64 45 62 30 60 17" stroke-width="6" fill="none"/>
  <line x1="13" y1="9" x2="91" y2="93" stroke-width="9"/>
</svg></div>
<div class="tag">0bet — ${c.title}</div>\n${row.demo ? `<div class="demoribbon">${lang === 'ru' ? 'ДЕМО — ТАК ВЫГЛЯДИТ ЖИВАЯ СТРАНИЦА' : 'DEMO — THIS IS WHAT A LIVE PAGE LOOKS LIKE'}</div>` : ''}
<h1>${esc(label)}</h1>
<div class="daynum">${String(row.day)}</div>
<div class="daycap">${c.day} — ${c.clean}</div>
<div class="sec">${c.shields}</div>
${shieldRow(c.layerApps, row.fc)}
${shieldRow(c.layerWeb, row.safari)}
${shieldRow(c.layerLock, row.lock_until > now)}
${lockLine}
<div class="sec">${c.pulse}</div>
<div class="pulse"><span class="t">${ago(row.last_beat, now, c)}</span><span class="meta">${c.relapsed}: ${row.relapsed_at ? fmtDate(row.relapsed_at, lang) : c.never}</span></div>
${stateBlock}
<p class="what">${c.what}</p>
<p class="mom">${c.momline}</p>
<script>setTimeout(() => location.reload(), 120000);</script>
</body></html>`;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);

    if (url.pathname === '/beat') return beat(request, env);

    const apiMatch = url.pathname.match(/^\/api\/([A-Za-z0-9_-]{22,48})$/);
    if (apiMatch) {
      const row = await env.DB.prepare('SELECT * FROM beats WHERE token = ?').bind(apiMatch[1]).first();
      if (!row) return json({ error: 'unknown' }, 404);
      return json({ ...row, token: undefined });
    }

    const wMatch = url.pathname.match(/^\/w\/([A-Za-z0-9_-]{22,48})$/);
    if (wMatch) {
      const nowSec = Math.floor(Date.now() / 1000);
      const row = wMatch[1] === DEMO_TOKEN
        ? { token: DEMO_TOKEN, label: 'demo', day: 47, fc: 1, safari: 1, lock_until: 1, pledged: 1,
            relapsed_at: 0, armed: 4, last_beat: nowSec - 420, created: nowSec - 47 * 86400, beats: 312, demo: 1 }
        : await env.DB.prepare('SELECT * FROM beats WHERE token = ?').bind(wMatch[1]).first();
      const lang = (request.headers.get('accept-language') || '').toLowerCase().startsWith('ru') ? 'ru' : 'en';
      if (!row) {
        const c = COPY[lang];
        return new Response(`<!doctype html><meta charset="utf-8"><body style="background:#0a0a0a;color:#fff;font-family:sans-serif;padding:40px">this witness link is unknown — the channel may have been reset.</body>`, {
          status: 404, headers: { 'content-type': 'text/html; charset=utf-8' },
        });
      }
      return new Response(page(row, wMatch[1], lang), {
        headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'no-store', 'x-robots-tag': 'noindex' },
      });
    }

    if (url.pathname === '/og.png') {
      const bin = atob(OG_PNG_B64);
      const bytes = new Uint8Array(bin.length);
      for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
      return new Response(bytes, { headers: { 'content-type': 'image/png', 'cache-control': 'public, max-age=86400' } });
    }

    if (url.pathname === '/robots.txt') {
      return new Response('User-agent: *\nAllow: /\nDisallow: /w/\nDisallow: /api/\nSitemap: https://0bet.mom/sitemap.xml\n', {
        headers: { 'content-type': 'text/plain; charset=utf-8' } });
    }

    if (url.pathname === '/sitemap.xml') {
      return new Response('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"><url><loc>https://0bet.mom/</loc><changefreq>weekly</changefreq></url></urlset>', {
        headers: { 'content-type': 'application/xml; charset=utf-8' } });
    }

    if (url.pathname === '/') {
      const lang = (request.headers.get('accept-language') || '').toLowerCase().startsWith('ru') ? 'ru' : 'en';
      return new Response(landing(lang), {
        headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=300', 'vary': 'Accept-Language' },
      });
    }

    return new Response('not found', { status: 404 });
  },
};
