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

  if (row) {
    await env.DB.prepare(
      'UPDATE beats SET label=?, day=?, fc=?, safari=?, lock_until=?, pledged=?, relapsed_at=?, last_beat=?, beats=beats+1 WHERE token=?'
    ).bind(label, day, fc, safari, lockUntil, pledged, relapsedAt, now, t).run();
  } else {
    await env.DB.prepare(
      'INSERT INTO beats (token,label,day,fc,safari,lock_until,pledged,relapsed_at,last_beat,created,beats) VALUES (?,?,?,?,?,?,?,?,?,?,1)'
    ).bind(t, label, day, fc, safari, lockUntil, pledged, relapsedAt, now, now).run();
  }
  return json({ ok: true });
}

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
  .mom { margin-top: 34px; font-size: 11px; letter-spacing: .14em; text-transform: uppercase; color: #444; font-family: ui-monospace, monospace; }
</style></head><body>
<div class="logo"><svg width="52" height="52" viewBox="0 0 100 100" fill="none" stroke="#fff" stroke-linecap="round" aria-label="0bet">
  <circle cx="30" cy="70" r="15" stroke-width="7"/>
  <circle cx="67" cy="77" r="16" stroke-width="7"/>
  <path d="M 31 55 C 33 38 43 25 60 17" stroke-width="6" fill="none"/>
  <path d="M 66 61 C 64 45 62 30 60 17" stroke-width="6" fill="none"/>
  <line x1="13" y1="9" x2="91" y2="93" stroke-width="9"/>
</svg></div>
<div class="tag">0bet — ${c.title}</div>
<h1>${esc(label)}</h1>
<div class="daynum">${String(row.day).padStart(3, '0')}</div>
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
      const row = await env.DB.prepare('SELECT * FROM beats WHERE token = ?').bind(wMatch[1]).first();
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

    if (url.pathname === '/') {
      const lang = (request.headers.get('accept-language') || '').toLowerCase().startsWith('ru') ? 'ru' : 'en';
      const c = COPY[lang];
      const r = lang === 'ru' ? {
        h: 'Страница свидетеля одного человека, который не ставит.',
        p: 'Если вам дали ссылку — откройте её: там живой пульс. Если ссылки нет, здесь смотреть не на что: этот домен не продаёт, не собирает и не рассказывает. Он просто молча следит, чтобы мама знала.',
        f: '0bet — инструмент, который держит казино за стеной. бесплатно, без аккаунтов, без слежки.',
      } : {
        h: 'The witness page of one person who bets nothing.',
        p: 'If someone gave you a link, open it — a live pulse is there. Without the link there is nothing to see: this domain sells nothing, collects nothing, explains nothing. It quietly watches so that mom knows.',
        f: '0bet — the instrument that keeps casinos behind a wall. free, no accounts, no tracking.',
      };
      const html = `<!doctype html><html lang="${lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>0bet.mom</title><meta name="robots" content="noindex">
<style>:root{color-scheme:dark}*{margin:0;box-sizing:border-box;border-radius:0!important}body{background:#0a0a0a;color:#fff;font-family:-apple-system,'Helvetica Neue',sans-serif;padding:15vh 24px 48px;max-width:560px;margin:0 auto}.logo{margin-bottom:34px}h1{font-size:26px;font-weight:700;line-height:1.25;max-width:14em}p{font-size:15px;line-height:1.65;color:#8a8a8a;margin-top:20px;max-width:34em}.f{margin-top:56px;font-family:ui-monospace,monospace;font-size:11px;letter-spacing:.12em;text-transform:uppercase;color:#444}</style></head><body>
<div class="logo">${'<svg width="64" height="64" viewBox="0 0 100 100" fill="none" stroke="#fff" stroke-linecap="round"><circle cx="30" cy="70" r="15" stroke-width="7"/><circle cx="67" cy="77" r="16" stroke-width="7"/><path d="M 31 55 C 33 38 43 25 60 17" stroke-width="6" fill="none"/><path d="M 66 61 C 64 45 62 30 60 17" stroke-width="6" fill="none"/><line x1="13" y1="9" x2="91" y2="93" stroke-width="9"/></svg>'}</div>
<h1>${r.h}</h1><p>${r.p}</p><div class="f">${r.f}</div>
</body></html>`;
      return new Response(html, { headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=300' } });
    }
    return new Response('not found', { status: 404 });
  },
};
