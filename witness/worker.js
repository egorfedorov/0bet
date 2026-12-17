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

const OG_PNG_B64 = "iVBORw0KGgoAAAANSUhEUgAABLAAAAJ2BAMAAAC9bmZvAAAAGFBMVEX////8/Pzc3NyOjo4xMTEKCgoDAwMAAABXa+xBAAApTElEQVR42u2dW3Nj15Xf1wLbEXuqybM3KFVKdsrEhTMux6mQTUAzlZqpktVsv82LrcwXSb5PPsBImsy7mrRVlRelAZCcxJVUhbjQE0/skht7H9AZsR0TOw8H534FCYBonP//Rc0LDimcH/97nbXXXov/hiBo8argLYAAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCCABYEASwIYEEAC4IAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCCABYEASwIYEEAC4IAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCCABYEASwIYEEAC4IAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBDAgiCABQEsCGBBEMCCABYEsCAIYEEACwJYEASwIIAFASwIAlgQwIIAFgQBLAhgQQALggAWBLAggAVBAAsCWBDAgiCABa2ZntzzdY0N+f8fAAE4FgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCCABYEASwIYEEAC4IAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsitOMuLk0k8LZCi3Ys8+zMwrsKLRws+7R/rfG2QpVFG9blbg+WBS06xrK/tuzJtUCUBcdatGFpA8uCFu1Y9teWJlgWtGDHMs8uNREsC1qwY9lfW5oIlgUt1rEcw4JlQQt2rJlhwbKgxTrWzLBWbFlIx266Y41fW+5NXp1lGRvWuPGO5XvHyixL8e4ZbuKGg1U9tv1wayU7hkbLN6fnBndxs8EyzX2xUssyvNt91dvFTVxHbf3ofq+T8U+xbV14H7xV36PtZXN1d/bL30j9bPsBP0gBgfWPsayVWpbiq897tlAWHgs3HSyerC7KMkpenY6E0aTHeC7c9L3C1VmWsWWnawtNRDyYwrM2HKyVWZbinc7ptXGubyZCAa0NDt6J6D35a7r1/GtyxMv5pbXsn/bYeEmH28Y2gveNBms1D4ZKdn45kt/6Hw9v7Q8B1kbXvK8iytLydXckAkRI0znFndxssFYQZWnRObNDW8+KJCH9vuHHv5ZtWUZbr7tsYsE87uSGg7Vsy7Ktzpkdt6c6yNr03g1LtSyjdzpnMsqVIFFFvmHTwVqmZRl75/RMqng0z0i+b363meVZluGd0/M4V9RQGpXQmw/W0izL8N3puYhzJbhVx+EN2ugEKREtLf1uuP/qf4oETG/VnzQbhATpxjdeW45lGb7qjETytfoj3MgydPRbSpRlX3WvU7giKfFQWAawlmFZeqfrVjME0gwFFmZog3qQLtyyjN45vY5chqXtgXyIh8JSgLVoyzJsnZ5HSpDZ2C/cxwKk3cvSNXmxlmXsu1fnkfhKmurxUXxNhDYbrMVaFu983otypZrtk+5sb8eq2riRJenzvkjL0nefjyKPfUIdtJ8PtUDsXjawFmhZynp1Hcm3C7v96b6ewSYJ7RtKNJlicZYlO5fhuJ2F3ToxbO06n+WGxE5hecBalGUZ0zmLcGXZrRPFRMbWRERjLfdxH8szS2cxlmXsfldGuJq0T5Qk8qqRxyPcxhKBtRjLsncidTJsJq0XShIRDb1MKW5jmaZ/LcKy9M6rwTDMVaX9QksiInvsZhv2kCAtE1gLsCy1e3oZSbdv/eQTN8vgZRtq2IIu1bzCB1uWlt1zK8LVy0OPJ+0CjIfCcoH1UMsyu52zUMKdzdbLQzdpZXZslyw8FJZswurDLMvYvVMOc7Xnc4V2ySUG62GWZT87DR1MZbPVDnLl9QTBQ2HpZkI/xLLUzhdhrqytkF951epiD1vQZQPrAZZl5Ol1mKtJmCtbGRTNlHaK/b0ty3An9EDI1qR1GN5sVtGsA1QesO5tWXx1GnwgZDNpv4gUMbjPhFULZJUOrPtalv5jN/RAaG21Pok4k8NdpS7sGu5i+cC6p2XtBgIsJhKTly8iXJk7WztNbuu4iSUE616WZXT30gTKr3jSOoxFUs5ZMDMe4h6WEqz7WJb97MwHkKlmjl/EikR5YGZRPWMLuoxg3cOyzO5ZoATLWJWDk/iTn3ZQq1garbHKCdbclmW4e65CD4RNFX/uE7OnwmoD97CcYM1tWfbvekGOrJvmYcKmzXQgiIimQ+RHywrWnJald07twLeIycukPkjGzK5jRiiaKSlY81mW2X0V3Mphu32YSSKjaKa0YM1lWXbv0goN1/wk+dSgcavdUdtQWrDmsSyz0w0e9qrutZK3Ap3CB6NYINtQXrDmsCw7FGBJ3d5PjqD0uUVElYZRiLDKC1ZxyzLPLoIBlmocpvkRO5mJdgtprBKDVdSyjH1qBZe7g09Ta/iUJiLTH3ANllVesIpalv3sUgdf1EqrtTI7zhahHHc0HKvEYBWzLLPzheVXhcqbg/10N9Kz4Ux76BJZZrCKWRa/8oirEqv2IWfs++CoDsAqallXXgqL7Zp18OP8QxJSII1VbrCKWNbYT2EZJSatjGJ2e0BEVBFKIY1VcrDyLcvsBj65u/XRvsgcW0hEYq9VF1gLyw1WvmWFUg10/XH+Qjge6IMGYveSg5VnWWYnkGoQk+PsxqJjJ9HVP0X0Xnaw8izLPnO/Wqmx3X4usqvinY1oSSiaKT1YOZb1rKe8wgWr9YnOrq2ZpUU1imYAVqZlmemplzgwv7o5yTnebDDsBGAVsiy7f6n8PcJ2Ts0Cu3PArCYaggCsDMsKfWTtfVw47YkIC2BlWVbwA5608mxIn2MGNMAqYFlhw2oW3lfGfg7AyrasoGHdHOfHTbNT0AotjNZWT1b606zdfa9+yli9n7pLW88vdLd+UMu/jvPd9ZXFWGZotGIhJTxyPcFi+/g/+5Y1uXbSm2bHO/HFNPm4sA0NGnI1vbHG/dEs3d+MbSG9HhER0Z8egaXHWwpToqzALuG+dVBgSNxs7hcNLlbBlbk6HXlrtv9PaJ3ASoqyzM41+Y1q60Umgrnr6UpWpv554INpB2St4VKYHGUp7a6E9kXrkIt0KJ1xKFcwA/PqPPyzu0vcnvzSeWs++DEcawGWZXf9XINpFUils9cweQW//fQ8+okz2NEaghWPssyOn2uw2kWicT3QK0u8m27sU3dYDNcRrJhl2V1/l/DmE55nJ4eXD1bSlM0usFlDsGKWtTv0PrQOipXtra64zwySVscLcLOGYEUsazT2VkKefDyXBa3gmXCauOwNwM3aPRXGHgzP/5+Xdbc+mIsroSpLP1+fjNAdtpLW0LFiluUtbDcvilVXzfKj8rhulr0SpsTp6AG+jmBFoizfgdpFn/IcwxvqpQfvUz+a46oAWOu9FEZ2DL3PVgrWrxs3Pzr4YOnPhN7f37EUNB6fe8BhLVxDsMJRlvfZSa1gBbtbmCyqy068uythpVUjomqVe+5vALDWcCkMR1keba2i9etmVYXJXojVqjn/bdQixEFrBVYoypo718CjVR3RcQnecnniFoXHu0LrBVaCZVnNomlPPZ7dcL3sbIML1rH/dtWiCzi0TmAlWVajsAHNAhxms5rY3aWJiGhW1TMFOesJVsyy+Gb+1nxcW/17VA0/P0BrBlbMskTh0J1W17lIh1zKeb/wOLjG6YZoLouIJz8uuhKaqZuq4BWBJRKwTs43jJXSUlbT4DNKleZMxmOBFcplEVkf6OJv9myaofXBijo3CCp29toMekSkZlmvOc5kvI5kL775LPDBO3pM47GWwmiUVTx0Z8+pHuV3zwCr38usi++X6kzGo4EVibIGhQ/Nm+lgxcGWKFASJojenPtlpwm/2VUv8MG0OwJY6zXgnkjzaoP3ohtNAXCmvdiX34Rr56ddDbCWZ1k074B7IrKHZjVVyXPqTZCUN6O8IxgJ7AGsBUnZdB/LMrNEkr1WbJmwI0Wx6cdBHAGsJWlX030sy/m9G9KsFVhTnfXhXUKZfA9gLSnIGhq6j2U5KSRuvlyrtmuDaBuR3BLnzT5G9ohg6aGg+1hWlYho2u+qdWpsGytiHuaf6+kBrKXcip2wRRW1LEtpIiJp1uoQVmzz8C4UyxdZPQmZ96VEJYF+WdkaCk1EitdqXyRe7jA6ileicqMujRoMXZc7gmMtXnZ06StmWWbK2jlTuFZ/78rhJvnAhXs6kVvHkrjael6C84lP1icqKWpZenYj1+qhUBNVjutkVH8UK+b37Kzp1Elwc6hD31JpzP4xdj4f2sUWAGs+rnavo3V6Xou/AmoYtcdrBValVSPiqnC31qcx86q49Td8fDZzshoREbW8NkbOf7ZaWAofICvOWpEHw1lj2+pH31/p30H/1Wn2acJmbXZQLB7Oz/7lG1F18+fDPhpYdp9iZyKKRVk1IqJ+b1BZ5W256qlx5sZxxQ3Eq7UoNe6i7xcM8tHGH3x9PMfy3lQj5rEsezgkIpJWf5W/7N1FZJuZErNrRERcj4EVL52XG38m48mjJ37E3mCuKGs8ewpb6Tb0ILcZSD2OWAQsTiidh2MtnCvLqx892J/PssQjnGcY5Z1T5RpFl/ZR5KEwCBYDrGVpym5ZljVfXZb3jL7CGZguxLrI++haqck4k0Ebf9jnscDigZoFG1xrzmdZsws8xgxMda+K04QzGQGDA1gL/sENIiKpSNL9SklXuYyYApX490ppwrEWfqsU1YiIj60qW/NYlniMe8H3aVtpcGD1McAaDEZENLabUt+v+v0x8u5yFYd9ANZDuDLXDhj9UU2QdZ8oa5VguSFRrRAoojTr3To6lrs1o625DuyYO1s/3mlCnK+nd6Aei4gNkRSUOscwM95d6U1uXhARbT3oZ75+DcdaQb27Y1tSSL7fGUNrpcUNlSMi4mMY0bqDpccWEVUbSlVyBtynPmuttkXVwbGstmrgZe2XQocnbk+/o0Xq6NUMxxMrfirkZhOwvAvBuyIiGvfV3qzdY3HLErOGQBK9zwBWwrgS5z/903k7OQwVEXGriXgHYKUnDTTL/axp0UlbhMeCyAxpb+lzdKB3cSnUscEUxSzLOFMGxp7VQQArmDWfGZVVZ5rLsuyu0/9Hin3cPICVsKMz+1dVz2lZs5aSGqE70g0FC5sKpt9NaJD9O6SPanCspS+Fzhz6cPfgedLvlUYdpgCwUgYOklKh0wnFc1lMUjBuHsCKL4WCiPi40ZjbsrTTwKF7jnE2ACuNDy0l3dOyytCDH2DNLTERRGQG3W6oCq54lGW0vbIqLDNv8bouW7XoGsVYswckWQ2PZsq1LLPjPjia1SdzSw/LO+BYg9lEGnvu3u/2wsvPH05Zcv6EAdYj5BtE8ptfOMoyzI/Dks4/IKbLdtRrnQ5TPHhcxSrWIhEnwuj8H58SY40A1iPylWdZxs1j6dWBNShwKH4a/xaOXMbci2TCls782qtx5hzD1FJSQ+rPtHgM/MfhpTzQ+LIW/fZa5I93msCnfPRD3hsFlpk65Vjj6dbcO4ZCEVHVrCSPVaVQR0civ+tj7HuHtQh7sSh+GvhTuHtFRERbP9tYsCpr1Rw9N8qa9RJRq7ErjnX69/ofU8pg8sBMChG9TKB/3zBzKdyEJjSVR+0/aqo8Z5RVbTllN71VguUNJzHd1GSHN3xiPIqBFYvV3OaRKbY7HQGse+o63fSzLUvP7o4UKzxZT273Ua/Xdi3+zX0dHhcXGEs+++7peXQEnUx51O1rxFgPOkyROy06FmVN1SrDkNrIHVtppKDx+JxSYncimp4e14nGHhMBL67P3KwvnGKfNz9P4dPtMjl95VcFNQXAooX0hcp8MOSVZhu9dqLTDsvAiJaKSEBw2unWxzop8V7xVlJVl0apXtpl2G/G44MFx1rGgPuoZZlUx1hKoOB34zLjxE62HoKjMA6h76m4zmf6/cw4hJEgfeRp0eFCruUHWZTWIjkdiVrKvwN6HrvKEcBa1YD78IPhbMah6XZX85sk85vQdSbmoaHv2Ut+72tL7OwGsOazrKpbb7OaxbBSK4hbzNsaiWMr8i5TBVgLnqMzZ5GD1vurSZE2sqabZFASAS3xMvWClwZY86ce9byWNV7xL1pNsKxWcpyf9eFWAjANUXjtBVhzphtmx8DuYVkr+wuIU7RVKxDnR3uWxJMGleeJ4dsRwHqA7LyFLNWynNfJ1ZEWu/+VF8nfGEpkvl/LexW3ClwGYNFcHd65eu8HQ62JSFQPXqws5XPwPAJEyp2vHGe60V70MikpiEoLYN0PK5Z0180tEEmzLFsQke73BqsrLWkGkai0a2nf56OTCN/BcQif1JPc1ZMaoR5rXikp+0Nl/FmFWs6VfheN8TkR8e71CsOsg6q3+dxsZKxUTe7NqElEoymLXaYq95RSAGseu7Jlf9jXRNJ736SxxRw7htq5N8ZeqdNW5Z7RioVMKC/86KNAn1KplJapObaqbCqtSEquz5/jAFgZXPFupz8iSUZ5K+Fps5ZStJdsWfw4s3QK3upqdvDI1c1JgK4RWIbvznosQy5vOkofJZOVbFno2ACwYlxd9YbSRIIH0VeUQtY84yqg0j4VGv5ddyiUjjXoG395YemHnTGESgyW/bvT66T4SPHul5fWeqffofUFS+90r5ONydi7r64JlgWw7rUQ7p5eWmltD+ydzkjDsgDWfRbC7rml09Nb/YEFywJY80vt9LLyT0Z2LxUsC2DNvRDKV9lzUdVuJ7HLBywLYGUuhJ3LnMSmfnNmwbIA1pyGtdPPJYK710UsCzcMYAUMq5e/hqXZUcSyAqsnlsWyg2V2ws98s1bakUqBlAgqYln+t1SFAVtrrK0f3e91cxyAs395cRt85be3t9UPpfg/tySDn7cmR0lVoe/JX5P3bdbN3e2tM7bwn/UfPtxWb7eXMNQHondhE9rsDIIpLKEq9bokMs3xeMSBmD6lfV+kyOH7ejZJs8vV+t6R0eiLXVaw7G+ufXzYspsNt0a3X+2xz5yxei/yixxG3slj9eZN5c3ekcKIipIuhd/+99tbn6tJ668/VLdPiYy+/W5ze/pb4X3xrf6EE+uyrAvvg7fev26J5bf/pOx//bABc1gK31WwzHf+/jYw6uTkL40tnxIRP31q7MbTf/5twJt+L7bzoqygblmq39w2HkQWwHpXwbL/m771ufrJc/XUg4e31Xc/HPsPfW9v/12uZUXRsga//ROLAVbpYiyzexEYzts+DJ/KkWavpf1z9mM7t5Q01h5XXhnax+xCKl0eq28Hkp2fRMlhc+DnqczueXIpqf2pnXGgrN+x4TulA8sOJEdvXsSTA2xa/gAwOzn7buRFxlaj4v6pRKq0ZGCZHa+sgfmllZSnmrz0cdtNLPizr7o5pzROkc0qm2N5Xc/J2jtMDIXEjZdlMNPEXeadrp1TldP9BY6FlQssfyVku5WCh9XyLMvuJsy+NK+uc7BRVgelWiVbCj0LMnuHKesV3/xYZzQJsa8urQJHNVCqVSawjB80yVbqema1pBeSXepYlNaz8t3I7n+Fe0klymONfVs6TE028c2+N5YoxpD9X68LxE9GdGoCEXxpHMsPsaxWRgDuf9GO1pqaZ+eJi1x0lo7eQd1yiRxLjLykwmGWn1S91Ho01Wl/nXy8RxGH5/GkDs2ENs+xzJ2XxcpsrcmTuvcIeB0xrEud3JexYVSoaT+OWpQqeHepsKqZqSjL29eJpEjt05S2Dt/59OTYCm084nRYecDioWdJ2W2SeVITSdF72LCkH/7r179q/6T9PFjlB8sqT4ylx26mIHl0SIBvaxYw6SdWKMIKpBpYCQr0y7K4dce9QHGzPbmu4YaWYyn0VsJm9qYMWQ3bpSfNsEKFEGT3bVI3L0+MDFoWqhzKAdauV0aVayX16LjkaITF5uDTVvhYtBR2+0SJAGx4LCwFWP4j3iQ3E+A+4RnD/v7OTiAct/ZaJtbJQaj2sQ7A9hXC93KkG7yKmf08rm5cMwqmrQY6UAPR3ud4JwepTp4HYMOOYTnA0nNUyItohiJU98d2+5CTms/IyUkQtktYVgnA8mZ7WdXconThFYF6S5t55q+EVvNjO7n5jLgJbBZNx7ijJQBLe4F1fumwaczY03cJCxvftGyR0i/Lavrb2zZSWaVYClV0nSswGpNHbmQ29Z8PrfbMqRIsi8kvecZaSGUaIMCTItvDQkVrufx6mScfz473JI2r4Jvjn1M8Qnuo/uj8oCc/pbu/c/4GPyX6UhM1qnUiIjMYyr1a7CVVeUwUeMk3v3C+tvUzIjMYVmPjmczn9FEkG/MZUaU++8ZvfrH1MyKafvGnR0Q0/eL9T+BYfvC+nw/flms7Jr6syZZ3bCypxZ/l57fszvLXwkF3RER01VODbpzjcf889ZVXPdU/1fFH54S/hmn/zH0PjWPoA+eb61gK48tc5rIpUhdSvvFrbpKiLJ4853gt9IMlpTftS0opnQowlpJMj4imF8Q0HcZeI8hp4uW+hKWUxFIKorvElxDRKPaGSUF37vHvqTMZ2BARjVlgKZwPLI6VJHt9S60fBM65Jk3YsXb+3m9Hs6iqrCcviWj6hSAiOvDWqspLMp2RFvSGDp6PT4eRUaptYa4uRkeBl7z/kqZfHBwREQ0SX2Ko9r9jf+4v6c3Z4IiISFemWhBRbaQF0agi4Fi063q8uc/5i0BV88ciu5FywNLsvrXY0ur40sN1GhGNKs+penQXW8W4ScO0yKDynKpH08hLxhWR9P7s1abODlfdeRerNCIyI8ZTIRl3288U6iDi7elEq5pFQ+c1UrZO7OV0+RgmlWVUSRNpJqJ6QniUzIkDFhHFvqop+QU1o4nIEDs/o0LDdynEWlGMxXOF+pHNaNXgvN7v/o7QYhMOyQ7BpGZgcdYeQnLV414rfrlp0q9cnb0hwnFArhmicf5ufnmn2Bc9OOam3XkrUi6fZFn+CFSzyETWlBo526BzR5qVaL5hxFXSGb+BdMJ2ElNN6p0JsdYWLP/OWQd2/rgKy9+KHi/wvR/cxyF0mj87UVO8EVOWnyt2H0YaRptRhQAWPbA3vFcasV9gXIVf+2wPzAJXwi2RyHwWClOdFgeJ6XnSxQRlOJZm92+MaWR0HWA9VG5eiydH0ZubZFl+kL3AtdBomfyomOFjps9pX23QVbzG1ZDg1OdIIs0knBCsIsaGBLZ0HiivLEu8H2/zl5DLslpfuTfqemFJxDfuQ9jr10Texst0mA7Wl0R0IGIvcQv/R/1B83kcrNo/ZoFVnRV81P5hkHd0oGx7haZQ/9lgiZ+ZuicSTaPYgPuKe+zCWpxjjeI38u4zItrKIreSulxxi0bmStYi+wuCxD+me+Z3vHW3fqEZ1Q1ExOye6VJzZBvYOXfjLmjJB8fiUVbgAJlalGFNvVg5sLtDRHxM6dtAYnqq4y+ZvdntY0G9hOSWSX+EqXlvTYVGVYJjEdFkni0d/7bVgicSKXFdS7Ks+mxvzX5ieFEPpq75+Fs6LEg10xektqB+L7SlE0nL17ujcL9MzURimjZgw5AgpuGR86N1DY41d9InHHNrt/jUNAoOuLe8p/aF5d4HCWF45eULyl5rG2KQvVDqmFHL1EsaIuJZZp5rLOBYc4Mlog+Fs7xz1S5oWVU/SbCYh3KTvOPLQuU47j9kfblKo1r47+mzzFLJ16+JtrLcu4yO5W3/5W+z+NE6h/Z30t7LmGUxzz5hpqwXlGxoJIMzzfm/nurM/LtO+JvTmYGnQWlyCgXzLoXGLYxgO6X9UTyXNREJT5cPSzYk/2hpRnOGjbNngc8uksy80Wg0MgoiGo1GbapRmhy+BReU/QeZUNZn6hys10u9gfFcltDFf9o9kw2BxUzcpFmJTk1jau85LwDWXo1ofEMJaVhBpLlF9MdRNLbvX78os2MJN57W+ft39nB2k0QlZP4yvZA+YlnCO2O2mBmG07SNOaaxW/4yTGJIZ75uHH6JIpFSEDFiQSa5hsL03oxKfcS+Hj1gWKQ0ObSSmfQd2miUZeqLfuJ4nhadGyKqTc9pfJGQKn2TVozHtbshTYfhqFFXBBGJacJlKm7Cg6O1yyahmrlUSyHPUX2ngxG/l8YS1VT7iT4YWru00ETWmK6uiKjygsj5F5/MvlIbjWq0R1f9eN1dh4x2Sm3CLyEiovqo0zWRtL2TTBeRSbHTV85lnM1BfhdnlC25B6lyJ07kVKKbHfesl5NdMAUehKJR1tTNA+hFHovc8v5VCZXgVY4uTHz7RhHR1lH8JUREtFcbmWjaXs8W/DBYRjmXmSWwxE3sD1aUGSyuWLNnPWt0VLR/SMUSRFoXOOoasyz3p5mlhw+DI6KDylDuxX89bjRSf+F2dSir4dhdP0nIQRBRpd7wIjASk8iFjq9r6w4W/839Xtco8k3661lHUfHBi+w/MfW/fu7Wi/4HDrxQ/nlNZBTVfxYg8IOf/q3zEVf+I89Ryge9g3kst2dDcLhcSv8QETp44RZj2VldvKMPhmi7VhawrLprHdaFzgmxtHskx57j+qEHw3PczfI4lr9hk5M0igRVumBTiJBledPp0Jd709txV6xi50i9Pg08cVo46GIFNyHL2pkFXAazCzfesfzquzfXmSuh1zyUa/P1sQla1hC3szRlM17jKnGekcnSvyM/RzRfFBfMZeFulsaxMsZ6hYzHHxI2T+wetSyoPGUz3sZYYLWLr4T+nAC7NmfOIBhlQaUBy++pkNUSzZ8TwJX9ubsFwrJKWegnKNeyVGCwyfzHUGBZpQQrMFjV7iSXdhrpDzaZN8SCZZU2xvITDmbnLHExtK88w+JKdAfHwLIAVvL19wMDSS4T6or0TmBOiV+3/gDL4gpI23ywAgPlzG43PkhAiVeB+RPewikQZQGsbD/Z8++6/bsvomfylHx94c+fmHwcmbNa5OAYoqxyHv+y/SJLw/0zGTzmZbTs9ERgYE5sqpMFywJYeXPEiYzVPWXLMy1li07XDsxQ9ZqNirmOckUti3FbafOP2PPvD/3B9Fp01MHR7GyAlHdfBmc6840/bYnZ3HPHkIhgX6Xo3WA1LgPPgKKv3sy6tYwH/ZEMxFyBOQH+Ua5CPYlC1e9k7cGyygAWN4N2ouV4PKhLIlLjIQW54puP40AUPMoVtqypAVll6DYzCdoJKbbGs6ETgXArOtiE55sHkNQvC9p0sCIRkNGzkgcT/GzUsKz5pqUkTdiBHlNbP6IHVbMXshMr0mbl1lHoc+Lfyu3Ac96vafblZ9vb8/6Mt+p7tE1zzuqE3r02RlZzP5dDGZrE5D/ZFW1VmzSuAtpwsHhykvdwx+qlneyIBQdNJPV+hza98Zp4P2/TxToI1zV4GVKvvVGuZQUO58CyyjKZwrzYz8wAiEkrTJ7xml0V7WZnDwNkwrJKAhbffGoy23t8FN3tkyI6BYyKHnmFZZVolo715EV6nz02rWhu1J89zoM5x9DBssoEFpvW8zSy2OydxEIw75v1oJD32F2LYFklnP7Fk5PnybO0pGm2E9ZJ7zM5/URiA1lhWVSq6V9Cn9C5jOcjpdprJ0T2/jSvqV1sJQw/Pa4w/T6260RjTdQgMsPghDsiGk9qcKwlh1k3J8cqOg+AhWq+3Oes/qWF5tLrQdTzVmhZONtPj7Kl45Ly3uSHb//Fb1j6Wzly+/YPrb/6l8lc/ZO7qfPtv8rfoHn7XyI7RETW5IhXsqXz7VtJ9FQKLYlYSvNWhL4osBQuO8yy7Jd9ea5YkCIiSUpRs3GcUuMy8UofrF5ut3zz7DpmGysrcqhW4U+PO7qXhWq+PGkYpYiIlKJGu32sOK0+0Osnkv9caPvPgNgxLOPoXmkm7eNzZTQRsZB7tZSpy0Tkt1A3O18d5TXz9ksb7AVZlhlZdm1YFURmSFVBY1bVqX8yZPqr2nhSG09qY01cz5tx0aDxZFdXBblXGzTMsGGGDYC1ONPiltOruEFklEzPmt54tfJ29+Mcw/pGuyth5fuLqssymhQpQWbo7IQrUibcjt0ULK/X7Fxu7FDq7qtri7EULtC0hFK60Wg0jFIsi3RAItrNPl0YWPSYXyysyEGSLQyRISlJE7EwwYGVZvbvaiM3n6AlERkpaeRfTRvEWAtHy7EplrJgPxEzzelg6gNkNbYWVpclBUsi0hUphSZiSTJUO13Ub6bO3BLnf3t2NbHxZ4kqa/ubccXrJ2L3v9JZEVaAn0ZlkXVZPDvZKEzSwTJTbM6YMy6HnbUzcDVtsBQ+iib7fhq9kz7d0thdDx++OVx8Kal4YFrUez4RwatpLIWPpUBvLb3zd+n9AJ+dB/trraqU1BSc0DwdJJKp75FiBlgL7zNJdv8yxSH07hf+aR9urKr6nYmIFD/EBY0WAOtxyHoeaIHUuU4ky1in18EUhaDVWVaxN7ievOphKXzEtbDp/0nbb7p2wr6e4U7Ak5zFc1UHdgpmX1kk7kcyA6x1WAsNX53KmEkovjrzm7nx5Egs4cCOTikDcp/3cgE08auxccenAqxHsSw72Fzr1DYqnBuXnS6rwPaiWcIZQ0HJBOnYaphyeDs05dK9mnG/3ww0wFq5ZTUDh8KM1Xl1KZX2x9uy1ekGIi+eNHkJZwzFVKnEMFtwKNpyJzcLo7PAcq/GM79SGxptPVnr385uhVsg6bsWze4bC9kfBNtrkfW+219roZ0cmFRSLktox38GRDSgqiASekBVQUzjcXhbunYdu5qXM8VS+Dhr4V7wHKuWb04/711LKaWUot/p9IJRF0+8hXOhlsX1gnMNZGyP0zstotOvJjc00lrqTOiHS//xP5nQLaJKXUgiUmY8CrXXIvH+zzhtWjRjJjSWwrBlUaDRJJEhafp+cZcKHQP6C7+/FvplAawcQ9XBKIuIlLcVosLpIT/CQr8sKtVhivtp++n//S0lNdeKnJ3gP7Sfbt+jXxb6Y5UyeCciOrFEkYMa7XC7GvTLAlh57byLzJ2wnnxio18WlsJ59N6H0cUw4beZ/NV2xNfek163yawzhlgKS7sU8uTEknn9AFvReXSwLICVJ/H7VnanSTYHL2x0JcVSOPdi+L33/oe4zeCq+e8TNvOKPRhiKSyvYxGrj47TD7ay2WsntguEZQGsPHvUJ8dKph2uTmyDhCgLS2EBbds/vB1ywnLIQjf/zWHKE1+RB0MshaUGi7btH22PtYySJd+zm+0f2Nv3H1cBsMoNFm3rhvj2NyS3fbZYbus/tP7aslMfGSOW9RyOBbDiZKnv/fCp0rfy6dNbImL59Nvbt83WXxreLjph57sSYBGqG+LNSmVbDtTQLUymSr1xTEoWHwpma1TPAKyk5z/dbN5dKDMkokqN947I2LLwHEN+coj5mAArERNpbNGiGVhExs4t4PMti62WDcMCWGmHP40mbjhLIReoC/UtS9zAsABWlmuF/0sFLYvpBIZFyLwvsDbCSb+Lm0NwBbBooeNdhWNYuNkAa/GWBcNCjLVoy9rd11r8OSIsONbiLYthWHCspVjWX8Cw4FhLsKzfw7DgWMuwLOSwANYyLIuRdMdSuBQhhwWwliIshAALAlgQBLAggAUBLAgCWBDAggAWBAEsCGBBAAuCABYEsCCABUEACwJYEMCCIIAFASwIYEEQwIIAFgSwIAhgQQALAlgQBLAggAUBLAhgQRDAggAWBLAgCGBBAAsCWBBE69COe4C3DoJjQQALAlgQBLAggAUBLAgCWBDAggAWBAEsCGBBAAuCABYEsCCABUEACwJYEMCCIIAFASwIYEEQwIIAFgSwIAhgQQALAlgQBLAggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCCABYEASwIYEEAC4IAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCCABYEASwIYEEAC4IAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCCABYEASwIYEEAC4IAFgSwIIAFQQALAlgQwIIggAUBLAhgQRDAggAWBLAgCGBBAAsCWBAEsCCABQEsCAJYEMCC3iX9fxC01AWQXOD5AAAAAElFTkSuQmCC";

const CHERRY_SVG = '<svg width="104" height="104" viewBox="0 0 100 100" fill="none" stroke="#fff" stroke-linecap="round" aria-label="0bet" role="img">' +
  '<circle class="d1" cx="30" cy="70" r="15" stroke-width="7"/>' +
  '<circle class="d1" cx="67" cy="77" r="16" stroke-width="7"/>' +
  '<path class="d2" d="M 31 55 C 33 38 43 25 60 17" stroke-width="6" fill="none"/>' +
  '<path class="d2" d="M 66 61 C 64 45 62 30 60 17" stroke-width="6" fill="none"/>' +
  '<line class="d3" x1="13" y1="9" x2="91" y2="93" stroke-width="9"/></svg>';

/* generated:privacy-web-assets:start */
const PRIVACY_POP_JS = "/* Shared privacy notice for Egor's projects. No dependencies, no network calls, Shadow DOM isolation. */\n(() => {\n  \"use strict\";\n  const KEY = \"egor_privacy_notice_v1\";\n  const script = document.currentScript;\n  const mode = script?.dataset.mode === \"consent\" ? \"consent\" : \"info\";\n  const href = script?.dataset.privacyHref || \"\";\n  const lang = (script?.dataset.lang || document.documentElement.lang || navigator.language || \"en\").slice(0, 2).toLowerCase();\n  const dict = {\n    en: { title: \"Privacy, in one line\", info: \"This site uses only necessary cookies or browser storage for sign-in, security and preferences. No advertising trackers.\", consent: \"Necessary cookies and browser storage run the site. Optional Google Analytics stays off unless you accept it.\", details: \"Privacy\", ok: \"Got it\", accept: \"Accept analytics\", necessary: \"Necessary only\", close: \"Close privacy notice\" },\n    ru: { title: \"\u041f\u0440\u0438\u0432\u0430\u0442\u043d\u043e\u0441\u0442\u044c \u0432 \u043e\u0434\u043d\u0443 \u0441\u0442\u0440\u043e\u043a\u0443\", info: \"\u0421\u0430\u0439\u0442 \u0438\u0441\u043f\u043e\u043b\u044c\u0437\u0443\u0435\u0442 \u0442\u043e\u043b\u044c\u043a\u043e \u043d\u0435\u043e\u0431\u0445\u043e\u0434\u0438\u043c\u044b\u0435 cookies \u0438\u043b\u0438 \u0445\u0440\u0430\u043d\u0438\u043b\u0438\u0449\u0435 \u0431\u0440\u0430\u0443\u0437\u0435\u0440\u0430 \u0434\u043b\u044f \u0432\u0445\u043e\u0434\u0430, \u0431\u0435\u0437\u043e\u043f\u0430\u0441\u043d\u043e\u0441\u0442\u0438 \u0438 \u043d\u0430\u0441\u0442\u0440\u043e\u0435\u043a. \u0420\u0435\u043a\u043b\u0430\u043c\u043d\u044b\u0445 \u0442\u0440\u0435\u043a\u0435\u0440\u043e\u0432 \u043d\u0435\u0442.\", consent: \"\u041d\u0435\u043e\u0431\u0445\u043e\u0434\u0438\u043c\u044b\u0435 cookies \u0438 \u0445\u0440\u0430\u043d\u0438\u043b\u0438\u0449\u0435 \u043d\u0443\u0436\u043d\u044b \u0434\u043b\u044f \u0440\u0430\u0431\u043e\u0442\u044b \u0441\u0430\u0439\u0442\u0430. Google Analytics \u0432\u044b\u043a\u043b\u044e\u0447\u0435\u043d\u0430, \u043f\u043e\u043a\u0430 \u0432\u044b \u043d\u0435 \u0441\u043e\u0433\u043b\u0430\u0441\u0438\u0442\u0435\u0441\u044c.\", details: \"\u041f\u0440\u0438\u0432\u0430\u0442\u043d\u043e\u0441\u0442\u044c\", ok: \"\u041f\u043e\u043d\u044f\u0442\u043d\u043e\", accept: \"\u041f\u0440\u0438\u043d\u044f\u0442\u044c \u0430\u043d\u0430\u043b\u0438\u0442\u0438\u043a\u0443\", necessary: \"\u0422\u043e\u043b\u044c\u043a\u043e \u043d\u0435\u043e\u0431\u0445\u043e\u0434\u0438\u043c\u043e\u0435\", close: \"\u0417\u0430\u043a\u0440\u044b\u0442\u044c \u0443\u0432\u0435\u0434\u043e\u043c\u043b\u0435\u043d\u0438\u0435 \u043e \u043f\u0440\u0438\u0432\u0430\u0442\u043d\u043e\u0441\u0442\u0438\" },\n    es: { title: \"Privacidad en una l\u00ednea\", info: \"Este sitio usa solo cookies o almacenamiento del navegador necesarios para iniciar sesi\u00f3n, seguridad y preferencias. Sin rastreadores publicitarios.\", consent: \"Las cookies y el almacenamiento necesarios hacen funcionar el sitio. Google Analytics opcional permanece apagado salvo que lo aceptes.\", details: \"Privacidad\", ok: \"Entendido\", accept: \"Aceptar anal\u00edtica\", necessary: \"Solo necesario\", close: \"Cerrar aviso de privacidad\" },\n    pt: { title: \"Privacidade em uma linha\", info: \"Este site usa apenas cookies ou armazenamento do navegador necess\u00e1rios para login, seguran\u00e7a e prefer\u00eancias. Sem rastreadores de publicidade.\", consent: \"Cookies e armazenamento necess\u00e1rios fazem o site funcionar. O Google Analytics opcional fica desligado at\u00e9 voc\u00ea aceitar.\", details: \"Privacidade\", ok: \"Entendi\", accept: \"Aceitar analytics\", necessary: \"Somente necess\u00e1rio\", close: \"Fechar aviso de privacidade\" },\n    zh: { title: \"\u9690\u79c1\u8bf4\u660e\", info: \"\u672c\u7ad9\u4ec5\u4f7f\u7528\u767b\u5f55\u3001\u5b89\u5168\u548c\u504f\u597d\u8bbe\u7f6e\u6240\u5fc5\u9700\u7684 Cookie \u6216\u6d4f\u89c8\u5668\u5b58\u50a8\u3002\u4e0d\u4f7f\u7528\u5e7f\u544a\u8ffd\u8e2a\u5668\u3002\", consent: \"\u5fc5\u8981\u7684 Cookie \u548c\u6d4f\u89c8\u5668\u5b58\u50a8\u7528\u4e8e\u7ef4\u6301\u7f51\u7ad9\u8fd0\u884c\u3002\u53ef\u9009\u7684 Google Analytics \u53ea\u6709\u5728\u4f60\u540c\u610f\u540e\u624d\u4f1a\u5f00\u542f\u3002\", details: \"\u9690\u79c1\", ok: \"\u77e5\u9053\u4e86\", accept: \"\u63a5\u53d7\u5206\u6790\", necessary: \"\u4ec5\u5fc5\u8981\u9879\", close: \"\u5173\u95ed\u9690\u79c1\u901a\u77e5\" },\n    ja: { title: \"\u30d7\u30e9\u30a4\u30d0\u30b7\u30fc\u8981\u70b9\", info: \"\u3053\u306e\u30b5\u30a4\u30c8\u306f\u30ed\u30b0\u30a4\u30f3\u3001\u30bb\u30ad\u30e5\u30ea\u30c6\u30a3\u3001\u8a2d\u5b9a\u306b\u5fc5\u8981\u306a Cookie \u307e\u305f\u306f\u30d6\u30e9\u30a6\u30b6 storage \u306e\u307f\u3092\u4f7f\u3044\u307e\u3059\u3002\u5e83\u544a\u30c8\u30e9\u30c3\u30ab\u30fc\u306f\u3042\u308a\u307e\u305b\u3093\u3002\", consent: \"\u5fc5\u9808\u306e Cookie \u3068\u30d6\u30e9\u30a6\u30b6 storage \u304c\u30b5\u30a4\u30c8\u3092\u52d5\u304b\u3057\u307e\u3059\u3002\u4efb\u610f\u306e Google Analytics \u306f\u540c\u610f\u3059\u308b\u307e\u3067\u30aa\u30d5\u3067\u3059\u3002\", details: \"\u30d7\u30e9\u30a4\u30d0\u30b7\u30fc\", ok: \"\u4e86\u89e3\", accept: \"\u5206\u6790\u3092\u8a31\u53ef\", necessary: \"\u5fc5\u9808\u306e\u307f\", close: \"\u30d7\u30e9\u30a4\u30d0\u30b7\u30fc\u901a\u77e5\u3092\u9589\u3058\u308b\" },\n    ko: { title: \"\ud504\ub77c\uc774\ubc84\uc2dc \uc694\uc57d\", info: \"\uc774 \uc0ac\uc774\ud2b8\ub294 \ub85c\uadf8\uc778, \ubcf4\uc548, \ud658\uacbd \uc124\uc815\uc5d0 \ud544\uc694\ud55c \ucfe0\ud0a4 \ub610\ub294 \ube0c\ub77c\uc6b0\uc800 \uc800\uc7a5\uc18c\ub9cc \uc0ac\uc6a9\ud569\ub2c8\ub2e4. \uad11\uace0 \ud2b8\ub798\ucee4\ub294 \uc5c6\uc2b5\ub2c8\ub2e4.\", consent: \"\ud544\uc218 \ucfe0\ud0a4\uc640 \ube0c\ub77c\uc6b0\uc800 \uc800\uc7a5\uc18c\uac00 \uc0ac\uc774\ud2b8\ub97c \uc791\ub3d9\ud558\uac8c \ud569\ub2c8\ub2e4. \uc120\ud0dd\uc801 Google Analytics\ub294 \ub3d9\uc758\ud558\uae30 \uc804\uae4c\uc9c0 \uaebc\uc838 \uc788\uc2b5\ub2c8\ub2e4.\", details: \"\ud504\ub77c\uc774\ubc84\uc2dc\", ok: \"\ud655\uc778\", accept: \"\ubd84\uc11d \ud5c8\uc6a9\", necessary: \"\ud544\uc218\ub9cc\", close: \"\ud504\ub77c\uc774\ubc84\uc2dc \uc54c\ub9bc \ub2eb\uae30\" },\n    tr: { title: \"Tek sat\u0131rda gizlilik\", info: \"Bu site yaln\u0131zca giri\u015f, g\u00fcvenlik ve tercihler i\u00e7in gerekli \u00e7erezleri veya taray\u0131c\u0131 depolamas\u0131n\u0131 kullan\u0131r. Reklam izleyici yok.\", consent: \"Gerekli \u00e7erezler ve taray\u0131c\u0131 depolamas\u0131 siteyi \u00e7al\u0131\u015ft\u0131r\u0131r. \u0130ste\u011fe ba\u011fl\u0131 Google Analytics, kabul edene kadar kapal\u0131 kal\u0131r.\", details: \"Gizlilik\", ok: \"Anlad\u0131m\", accept: \"Analiti\u011fi kabul et\", necessary: \"Yaln\u0131zca gerekli\", close: \"Gizlilik bildirimini kapat\" },\n    de: { title: \"Datenschutz in einem Satz\", info: \"Diese Website verwendet nur notwendige Cookies oder Browser-Speicher f\u00fcr Login, Sicherheit und Einstellungen. Keine Werbetracker.\", consent: \"Notwendige Cookies und Browser-Speicher betreiben die Website. Optionale Google Analytics bleibt ohne Zustimmung aus.\", details: \"Datenschutz\", ok: \"Verstanden\", accept: \"Analytics akzeptieren\", necessary: \"Nur notwendige\", close: \"Datenschutzhinweis schlie\u00dfen\" },\n    fr: { title: \"Confidentialit\u00e9 en une ligne\", info: \"Ce site utilise uniquement les cookies ou le stockage navigateur n\u00e9cessaires \u00e0 la connexion, la s\u00e9curit\u00e9 et les pr\u00e9f\u00e9rences. Aucun tracker publicitaire.\", consent: \"Les cookies et le stockage n\u00e9cessaires font fonctionner le site. Google Analytics optionnel reste d\u00e9sactiv\u00e9 sans accord.\", details: \"Confidentialit\u00e9\", ok: \"Compris\", accept: \"Accepter analytics\", necessary: \"N\u00e9cessaire seulement\", close: \"Fermer l'avis de confidentialit\u00e9\" },\n    vi: { title: \"Quy\u1ec1n ri\u00eang t\u01b0 g\u1ecdn trong m\u1ed9t d\u00f2ng\", info: \"Trang n\u00e0y ch\u1ec9 d\u00f9ng cookie ho\u1eb7c b\u1ed9 nh\u1edb tr\u00ecnh duy\u1ec7t c\u1ea7n thi\u1ebft cho \u0111\u0103ng nh\u1eadp, b\u1ea3o m\u1eadt v\u00e0 t\u00f9y ch\u1ecdn. Kh\u00f4ng c\u00f3 tr\u00ecnh theo d\u00f5i qu\u1ea3ng c\u00e1o.\", consent: \"Cookie v\u00e0 b\u1ed9 nh\u1edb c\u1ea7n thi\u1ebft gi\u00fap trang ho\u1ea1t \u0111\u1ed9ng. Google Analytics t\u00f9y ch\u1ecdn s\u1ebd t\u1eaft cho \u0111\u1ebfn khi b\u1ea1n ch\u1ea5p nh\u1eadn.\", details: \"Quy\u1ec1n ri\u00eang t\u01b0\", ok: \"\u0110\u00e3 hi\u1ec3u\", accept: \"Ch\u1ea5p nh\u1eadn analytics\", necessary: \"Ch\u1ec9 m\u1ee5c c\u1ea7n thi\u1ebft\", close: \"\u0110\u00f3ng th\u00f4ng b\u00e1o quy\u1ec1n ri\u00eang t\u01b0\" },\n  };\n  const t = dict[lang] || dict.en;\n  const read = () => { try { const v = JSON.parse(localStorage.getItem(KEY) || \"null\"); return v && v.v === 1 ? v : null; } catch { return null; } };\n  const write = (choice) => {\n    const value = { v: 1, mode, choice, at: Date.now() };\n    try { localStorage.setItem(KEY, JSON.stringify(value)); } catch {}\n    window.dispatchEvent(new CustomEvent(\"egor:privacy-choice\", { detail: value }));\n    return value;\n  };\n  window.egorPrivacy = {\n    key: KEY,\n    read,\n    accept: () => write(\"accept\"),\n    necessary: () => write(mode === \"consent\" ? \"necessary\" : \"ack\"),\n    open: () => { try { localStorage.removeItem(KEY); } catch {} render(); },\n  };\n  if (read()) return;\n\n  function render() {\n    if (read() || document.getElementById(\"egor-privacy-pop\")) return;\n    const host = document.createElement(\"div\");\n    host.id = \"egor-privacy-pop\";\n    host.style.cssText = \"position:fixed;z-index:2147483000;right:max(14px,env(safe-area-inset-right));bottom:max(14px,env(safe-area-inset-bottom));width:min(360px,calc(100vw - 28px));font-family:ui-sans-serif,system-ui,-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif\";\n    const root = host.attachShadow({ mode: \"open\" });\n    const close = (choice) => { write(choice); host.remove(); };\n    root.innerHTML = `\n      <style>\n        :host{all:initial}.card{box-sizing:border-box;width:100%;border:1px solid #34373b;border-radius:14px;background:#0e0f10;color:#f7f7f2;box-shadow:0 18px 55px rgba(0,0,0,.34);padding:16px;font:14px/1.45 ui-sans-serif,system-ui,-apple-system,BlinkMacSystemFont,'Segoe UI',sans-serif}.eyebrow{display:flex;align-items:center;justify-content:space-between;gap:12px;margin-bottom:7px;font:700 10px/1 ui-monospace,SFMono-Regular,Menlo,Consolas,monospace;letter-spacing:.14em;text-transform:uppercase;color:#a6aaa1}.x{flex:0 0 auto;border:0;background:transparent;color:#a6aaa1;font:20px/1 ui-sans-serif,system-ui,sans-serif;padding:2px 4px;cursor:pointer}.x:hover,.x:focus-visible{color:#fff}.title{margin:0 0 6px;font-size:16px;line-height:1.22;font-weight:700;letter-spacing:-.015em}.body{margin:0;color:#c9ccc4;font-size:13px;line-height:1.5}.actions{display:flex;align-items:center;gap:8px;margin-top:14px;flex-wrap:wrap}.btn{appearance:none;border-radius:9px;padding:9px 12px;font:700 12px/1 ui-sans-serif,system-ui,sans-serif;letter-spacing:.01em;cursor:pointer;text-decoration:none;border:1px solid transparent}.primary{background:#f7f7f2;color:#0e0f10;border-color:#f7f7f2}.primary:hover,.primary:focus-visible{background:#fff}.ghost{background:transparent;color:#f7f7f2;border-color:#4a4e52}.ghost:hover,.ghost:focus-visible{border-color:#f7f7f2}.link{margin-left:auto;color:#a6aaa1;font-size:12px;text-decoration:underline;text-underline-offset:3px}.link:hover,.link:focus-visible{color:#fff}@media (max-width:420px){.card{padding:14px}.actions{align-items:stretch}.btn{flex:1 1 auto;text-align:center}.link{flex-basis:100%;margin-left:0}}\n      </style>\n      <section class=\"card\" role=\"dialog\" aria-modal=\"false\" aria-labelledby=\"egor-privacy-title\">\n        <div class=\"eyebrow\"><span>privacy</span><button class=\"x\" type=\"button\" aria-label=\"${t.close}\">\u00d7</button></div>\n        <h2 class=\"title\" id=\"egor-privacy-title\">${t.title}</h2>\n        <p class=\"body\">${mode === \"consent\" ? t.consent : t.info}</p>\n        <div class=\"actions\"></div>\n      </section>`;\n    const actions = root.querySelector(\".actions\");\n    const button = (cls, text, fn) => { const b = document.createElement(\"button\"); b.type = \"button\"; b.className = `btn ${cls}`; b.textContent = text; b.addEventListener(\"click\", fn); actions.append(b); return b; };\n    if (mode === \"consent\") {\n      button(\"primary\", t.accept, () => close(\"accept\"));\n      button(\"ghost\", t.necessary, () => close(\"necessary\"));\n    } else {\n      button(\"primary\", t.ok, () => close(\"ack\"));\n    }\n    if (href) {\n      const a = document.createElement(\"a\"); a.className = \"link\"; a.href = href; a.textContent = t.details; actions.append(a);\n    }\n    root.querySelector(\".x\").addEventListener(\"click\", () => close(mode === \"consent\" ? \"necessary\" : \"ack\"));\n    host.addEventListener(\"keydown\", (e) => { if (e.key === \"Escape\") close(mode === \"consent\" ? \"necessary\" : \"ack\"); });\n    document.documentElement.append(host);\n  }\n  if (document.readyState === \"loading\") document.addEventListener(\"DOMContentLoaded\", render, { once: true });\n  else render();\n})();\n";
const PRIVACY_HTML = "<!DOCTYPE html>\n<html lang=\"en\">\n<head>\n<meta charset=\"utf-8\">\n<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n<title>0bet \u2014 privacy</title>\n<meta name=\"description\" content=\"0bet privacy policy: no accounts, no analytics, no advertising trackers, and an optional pseudonymous witness pulse explained in full.\">\n<link rel=\"canonical\" href=\"https://0bet.mom/privacy\">\n<style>\n  body { background: #000; color: #fff; font-family: -apple-system, system-ui, sans-serif; max-width: 640px; margin: 0 auto; padding: 48px 24px; line-height: 1.55; }\n  h1 { font-size: 28px; letter-spacing: 0.02em; }\n  h2 { font-size: 15px; text-transform: uppercase; letter-spacing: 0.12em; margin-top: 40px; }\n  p, li { color: #b0b0b0; font-size: 16px; }\n  a { color: #fff; }\n  .mono { font-family: ui-monospace, monospace; font-size: 13px; letter-spacing: 0.1em; text-transform: uppercase; color: #8a8a8a; }\n</style>\n</head>\n<body>\n<p class=\"mono\">0bet \u2014 privacy policy</p>\n<h1>Nothing leaves the phone. Almost.</h1>\n<p>0bet is a privacy-first instrument. This is not a policy of careful wording \u2014 it is the architecture of the app: no account, no analytics, no crash reporter, no advertising identifier, nothing to collect with. There is exactly one exception, and it is optional, off by default, and printed below in full.</p>\n\n<h2>What the app stores</h2>\n<p>Your pledge, your counts, your lab progress and the shield state live only on your device, in its local storage and its App Group container shared with the app's own widget and blocker extension.</p>\n\n<h2>The witness pulse \u2014 the one exception, off by default</h2>\n<p>If you choose to connect a witness, the phone sends a small heartbeat to our server (0bet.mom, open source \u2014 the exact code is in the repository) so that one person you trust can see whether your protection is still alive. The heartbeat carries nothing but:</p>\n<ul>\n<li>a random token generated on your phone \u2014 not your name, not your email, not your device identifier;</li>\n<li>the count of your clean days;</li>\n<li>the state of your shields (on/off);</li>\n<li>whether you did the morning ritual today;</li>\n<li>optionally, the label you typed yourself, and the timestamps of your lock and your last setback.</li>\n</ul>\n<p>That is the entire payload \u2014 you can read it in <code>Shared/Support/WitnessBeat.swift</code>. The server keeps the latest heartbeats so the witness page can render; it stores no name, no contacts, no device identifiers, and it cannot know whose phone is beating. Switching the witness off stops the beats; regenerating the link burns the old token forever. We never see, store, or want the person behind the number.</p>\n\n<h2>What the app never does</h2>\n<p>No accounts. No analytics or tracking of any kind. No advertising. No sale or sharing of data \u2014 there is nothing to sell. No crash-reporting service. No push server: notifications are scheduled locally on the device itself. The witness pulse is never used for tracking and is never linked to your identity \u2014 there is no identity to link it to.</p>\n\n<h2>The DNS profile, honestly</h2>\n<p>The optional encrypted-DNS profile points the phone at ControlD's resolver, which pledges no logging \u2014 a third party carries the lookups until our own resolver ships. The profile is optional, the choice is yours, and the tradeoff is printed inside the app before you install it.</p>\n\n<h2>The source is the proof</h2>\n<p>The entire application is open source: <a href=\"https://github.com/egorfedorov/0bet\">github.com/egorfedorov/0bet</a>. Every claim on this page is verifiable in the code.</p>\n\n<p class=\"mono\" style=\"margin-top:48px\">effective 2026-12-15 \u00b7 contact: github.com/egorfedorov/0bet/issues</p>\n<p class=\"mono\" style=\"margin-top:24px\"><a href=\"https://x.com/egorfdrv\" rel=\"me\">by @egorfdrv</a></p>\n</body>\n</html>\n";
/* generated:privacy-web-assets:end */

const LAND = {
  "ar": {
    "desc": "احظر الكازينوهات على آيفونك بوقت الشاشة الخاص بآبل نفسها، وقفل 72 ساعة، وشخص واحد مختار يرى نبضك. مجاني، مفتوح المصدر، بلا حسابات. ستعرف ماما.",
    "dlIphone": "لآيفون",
    "dlMac": "لماك",
    "dlNote": "قيد المراجعة — تُفعَّل الروابط عندما تقول آبل نعم",
    "fine": "مجاني · مفتوح المصدر · بلا حسابات · بلا تتبع",
    "footer": "0bet.mom — لأن ماما يجب أن تعرف.",
    "h1": "صفر رهان في اليوم.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "مصدر مفتوح.",
    "ossP": "كل سطر مقروء: قوائم الحظر، رياضيات المختبر، عامل الشاهد. دقّقه، انسخه، أو تحقق فقط أننا نفعل ما تقوله هذه الصفحة.",
    "over": "الأداة ضد القمار",
    "sections": [
      [
        "01 · الدرع",
        "الآلة تتوقف عن الفتح.",
        "تطبيقات الكازينو ومواقع القمار تُحظر بوقت الشاشة من آبل ودرع محتوى سفاري — نفس النظام الذي يثق به الآباء، مقلوبًا بقرارك الواحد. 0bet لا يستطيع إطفاءه عنك. هذه أقوى ما فيه."
      ],
      [
        "02 · القفل",
        "72 ساعة ضد الاندفاع.",
        "إضعاف الحماية يتطلب فترة انتظار، لا نقرة. الرغبة تبلغ ذروتها في دقائق؛ القفل يصمد أيامًا. يمكنك أن تطلب دائمًا — الجواب يصل لاحقًا فحسب، حين لم تعد بحاجة إليه."
      ],
      [
        "03 · الشاهد",
        "ستعرف ماما.",
        "رابط واحد، شخص واحد تختاره. بلا تطبيق له، بلا حساب — صفحة هادئة تعرض يومك النظيف ودروعك ونبضك الأخير. إذا ماتت الحماية، يصمت النبض، والصمت هو الرسالة. تلك هي اللحظة التي وعدوا أن يهتموا بها."
      ],
      [
        "04 · المختبر",
        "الآلة، بالأشعة.",
        "رياضيات ماكينة القمار الحقيقية تعمل على جهازك: فخ التدوير، ثلاث ليالٍ عند البكرات، لعبة الأكواب الثلاثة provably-fair. ليست تحذيرات — الأرقام الحقيقية تدور أمامك."
      ],
      [
        "05 · الصدق",
        "ما لا نستطيع حظره.",
        "هاتف آخر. VPN لم نسمع به قط. إعادة ضبط المصنع. اثنتان وسبعون ساعة خاصة بك. لا يستطيع أي تطبيق حظر هذه — من يعد بأكثر يكذب. 0bet جدار له باب صادق، وللباب شاهد."
      ],
      [
        "06 · الخصوصية",
        "لا شيء يغادر الجهاز. تقريبًا.",
        "بلا حسابات، بلا تحليلات، بلا إعلانات. العدّاد والمال والرغبة — كلها تعيش في هاتفك. الاستثناء الوحيد هو نبض الشاهد، وفقط إن فعّلته: نبض قلب مستعار — عدد الأيام وحالة الدروع. أبدًا ليس اسمك، أبدًا ليست تطبيقاتك."
      ]
    ],
    "sub": "0bet يحظر الكازينوهات على آيفونك بوقت الشاشة من آبل، يقفل القرار 72 ساعة، و — إن شئت — يُري بصمت لشخص واحد تثق به ما إذا كانت حمايتك ما زالت حية.",
    "title": "0bet — صفر رهان في اليوم. الأداة ضد القمار للآيفون.",
    "witnessLink": "شاهد صفحة شاهد حية"
  },
  "ca": {
    "desc": "Bloca casinos al teu iPhone amb el Temps d'ús de l'Apple, un pany de 72 hores i una persona escollida que veu el teu pols. Gratis, codi obert, sense comptes. La mare ho sabrà.",
    "dlIphone": "PER A IPHONE",
    "dlMac": "PER A MAC",
    "dlNote": "en revisió — els enllaços despertaran quan Apple digui sí",
    "fine": "gratis · codi obert · sense comptes · sense rastreig",
    "footer": "0bet.mom — perquè la mare hauria de saber-ho.",
    "h1": "Zero apostes al dia.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Codi obert.",
    "ossP": "Cada línia és legible: les llistes de bloqueig, la matemàtica del laboratori, el worker del testimoni. Audita'l, fes-ne fork o simplement comprova que fem el que diu aquesta pàgina.",
    "over": "L'INSTRUMENT ANTI-JOC",
    "sections": [
      [
        "01 · L'ESCUT",
        "La màquina deixa d'obrir-se.",
        "Les apps de casino i les webs d'apostes queden bloquejades pel Temps d'ús de l'Apple i un escut de contingut del Safari — el mateix sistema en què confien els pares, girat per la teva única decisió. 0bet no el pot apagar per tu. Això és el més fort que té."
      ],
      [
        "02 · EL PANY",
        "72 hores contra l'impuls.",
        "Debilitar la protecció exigeix una espera, no un toc. L'impuls culmina en minuts; el pany aguanta dies. Sempre ho pots demanar — la resposta simplement arriba després, quan ja no la necessites."
      ],
      [
        "03 · EL TESTIMONI",
        "La mare ho sabrà.",
        "Un enllaç, una persona que tries. Sense app per a ella, sense compte — una pàgina silenciosa mostra el teu dia net, els teus escuts, el teu últim pols. Si la protecció mor, el pols calla, i el silenci és el missatge. Aquest és el moment en què van prometre ser-hi."
      ],
      [
        "04 · EL LABORATORI",
        "La màquina, radiografiada.",
        "La matemàtica real de la màquina escurabutxaques corre al teu dispositiu: la trampa del turnover, tres nits davant dels rodets, el joc dels gots del provably-fair. No advertències — els números reals, girant davant teu."
      ],
      [
        "05 · L'HONESTESA",
        "El que no podem bloquejar.",
        "Un altre telèfon. Una VPN de la qual mai hem sentit a parlar. Un restabliment de fàbrica. Les teves pròpies 72 hores. Cap app no pot bloquejar això — qui promet més menteix. 0bet és un mur amb una porta honesta, i la porta té un testimoni."
      ],
      [
        "06 · PRIVACITAT",
        "Res no surt del dispositiu. Gairebé.",
        "Sense comptes, sense analítica, sense anuncis. El comptador, els diners, l'impuls — tot viu al teu telèfon. L'única excepció és el pols del testimoni, i només si l'actives: un batec seudònim — el nombre de dies i l'estat dels escuts. Mai el teu nom, mai les teves apps."
      ]
    ],
    "sub": "0bet bloca casinos al teu iPhone amb el Temps d'ús de l'Apple, tanca la decisió amb clau durant 72 hores i — si vols — mostra en silenci a una persona de confiança si la teva protecció encara és viva.",
    "title": "0bet — zero apostes al dia. L'instrument anti-joc per a iPhone.",
    "witnessLink": "mira una pàgina de testimoni en viu"
  },
  "cs": {
    "desc": "Blokuje kasina na tvém iPhonu vlastním Časem u obrazovky Apple, zámkem na 72 hodin a jedním vybraným člověkem, který vidí tvůj puls. Zdarma, open source, bez účtů. Máma se to dozví.",
    "dlIphone": "PRO IPHONE",
    "dlMac": "PRO MAC",
    "dlNote": "v recenzi — odkazy se probudí, až Apple řekne ano",
    "fine": "zdarma · otevřený kód · bez účtů · bez sledování",
    "footer": "0bet.mom — protože máma by to měla vědět.",
    "h1": "Nula sázek denně.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Otevřený kód.",
    "ossP": "Každý řádek je čitelný: blokovací seznamy, matematika laboratoře, worker svědka. Audituj ho, forkni ho, nebo si prostě ověř, že děláme, co tahle stránka říká.",
    "over": "ANTI-HAZARDNÍ NÁSTROJ",
    "sections": [
      [
        "01 · ŠTÍT",
        "Stroj se přestává otevírat.",
        "Casino aplikace a hazardní weby blokuje Čas u obrazovky Apple a safari obsahový štít — stejný systém, kterému rodiče věří, otočený tvým jediným rozhodnutím. 0bet ho za tebe nemůže vypnout. To je na něm to nejsilnější."
      ],
      [
        "02 · ZÁMEK",
        "72 hodin proti impulsu.",
        "Oslabit ochranu vyžaduje čekací dobu, ne klepnutí. Touha vrcholí v minutách; zámek drží dny. Zeptat se můžeš vždy — odpověď prostě dorazí později, když ji už nepotřebuješ."
      ],
      [
        "03 · SVĚDEK",
        "Máma se to dozví.",
        "Jeden odkaz, jeden člověk, kterého vybereš. Bez aplikace pro něj, bez účtu — tichá stránka ukazuje tvůj čistý den, tvé štíty, tvůj poslední puls. Když ochrana zemře, puls ztichne, a ticho je zpráva. To je ten okamžik, na který slíbili dávat pozor."
      ],
      [
        "04 · LABORATOŘ",
        "Stroj, rentgenový.",
        "Skutečná matematika hracího automatu běží na tvém zařízení: past obratu, tři noci u bubnů, kuličková hra provably-fair. Ne varování — skutečná čísla, točící se před tebou."
      ],
      [
        "05 · POCTIVOST",
        "Co nedokážeme zablokovat.",
        "Jiný telefon. VPN, o které jsme nikdy neslyšeli. Tovární reset. Tvých vlastních 72 hodin. Žádná aplikace tohle nezablokuje — kdo slibuje víc, lže. 0bet je zeď s poctivými dveřmi, a dveře mají svědka."
      ],
      [
        "06 · SOUKROMÍ",
        "Nic neopustí zařízení. Skoro.",
        "Bez účtů, bez analytiky, bez reklam. Počítadlo, peníze, touha — všechno žije v tvém telefonu. Jediná výjimka je puls svědka, a jen pokud ho zapneš: pseudonymní tlukot srdce — počet dní a stav štítů. Nikdy tvé jméno, nikdy tvé aplikace."
      ]
    ],
    "sub": "0bet blokuje kasina na tvém iPhonu Časem u obrazovky Apple, zamkne rozhodnutí na 72 hodin a — pokud chceš — tiše ukazuje jednomu člověku, kterému věříš, jestli tvoje ochrana ještě žije.",
    "title": "0bet — nula sázek denně. Anti-hazardní nástroj pro iPhone.",
    "witnessLink": "podívat se na živou stránku svědka"
  },
  "da": {
    "desc": "Blokér casinoer på din iPhone med Apples egen Skærmtid, en 72-timers lås og én udvalgt person, der ser din puls. Gratis, open source, ingen konti. Mor vil vide det.",
    "dlIphone": "TIL IPHONE",
    "dlMac": "TIL MAC",
    "dlNote": "til gennemgang — linksene vågner, når Apple siger ja",
    "fine": "gratis · open source · ingen konti · ingen sporing",
    "footer": "0bet.mom — fordi mor burde vide det.",
    "h1": "Nul spil om dagen.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Open source.",
    "ossP": "Hver linje er læsbar: blokkeringslisterne, lab-matematikken, vidne-workern. Auditér den, fork den eller tjek bare, at vi gør, hvad denne side siger.",
    "over": "ANTI-SPILVÆRKTØJET",
    "sections": [
      [
        "01 · SKOLDET",
        "Maskinen holder op med at åbne.",
        "Casino-apps og spillesider blokeres af Apples egen Skærmtid og et Safari-indholdsskjold — det samme system, forældre stoler på, vendt af din ene beslutning. 0bet kan ikke slå det fra for dig. Det er det stærkeste ved det."
      ],
      [
        "02 · LÅSEN",
        "72 timer mod impulsen.",
        "At svække beskyttelsen kræver en ventetid, ikke et tryk. Trangen topper på minutter; låsen holder i dage. Du kan altid bede om det — svaret kommer bare senere, når du ikke længere har brug for det."
      ],
      [
        "03 · VIDNET",
        "Mor vil vide det.",
        "Ét link, én person du vælger. Ingen app til dem, ingen konto — en stille side viser din rene dag, dine skjolde, din sidste puls. Hvis beskyttelsen dør, tier pulsen, og stilheden er beskeden. Det er det øjeblik, de har lovet at holde øje med."
      ],
      [
        "04 · LABORATORIET",
        "Maskinen, røntgenfotograferet.",
        "Spilleautomatens rigtige matematik kører på din enhed: omsætningsfælden, tre nætter ved hjulene, provably-fair-koppespillet. Ikke advarsler — de rigtige tal, der snurrer foran dig."
      ],
      [
        "05 · ÆRLIGHEDEN",
        "Hvad vi ikke kan blokere.",
        "En anden telefon. En VPN, vi aldrig har hørt om. En fabriksnulstilling. Dine egne 72 timer. Ingen app kan blokere det — den der lover mere, lyver. 0bet er en mur med en ærlig dør, og døren har et vidne."
      ],
      [
        "06 · PRIVATLIV",
        "Intet forlader enheden. Næsten.",
        "Ingen konti, ingen analyse, ingen reklamer. Tællingen, pengene, trangen — alt lever på din telefon. Den eneste undtagelse er vidnepulsen, og kun hvis du tænder den: en pseudonym hjerterytme — dagens tal og skjoldenes tilstand. Aldrig dit navn, aldrig dine apps."
      ]
    ],
    "sub": "0bet blokerer casinoer på din iPhone med Apples egen Skærmtid, låser beslutningen i 72 timer og viser — hvis du vil — stille for én person, du stoler på, om din beskyttelse stadig lever.",
    "title": "0bet — nul spil om dagen. Anti-spilværktøjet til iPhone.",
    "witnessLink": "se en levende vidneside"
  },
  "de": {
    "desc": "Casinos auf deinem iPhone mit Apples eigener Bildschirmzeit sperren, ein 72-Stunden-Schloss und ein ausgewählter Mensch, der deinen Puls sieht. Kostenlos, Open Source, keine Accounts. Mama wird es wissen.",
    "dlIphone": "FÜRS IPHONE",
    "dlMac": "FÜRS MAC",
    "dlNote": "im Review — die Links wachen auf, sobald Apple ja sagt",
    "fine": "kostenlos · open source · keine accounts · kein tracking",
    "footer": "0bet.mom — weil Mama es wissen soll.",
    "h1": "Null Wetten am Tag.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Open Source.",
    "ossP": "Jede Zeile ist lesbar: die Sperrlisten, die Labor-Mathematik, der Zeugen-Worker. Prüfe sie, forke sie oder vergewissere dich einfach, dass wir tun, was diese Seite sagt.",
    "over": "DAS ANTI-GLÜCKSSPIEL-INSTRUMENT",
    "sections": [
      [
        "01 · DER SCHILD",
        "Die Maschine öffnet nicht mehr.",
        "Casino-Apps und Glücksspielseiten werden von Apples eigener Bildschirmzeit und einem Safari-Inhaltsschild blockiert — dasselbe System, dem Eltern vertrauen, gedreht durch deine eine Entscheidung. 0bet kann es nicht für dich ausschalten. Das ist das Stärkste daran."
      ],
      [
        "02 · DAS SCHLOSS",
        "72 Stunden gegen den Impuls.",
        "Den Schutz zu schwächen braucht eine Wartezeit, nicht einen Tipp. Der Drang gipfelt in Minuten; das Schloss hält tagelang. Fragen kannst du immer — die Antwort kommt nur später, wenn du sie nicht mehr brauchst."
      ],
      [
        "03 · DER ZEUGE",
        "Mama wird es wissen.",
        "Ein Link, ein Mensch, den du wählst. Keine App für sie, kein Account — eine leise Seite zeigt deinen sauberen Tag, deine Schilde, deinen letzten Puls. Stirbt der Schutz, verstummt der Puls, und das Schweigen ist die Nachricht. Genau das ist der Moment, für den sie da sein wollten."
      ],
      [
        "04 · DAS LABOR",
        "Die Maschine, geröntgt.",
        "Die echte Mathematik des Spielautomaten läuft auf deinem Gerät: die Umsatzfalle, drei Nächte an den Walzen, das provably-fair Hütchenspiel. Keine Warnungen — die echten Zahlen, die vor deinen Augen rotieren."
      ],
      [
        "05 · DIE EHRLICHKEIT",
        "Was wir nicht blockieren können.",
        "Ein anderes Telefon. Ein VPN, von dem wir nie gehört haben. Ein Werksreset. Deine eigenen 72 Stunden. Keine App kann das blockieren — wer mehr verspricht, lügt. 0bet ist eine Mauer mit einer ehrlichen Tür, und die Tür hat einen Zeugen."
      ],
      [
        "06 · PRIVATSPHÄRE",
        "Nichts verlässt das Gerät. Fast.",
        "Keine Accounts, keine Analytics, keine Werbung. Der Zähler, das Geld, der Drang — alles lebt auf deinem Telefon. Die eine Ausnahme ist der Zeugen-Puls, und nur wenn du ihn einschaltest: ein pseudonymer Herzschlag — die Tageszahl und der Zustand der Schilde. Nie dein Name, nie deine Apps."
      ]
    ],
    "sub": "0bet sperrt Casinos auf deinem iPhone mit Apples eigener Bildschirmzeit, verriegelt die Entscheidung für 72 Stunden und zeigt — wenn du willst — leise einem Menschen, dem du vertraust, ob dein Schutz noch lebt.",
    "title": "0bet — null Wetten am Tag. Das Anti-Glücksspiel-Instrument fürs iPhone.",
    "witnessLink": "eine live Zeugen-Seite ansehen"
  },
  "el": {
    "desc": "Κλείσε καζίνο στο iPhone σου με τον ίδιο τον Χρόνο Οθόνης της Apple, μια κλειδαριά 72 ωρών και έναν επιλεγμένο άνθρωπο που βλέπει τον παλμό σου. Δωρεάν, ανοιχτός κώδικας, χωρίς λογαριασμούς. Η μαμά θα ξέρει.",
    "dlIphone": "ΓΙΑ IPHONE",
    "dlMac": "ΓΙΑ MAC",
    "dlNote": "υπό εξέταση — οι σύνδεσμοι ενεργοποιούνται όταν η Apple πει ναι",
    "fine": "δωρεάν · ανοιχτός κώδικας · χωρίς λογαριασμούς · χωρίς παρακολούθηση",
    "footer": "0bet.mom — γιατί η μαμά πρέπει να ξέρει.",
    "h1": "Μηδέν στοιχήματα την ημέρα.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Ανοιχτός κώδικας.",
    "ossP": "Κάθε γραμμή διαβάζεται: οι λίστες αποκλεισμού, τα μαθηματικά του εργαστηρίου, ο worker του μάρτυρα. Έλεγξέ τον, κλωνοποίησέ τον ή απλώς βεβαιώσου ότι κάνουμε ό,τι λέει αυτή η σελίδα.",
    "over": "ΤΟ ΕΡΓΑΛΕΙΟ ΚΑΤΑ ΤΩΝ ΤΥΧΕΡΩΝ ΠΑΙΧΝΙΔΙΩΝ",
    "sections": [
      [
        "01 · Η ΑΣΠΙΔΑ",
        "Το μηχάνημα σταματά να ανοίγει.",
        "Οι εφαρμογές καζίνο και οι ιστότοποι τυχερών παιχνιδιών μπλοκάρονται από τον Χρόνο Οθόνης της Apple και μια ασπίδα περιεχομένου Safari — το ίδιο σύστημα που εμπιστεύονται οι γονείς, γυρισμένο από τη μία σου απόφαση. Το 0bet δεν μπορεί να το σβήσει για σένα. Αυτό είναι το πιο δυνατό του."
      ],
      [
        "02 · Η ΚΛΕΙΔΑΡΙΑ",
        "72 ώρες ενάντια στην παρόρμηση.",
        "Το να αποδυναμώσεις την προστασία θέλει αναμονή, όχι ένα πάτημα. Η επιθυμία κορυφώνεται σε λεπτά· η κλειδαριά κρατά μέρες. Μπορείς πάντα να ζητήσεις — η απάντηση απλώς φτάνει αργότερα, όταν δεν τη χρειάζεσαι πια."
      ],
      [
        "03 · Ο ΜΑΡΤΥΡΑΣ",
        "Η μαμά θα ξέρει.",
        "Ένας σύνδεσμος, ένας άνθρωπος που διαλέγεις. Χωρίς εφαρμογή για αυτόν, χωρίς λογαριασμό — μια ήσυχη σελίδα δείχνει την καθαρή σου μέρα, τις ασπίδες σου, τον τελευταίο σου παλμό. Αν η προστασία πεθάνει, ο παλμός σωπαίνει, και η σιωπή είναι το μήνυμα. Αυτή είναι η στιγμή που υποσχέθηκαν να προσέχουν."
      ],
      [
        "04 · ΤΟ ΕΡΓΑΣΤΗΡΙΟ",
        "Το μηχάνημα, σε ακτινογραφία.",
        "Η αληθινή μαθηματική του κουλοχέρη τρέχει στη συσκευή σου: η παγίδα του τζίρου, τρεις νύχτες στους τροχούς, το παιχνίδι με τα ποτήρια του provably-fair. Όχι προειδοποιήσεις — τα αληθινά νούμερα, που γυρίζουν μπροστά σου."
      ],
      [
        "05 · Η ΕΙΛΙΚΡΙΝΕΙΑ",
        "Αυτά που δεν μπορούμε να μπλοκάρουμε.",
        "Ένα άλλο τηλέφωνο. Ένα VPN που δεν έχουμε ακούσει ποτέ. Μια επαναφορά εργοστασιακών ρυθμίσεων. Οι δικές σου 72 ώρες. Καμία εφαρμογή δεν μπορεί να τα μπλοκάρει — όποιος υπόσχεται περισσότερα λέει ψέματα. Το 0bet είναι ένας τοίχος με μια ειλικρινή πόρτα, και η πόρτα έχει έναν μάρτυρα."
      ],
      [
        "06 · ΙΔΙΩΤΙΚΟΤΗΤΑ",
        "Τίποτα δεν φεύγει από τη συσκευή. Σχεδόν.",
        "Χωρίς λογαριασμούς, χωρίς αναλυτικά, χωρίς διαφημίσεις. Ο μετρητής, τα χρήματα, η επιθυμία — όλα ζουν στο τηλέφωνό σου. Η μόνη εξαίρεση είναι ο παλμός του μάρτυρα, και μόνο αν τον ενεργοποιήσεις: ένας ψευδώνυμος χτύπος καρδιάς — ο αριθμός των ημερών και η κατάσταση των ασπίδων. Ποτέ το όνομά σου, ποτέ οι εφαρμογές σου."
      ]
    ],
    "sub": "Το 0bet κλείνει καζίνο στο iPhone σου με τον Χρόνο Οθόνης της Apple, κλειδώνει την απόφαση για 72 ώρες και — αν θέλεις — δείχνει σιωπηλά σε έναν άνθρωπο που εμπιστεύεσαι αν η προστασία σου είναι ακόμα ζωντανή.",
    "title": "0bet — μηδέν στοιχήματα την ημέρα. Το εργαλείο κατά των τυχερών παιχνιδιών για iPhone.",
    "witnessLink": "δες μια ζωντανή σελίδα μάρτυρα"
  },
  "en": {
    "desc": "Block casinos on your iPhone with Apple's own Screen Time, a 72-hour lock, and one chosen person who sees your pulse. Free, open source, no accounts. Mom will know.",
    "dlIphone": "FOR IPHONE",
    "dlMac": "FOR MAC",
    "dlNote": "in review — the links wake up when Apple says yes",
    "fine": "free · open source · no accounts · no tracking",
    "footer": "0bet.mom — because mom should know.",
    "h1": "Zero bets a day.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Open source.",
    "ossP": "Every line is readable: the blocking lists, the lab math, the witness worker. Audit it, fork it, or just check that we do what this page says.",
    "over": "THE ANTI-GAMBLING INSTRUMENT",
    "sections": [
      [
        "01 · THE SHIELD",
        "The machine stops opening.",
        "Casino apps and gambling sites are blocked by Apple's own Screen Time and a Safari content shield — the same system parents trust, turned by your one decision. 0bet cannot switch it off for you. That is the strongest thing about it."
      ],
      [
        "02 · THE LOCK",
        "72 hours against the impulse.",
        "Weakening the protection takes a waiting period, not a tap. The urge peaks in minutes; the lock holds for days. You can always ask — the answer just arrives later, when you no longer need it."
      ],
      [
        "03 · THE WITNESS",
        "Mom will know.",
        "One link, one person you choose. No app for them, no account — a quiet page shows your clean day, your shields, your last pulse. If the protection dies, the pulse falls silent, and silence is the message. That is the moment they promised to care about."
      ],
      [
        "04 · THE LAB",
        "The machine, x-rayed.",
        "The slot machine's real math runs on your device: the turnover trap, three nights at the reels, the provably-fair shell game. Not warnings — the actual numbers, spinning in front of you."
      ],
      [
        "05 · THE HONESTY",
        "What we cannot block.",
        "Another phone. A VPN we have never heard of. A factory reset. Your own 72 hours. No app can block these — whoever promises more is lying. 0bet is a wall with an honest door, and the door has a witness."
      ],
      [
        "06 · PRIVACY",
        "Nothing leaves the device. Almost.",
        "No accounts, no analytics, no ads. The count, the money, the urge — everything lives on your phone. The one exception is the witness pulse, and only if you switch it on: a pseudonymous heartbeat — the day count and the state of the shields. Never your name, never your apps."
      ]
    ],
    "sub": "0bet blocks casinos on your iPhone with Apple's own Screen Time, locks the decision for 72 hours, and — if you want — quietly shows one person you trust whether your protection is still alive.",
    "title": "0bet — zero bets a day. The anti-gambling instrument for iPhone.",
    "witnessLink": "see a live witness page"
  },
  "es": {
    "desc": "Bloquea casinos en tu iPhone con el Tiempo en pantalla de Apple, un cerrojo de 72 horas y una persona elegida que ve tu pulso. Gratis, open source, sin cuentas. Mamá lo sabrá.",
    "dlIphone": "PARA IPHONE",
    "dlMac": "PARA MAC",
    "dlNote": "en revisión — los enlaces despiertan cuando Apple diga sí",
    "fine": "gratis · código abierto · sin cuentas · sin rastreo",
    "footer": "0bet.mom — porque mamá debería saberlo.",
    "h1": "Cero apuestas al día.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Código abierto.",
    "ossP": "Cada línea es legible: las listas de bloqueo, la matemática del laboratorio, el worker del testigo. Audítalo, hazle fork o simplemente comprueba que hacemos lo que esta página dice.",
    "over": "EL INSTRUMENTO CONTRA EL JUEGO",
    "sections": [
      [
        "01 · EL ESCUDO",
        "La máquina deja de abrirse.",
        "Las apps de casino y las webs de apuestas quedan bloqueadas por el Tiempo en pantalla de Apple y un escudo de contenido Safari — el mismo sistema en el que confían los padres, girado por tu única decisión. 0bet no puede apagarlo por ti. Eso es lo más fuerte que tiene."
      ],
      [
        "02 · EL CERROJO",
        "72 horas contra el impulso.",
        "Debilitar la protección exige una espera, no un toque. El impulso culmina en minutos; el cerrojo aguanta días. Siempre puedes pedirlo — la respuesta simplemente llega después, cuando ya no la necesitas."
      ],
      [
        "03 · EL TESTIGO",
        "Mamá lo sabrá.",
        "Un enlace, una persona que eliges. Sin app para ella, sin cuenta — una página silenciosa muestra tu día limpio, tus escudos, tu último pulso. Si la protección muere, el pulso calla, y el silencio es el mensaje. Ese es el momento en el que prometieron estar."
      ],
      [
        "04 · EL LABORATORIO",
        "La máquina, radiografiada.",
        "La matemática real de la tragaperras corre en tu dispositivo: la trampa del turnover, tres noches ante los rodillos, el juego de los cubiletes del provably-fair. No advertencias — los números reales, girando delante de ti."
      ],
      [
        "05 · LA HONESTIDAD",
        "Lo que no podemos bloquear.",
        "Otro teléfono. Una VPN de la que nunca oímos hablar. Un reseteo de fábrica. Tus propias 72 horas. Ninguna app puede bloquear eso — quien promete más miente. 0bet es un muro con una puerta honesta, y la puerta tiene un testigo."
      ],
      [
        "06 · PRIVACIDAD",
        "Nada sale del dispositivo. Casi.",
        "Sin cuentas, sin analítica, sin anuncios. El contador, el dinero, el impulso — todo vive en tu teléfono. La única excepción es el pulso del testigo, y solo si lo activas: un latido seudónimo — el número de días y el estado de los escudos. Nunca tu nombre, nunca tus apps."
      ]
    ],
    "sub": "0bet bloquea casinos en tu iPhone con el Tiempo en pantalla de Apple, cierra la decisión con llave durante 72 horas y — si quieres — muestra en silencio a una persona de confianza si tu protección sigue viva.",
    "title": "0bet — cero apuestas al día. El instrumento anti-juego para iPhone.",
    "witnessLink": "ver una página de testigo en vivo"
  },
  "fi": {
    "desc": "Estä kasinot iPhonessasi Applen omalla Ruutuajalla, 72 tunnin lukolla ja yhdellä valitulla ihmisellä, joka näkee pulssisi. Ilmainen, avoin lähdekoodi, ei tilejä. Äiti tulee tietämään.",
    "dlIphone": "IPHONELLE",
    "dlMac": "MACILLE",
    "dlNote": "arvioinnissa — linkit heräävät, kun Apple sanoo kyllä",
    "fine": "ilmainen · avoin lähdekoodi · ei tilejä · ei seurantaa",
    "footer": "0bet.mom — koska äidin pitäisi tietää.",
    "h1": "Nolla vetoa päivässä.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Avoin lähdekoodi.",
    "ossP": "Jokainen rivi on luettavissa: estolistat, labran matematiikka, todistajan worker. Auditoi se, forkkaa se tai tarkista vain, että teemme mitä tämä sivu sanoo.",
    "over": "UHKAPELIEN VASTAINEN TYÖKALU",
    "sections": [
      [
        "01 · KILPI",
        "Kone ei enää avaudu.",
        "Kasinosovellukset ja uhkapelisivustot estää Applen oma Ruutuaika ja Safarin sisältökilpi — sama järjestelmä, johon vanhemmat luottavat, sinun yhdellä päätökselläsi käännettynä. 0bet ei voi sammuttaa sitä puolestasi. Se on sen vahvin puoli."
      ],
      [
        "02 · LUKKO",
        "72 tuntia impulssia vastaan.",
        "Suojauksen heikentäminen vaatii odotusajan, ei napautusta. Himo huipentuu minuuteissa; lukko kestää päiviä. Pyytää voi aina — vastaus vain saapuu myöhemmin, kun et sitä enää tarvitse."
      ],
      [
        "03 · TODISTAJA",
        "Äiti tulee tietämään.",
        "Yksi linkki, yksi valitsemasi ihminen. Ei sovellusta heille, ei tiliä — hiljainen sivu näyttää puhtaan päiväsi, kilpesi, viimeisimmän pulssisi. Jos suojaus kuolee, pulssi vaikenee, ja hiljaisuus on viesti. Se on se hetki, jonka he lupasivat huomata."
      ],
      [
        "04 · LABRA",
        "Kone, röntgenkuvattuna.",
        "Kolikkopelin todellinen matematiikka pyörii laitteellasi: kierrätysansa, kolme yötä rullien ääressä, provably-fair-kuplapeli. Ei varoituksia — todelliset numerot pyörimässä edessäsi."
      ],
      [
        "05 · REHELLISYYS",
        "Mitä emme voi estää.",
        "Toinen puhelin. VPN, josta emme ole koskaan kuulleet. Tehdasasetusten palautus. Omat 72 tuntiasi. Mikään sovellus ei voi estää näitä — joka lupaa enemmän, valehtelee. 0bet on muuri, jossa on rehellinen ovi, ja ovella on todistaja."
      ],
      [
        "06 · YKSITYISYYS",
        "Mikään ei lähde laitteelta. Melkein.",
        "Ei tilejä, ei analytiikkaa, ei mainoksia. Laskenta, raha, himo — kaikki elää puhelimessasi. Ainoa poikkeus on todistajan pulssi, ja vain jos kytket sen päälle: pseudonyminen syke — päivien määrä ja kilpien tila. Ei koskaan nimeäsi, ei koskaan sovelluksiasi."
      ]
    ],
    "sub": "0bet estää kasinot iPhonessasi Applen omalla Ruutuajalla, lukitsee päätöksen 72 tunniksi ja näyttää — jos haluat — hiljaa yhdelle luotetulle ihmiselle, onko suojauksesi vielä elossa.",
    "title": "0bet — nolla vetoa päivässä. Uhkapelien vastainen työkalu iPhonelle.",
    "witnessLink": "katso elävä todistajasivu"
  },
  "fr": {
    "desc": "Bloque les casinos sur ton iPhone avec le Temps d'écran d'Apple, un verrou de 72 heures et une personne choisie qui voit ton pouls. Gratuit, open source, sans compte. Maman le saura.",
    "dlIphone": "POUR IPHONE",
    "dlMac": "POUR MAC",
    "dlNote": "en révision — les liens s'activent quand Apple dit oui",
    "fine": "gratuit · open source · sans compte · sans tracking",
    "footer": "0bet.mom — parce que maman devrait savoir.",
    "h1": "Zéro pari par jour.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Open source.",
    "ossP": "Chaque ligne est lisible : les listes de blocage, les maths du labo, le worker du témoin. Audite-le, forke-le ou vérifie simplement que nous faisons ce que cette page dit.",
    "over": "L'INSTRUMENT ANTI-CASINO",
    "sections": [
      [
        "01 · LE BOUCLIER",
        "La machine ne s'ouvre plus.",
        "Les apps de casino et les sites de jeux d'argent sont bloqués par le Temps d'écran d'Apple et un bouclier de contenu Safari — le même système auquel les parents font confiance, retourné par ta seule décision. 0bet ne peut pas l'éteindre à ta place. C'est sa plus grande force."
      ],
      [
        "02 · LE VERROU",
        "72 heures contre l'impulsion.",
        "Affaiblir la protection demande un délai, pas un tap. L'envie culmine en minutes ; le verrou tient des jours. Tu peux toujours demander — la réponse arrive juste plus tard, quand tu n'en as plus besoin."
      ],
      [
        "03 · LE TÉMOIN",
        "Maman le saura.",
        "Un lien, une personne que tu choisis. Pas d'app pour elle, pas de compte — une page silencieuse montre ta journée propre, tes boucliers, ton dernier pouls. Si la protection meurt, le pouls se tait, et le silence est le message. C'est exactement le moment où ils ont promis d'être là."
      ],
      [
        "04 · LE LABO",
        "La machine, radiographiée.",
        "La vraie mathématique de la machine à sous tourne sur ton appareil : le piège du turnover, trois nuits aux rouleaux, la bonneteau du provably-fair. Pas des avertissements — les vrais chiffres, qui tournent devant toi."
      ],
      [
        "05 · L'HONNÊTETÉ",
        "Ce que nous ne pouvons pas bloquer.",
        "Un autre téléphone. Un VPN dont nous n'avons jamais entendu parler. Une réinitialisation d'usine. Tes propres 72 heures. Aucune app ne peut bloquer ça — qui promet plus ment. 0bet est un mur avec une porte honnête, et la porte a un témoin."
      ],
      [
        "06 · VIE PRIVÉE",
        "Rien ne quitte l'appareil. Presque.",
        "Pas de comptes, pas d'analytics, pas de pubs. Le compteur, l'argent, l'envie — tout vit sur ton téléphone. La seule exception est le pouls du témoin, et seulement si tu l'actives : un battement de cœur pseudonyme — le nombre de jours et l'état des boucliers. Jamais ton nom, jamais tes apps."
      ]
    ],
    "sub": "0bet bloque les casinos sur ton iPhone avec le Temps d'écran d'Apple, verrouille la décision pour 72 heures et — si tu veux — montre discrètement à une personne de confiance si ta protection est encore vivante.",
    "title": "0bet — zéro pari par jour. L'instrument anti-casino pour iPhone.",
    "witnessLink": "voir une page témoin en direct"
  },
  "he": {
    "desc": "חסום קזינו באייפון שלך עם זמן המסך של אפל עצמה, מנעול של 72 שעות ואדם נבחר אחד שרואה את הדופק שלך. חינם, קוד פתוח, בלי חשבונות. אמא תדע.",
    "dlIphone": "לאייפון",
    "dlMac": "ל-MAC",
    "dlNote": "בבדיקה — הקישורים יתעוררו כשאפל תאמר כן",
    "fine": "חינם · קוד פתוח · בלי חשבונות · בלי מעקב",
    "footer": "0bet.mom — כי אמא צריכה לדעת.",
    "h1": "אפס הימורים ביום.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "קוד פתוח.",
    "ossP": "כל שורה קריאה: רשימות החסימה, מתמטיקת המעבדה, ה-worker של העד. בדוק אותו, עשה fork, או פשוט ודא שאנחנו עושים מה שהדף הזה אומר.",
    "over": "המכשיר נגד ההימורים",
    "sections": [
      [
        "01 · המגן",
        "המכונה מפסיקה להיפתח.",
        "אפליקציות קזינו ואתרי הימורים נחסמים על ידי זמן המסך של אפל ומגן תוכן של ספארי — אותה מערכת שהורים סומכים עליה, הפוכה על ידי ההחלטה האחת שלך. 0bet לא יכול לכבות אותה בשבילך. זה הדבר החזק בו."
      ],
      [
        "02 · המנעול",
        "72 שעות נגד הדחף.",
        "להחליש את ההגנה דורש זמן המתנה, לא הקשה. הדחף מגיע לשיא בדקות; המנעול מחזיק ימים. תמיד אפשר לבקש — התשובה פשוט מגיעה מאוחר יותר, כשכבר לא צריך אותה."
      ],
      [
        "03 · העד",
        "אמא תדע.",
        "קישור אחד, אדם אחד שאתה בוחר. בלי אפליקציה בשבילו, בלי חשבון — דף שקט מראה את היום הנקי שלך, את המגנים, את הדופק האחרון. אם ההגנה מתה, הדופק שותק, והשקט הוא המסר. זה הרגע שהם הבטיחו לשים לב אליו."
      ],
      [
        "04 · המעבדה",
        "המכונה, בצילום רנטגן.",
        "המתמטיקה האמיתית של מכונת המזל רצה על המכשיר שלך: מלכודת המחזור, שלושה לילות על הגלגלים, משחק שלושת הכוסות של provably-fair. לא אזהרות — המספרים האמיתיים, מסתובבים מולך."
      ],
      [
        "05 · היושר",
        "מה שאנחנו לא יכולים לחסום.",
        "טלפון אחר. VPN שמעולם לא שמענו עליו. איפוס להגדרות יצרן. 72 השעות שלך עצמך. שום אפליקציה לא יכולה לחסום את אלה — מי שמבטיח יותר משקר. 0bet הוא חומה עם דלת ישרה, ולדלת יש עד."
      ],
      [
        "06 · פרטיות",
        "שום דבר לא יוצא מהמכשיר. כמעט.",
        "בלי חשבונות, בלי אנליטיקה, בלי פרסומות. הספירה, הכסף, הדחף — הכל חי בטלפון שלך. היוצא מהכלל היחיד הוא דופק העד, ורק אם תפעיל אותו: פעימת לב אנונימית — מספר הימים ומצב המגנים. אף פעם לא השם שלך, אף פעם לא האפליקציות שלך."
      ]
    ],
    "sub": "0bet חוסם קזינו באייפון שלך עם זמן המסך של אפל, נועל את ההחלטה ל-72 שעות ו — אם תרצה — מראה בשקט לאדם אחד שאתה סומך עליו אם ההגנה שלך עוד חיה.",
    "title": "0bet — אפס הימורים ביום. המכשיר נגד ההימורים לאייפון.",
    "witnessLink": "צפה בדף עד חי"
  },
  "hi": {
    "desc": "अपने iPhone पर कैसीनो को Apple के अपने स्क्रीन टाइम से ब्लॉक करें, 72 घंटे का ताला और एक चुना हुआ व्यक्ति जो आपकी नब्ज देखता है। मुफ्त, ओपन सोर्स, बिना अकाउंट। माँ को पता चल जाएगा।",
    "dlIphone": "IPHONE के लिए",
    "dlMac": "MAC के लिए",
    "dlNote": "समीक्षा में — Apple की हाँ मिलते ही लिंक जाग जाएँगे",
    "fine": "मुफ्त · ओपन सोर्स · बिना अकाउंट · बिना ट्रैकिंग",
    "footer": "0bet.mom — क्योंकि माँ को पता होना चाहिए।",
    "h1": "दिन में शून्य दांव।",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "ओपन सोर्स।",
    "ossP": "हर लाइन पढ़ी जा सकती है: ब्लॉक लिस्ट, लैब का गणित, गवाह का worker। इसे ऑडिट करें, फोर्क करें, या बस जांच लें कि हम वही करते हैं जो यह पेज कहता है।",
    "over": "जुआ-विरोधी साधन",
    "sections": [
      [
        "01 · ढाल",
        "मशीन खुलना बंद कर देती है।",
        "कैसीनो ऐप्स और जुआ साइटें Apple के अपने स्क्रीन टाइम और Safari कंटेंट शील्ड से ब्लॉक होती हैं — वही सिस्टम जिस पर माता-पिता भरोसा करते हैं, आपके एक फैसले से पलटा हुआ। 0bet इसे आपके लिए बंद नहीं कर सकता। यही इसकी सबसे बड़ी ताकत है।"
      ],
      [
        "02 · ताला",
        "आवेग के खिलाफ 72 घंटे।",
        "सुरक्षा कमजोर करने के लिए प्रतीक्षा चाहिए, एक टैप नहीं। ललक मिनटों में चरम पर होती है; ताला दिनों तक टिकता है। आप हमेशा मांग सकते हैं — जवाब बस बाद में आता है, जब आपको उसकी जरूरत नहीं रहती।"
      ],
      [
        "03 · गवाह",
        "माँ को पता चल जाएगा।",
        "एक लिंक, एक व्यक्ति जिसे आप चुनते हैं। उनके लिए कोई ऐप नहीं, कोई अकाउंट नहीं — एक शांत पेज आपका साफ दिन, आपकी ढालें, आपकी आखिरी नब्ज दिखाता है। अगर सुरक्षा मर जाती है, नब्ज खामोश हो जाती है, और खामोशी ही संदेश है। यही वह पल है जिसका वादा उन्होंने किया था।"
      ],
      [
        "04 · प्रयोगशाला",
        "मशीन, एक्स-रे में।",
        "स्लॉट मशीन का असली गणित आपके डिवाइस पर चलता है: टर्नओवर का जाल, रीलों पर तीन रातें, provably-fair का तीन-कप वाला खेल। चेतावनियां नहीं — असली नंबर, आपके सामने घूमते हुए।"
      ],
      [
        "05 · ईमानदारी",
        "जो हम ब्लॉक नहीं कर सकते।",
        "दूसरा फोन। एक VPN जिसके बारे में हमने कभी नहीं सुना। फैक्टरी रीसेट। आपके अपने 72 घंटे। कोई ऐप इन्हें ब्लॉक नहीं कर सकता — जो ज्यादा वादा करे वह झूठ बोल रहा है। 0bet एक ईमानदार दरवाजे वाली दीवार है, और दरवाजे के पास एक गवाह है।"
      ],
      [
        "06 · निजता",
        "कुछ भी डिवाइस नहीं छोड़ता। लगभग।",
        "कोई अकाउंट नहीं, कोई एनालिटिक्स नहीं, कोई विज्ञापन नहीं। गिनती, पैसा, ललक — सब आपके फोन में रहता है। एकमात्र अपवाद गवाह की नब्ज है, और वह भी सिर्फ अगर आप चालू करें: एक छद्म नाम की धड़कन — दिनों की संख्या और ढालों की स्थिति। कभी आपका नाम नहीं, कभी आपके ऐप्स नहीं।"
      ]
    ],
    "sub": "0bet आपके iPhone पर कैसीनो को Apple के स्क्रीन टाइम से ब्लॉक करता है, फैसले को 72 घंटे के लिए बंद करता है और — अगर आप चाहें — चुपचाप एक भरोसेमंद व्यक्ति को दिखाता है कि आपकी सुरक्षा अभी भी जीवित है या नहीं।",
    "title": "0bet — दिन में शून्य दांव. iPhone के लिए जुआ-विरोधी साधन.",
    "witnessLink": "लाइव गवाह पेज देखें"
  },
  "hr": {
    "desc": "Blokira kazina na tvom iPhoneu Appleovim vlastitim Vremenom zaslona, bravom od 72 sata i jednom odabranom osobom koja vidi tvoj puls. Besplatno, open source, bez računa. Mama će znati.",
    "dlIphone": "ZA IPHONE",
    "dlMac": "ZA MAC",
    "dlNote": "na pregledu — poveznice se bude kad Apple kaže da",
    "fine": "besplatno · otvoreni kod · bez računa · bez praćenja",
    "footer": "0bet.mom — jer mama bi trebala znati.",
    "h1": "Nula oklada dnevno.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Otvoreni kod.",
    "ossP": "Svaka je linija čitljiva: popisi blokiranja, matematika laboratorija, worker svjedoka. Audiraj ga, forkaj ga ili jednostavno provjeri da radimo što ova stranica kaže.",
    "over": "ANTI-KOCKARSKI INSTRUMENT",
    "sections": [
      [
        "01 · ŠTIT",
        "Stroj se prestaje otvarati.",
        "Casino aplikacije i kockarske stranice blokira Vrijeme zaslona Apple i safari sadržajni štit — isti sustav kojem roditelji vjeruju, okrenut tvojom jedinom odlukom. 0bet ga ne može isključiti umjesto tebe. To je najjače na njemu."
      ],
      [
        "02 · BRAVA",
        "72 sata protiv impulsa.",
        "Oslabiti zaštitu zahtijeva čekanje, ne dodir. Žudnja vrhuncem u minutama; brava drži danima. Pitati uvijek možeš — odgovor jednostavno stiže kasnije, kad ti više ne treba."
      ],
      [
        "03 · SVJEDOK",
        "Mama će znati.",
        "Jedna poveznica, jedna osoba koju izabereš. Bez aplikacije za nju, bez računa — tihu stranicu pokazuje tvoj čisti dan, tvoje štitove, tvoj zadnji puls. Ako zaštita umre, puls utihne, a tišina je poruka. To je trenutak na koji su obećali paziti."
      ],
      [
        "04 · LABORATORIJ",
        "Stroj, rendgenskog snimka.",
        "Prava matematika automata radi na tvom uređaju: zamka prometa, tri noći uz bubnjeve, igra tri čaše provably-fair. Ne upozorenja — pravi brojevi, vrte se pred tobom."
      ],
      [
        "05 · POŠTENJE",
        "Što ne možemo blokirati.",
        "Drugi telefon. VPN o kojem nikad nismo čuli. Tvornički reset. Tvojih vlastitih 72 sata. Nijedna aplikacija to ne može blokirati — tko obećava više, laže. 0bet je zid s poštenim vratima, a vrata imaju svjedoka."
      ],
      [
        "06 · PRIVATNOST",
        "Ništa ne napušta uređaj. Gotovo.",
        "Bez računa, bez analitike, bez reklama. Brojač, novac, žudnja — sve živi u tvom telefonu. Jedini izuzetak je puls svjedoka, i samo ako ga uključiš: pseudonimni otkucaj srca — broj dana i stanje štitova. Nikad tvoje ime, nikad tvoje aplikacije."
      ]
    ],
    "sub": "0bet blokira kazina na tvom iPhoneu Vremenom zaslona Apple, zaključava odluku na 72 sata i — ako želiš — tiho pokazuje jednoj osobi kojoj vjeruješ je li tvoja zaštita još živa.",
    "title": "0bet — nula oklada dnevno. Anti-kockarski instrument za iPhone.",
    "witnessLink": "pogledaj živu stranicu svjedoka"
  },
  "hu": {
    "desc": "Blokkold a kaszinókat az iPhone-odon az Apple saját Képernyőidejével, egy 72 órás zárral és egy kiválasztott emberrel, aki látja a pulzusod. Ingyenes, nyílt forráskódú, fiókok nélkül. Anya tudni fogja.",
    "dlIphone": "IPHONE-RA",
    "dlMac": "MAC-RE",
    "dlNote": "felülvizsgálat alatt — a linkek akkor ébrednek, amikor az Apple igent mond",
    "fine": "ingyenes · nyílt forráskódú · fiókok nélkül · nyomon követés nélkül",
    "footer": "0bet.mom — mert anyának tudnia kellene.",
    "h1": "Nulla fogadás naponta.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Nyílt forráskód.",
    "ossP": "Minden sor olvasható: a blokkolási listák, a labor matematikája, a tanú workere. Auditáld, forkold, vagy csak győződj meg róla, hogy azt tesszük, amit ez az oldal mond.",
    "over": "A SZERENCSEJÁTÉK-ELLENES ESZKÖZ",
    "sections": [
      [
        "01 · A PAJZS",
        "A gép többé nem nyílik meg.",
        "A kaszinóappokat és szerencsejáték-oldalakat az Apple saját Képernyőideje és egy Safari tartalompajzs blokkolja — ugyanaz a rendszer, amelyben a szülők bíznak, a te egyetlen döntéseddel megfordítva. A 0bet nem tudja helyetted kikapcsolni. Ez a legerősebb benne."
      ],
      [
        "02 · A ZÁR",
        "72 óra az impulzus ellen.",
        "A védelem gyengítéséhez várakozási idő kell, nem egy koppintás. A vágy percek alatt tetőzik; a zár napokig tart. Kérdezni mindig lehet — a válasz csak később érkezik, amikor már nincs rá szükséged."
      ],
      [
        "03 · A TANÚ",
        "Anya tudni fogja.",
        "Egy link, egy ember, akit te választasz. Nekik nincs app, nincs fiók — egy csendes oldal mutatja a tiszta napod, a pajzsaid, az utolsó pulzusod. Ha a védelem meghal, a pulzus elhallgat, és a csend az üzenet. Ez az a pillanat, amelyre ígéretet tettek."
      ],
      [
        "04 · A LABOR",
        "A gép, röntgenen.",
        "A nyerőgép valódi matematikája a készülékeden fut: a forgalom-csapda, három éjszaka a tárcsáknál, a provably-fair kupakos játék. Nem figyelmeztetések — a valódi számok, előtted pörögve."
      ],
      [
        "05 · A ŐSZINTESÉG",
        "Amit nem tudunk blokkolni.",
        "Egy másik telefon. Egy VPN, amelyről sosem hallottunk. Egy gyári visszaállítás. A saját 72 órád. Egyetlen app sem tudja ezeket blokkolni — aki többet ígér, hazudik. A 0bet egy fal egy becsületes ajtóval, és az ajtónak tanúja van."
      ],
      [
        "06 · ADATVÉDELEM",
        "Semmi nem hagyja el a készüléket. Majdnem.",
        "Nincsenek fiókok, nincs analitika, nincsenek hirdetések. A számláló, a pénz, a vágy — minden a telefonodon él. Az egyetlen kivétel a tanú pulzusa, és csak ha bekapcsolod: egy álneves szívverés — a napok száma és a pajzsok állapota. Soha a neved, soha az appjaid."
      ]
    ],
    "sub": "A 0bet blokkolja a kaszinókat az iPhone-odon az Apple saját Képernyőidejével, 72 órára zárolja a döntést, és — ha akarod — csendben megmutatja egyetlen megbízható embernek, hogy a védelmed még él-e.",
    "title": "0bet — nulla fogadás naponta. A szerencsejáték-ellenes eszköz iPhone-ra.",
    "witnessLink": "nézz meg egy élő tanúoldalt"
  },
  "id": {
    "desc": "Blokir kasino di iPhone-mu dengan Durasi Layar milik Apple, gembok 72 jam, dan satu orang pilihan yang melihat denyutmu. Gratis, open source, tanpa akun. Mama akan tahu.",
    "dlIphone": "UNTUK IPHONE",
    "dlMac": "UNTUK MAC",
    "dlNote": "dalam peninjauan — tautan aktif saat Apple menyetujui",
    "fine": "gratis · open source · tanpa akun · tanpa pelacakan",
    "footer": "0bet.mom — karena mama harus tahu.",
    "h1": "Nol taruhan sehari.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Open source.",
    "ossP": "Setiap baris bisa dibaca: daftar blokir, matematika lab, worker saksi. Audit, fork, atau cukup periksa bahwa kami melakukan apa yang halaman ini katakan.",
    "over": "INSTRUMEN ANTI-JUDI",
    "sections": [
      [
        "01 · PERISAI",
        "Mesin berhenti terbuka.",
        "Aplikasi kasino dan situs judi diblokir oleh Durasi Layar milik Apple dan perisai konten Safari — sistem yang sama yang dipercaya orang tua, diputar oleh satu keputusanmu. 0bet tidak bisa mematikannya untukmu. Itulah yang paling kuat darinya."
      ],
      [
        "02 · GEMBOK",
        "72 jam melawan impuls.",
        "Melemahkan perlindungan butuh masa tunggu, bukan satu ketukan. Dorongan itu memuncak dalam hitungan menit; gembok bertahan berhari-hari. Kamu selalu bisa meminta — jawabannya hanya datang belakangan, saat kamu sudah tidak membutuhkannya."
      ],
      [
        "03 · SAKSI",
        "Mama akan tahu.",
        "Satu tautan, satu orang yang kamu pilih. Tanpa aplikasi untuk mereka, tanpa akun — halaman hening menampilkan harimu yang bersih, perisaimu, denyut terakhirmu. Jika perlindungan mati, denyut terdiam, dan keheningan adalah pesannya. Itulah momen yang mereka janjikan untuk peduli."
      ],
      [
        "04 · LAB",
        "Mesin, dirontgen.",
        "Matematika asli mesin slot berjalan di perangkatmu: jebakan turnover, tiga malam di gulungan, permainan tiga cangkir provably-fair. Bukan peringatan — angka-angka asli, berputar di depanmu."
      ],
      [
        "05 · KEJUJURAN",
        "Yang tidak bisa kami blokir.",
        "Ponsel lain. VPN yang belum pernah kami dengar. Reset pabrik. 72 jam milikmu sendiri. Tidak ada aplikasi yang bisa memblokir ini — siapa pun yang menjanjikan lebih sedang berbohong. 0bet adalah tembok dengan pintu yang jujur, dan pintunya punya saksi."
      ],
      [
        "06 · PRIVASI",
        "Tidak ada yang meninggalkan perangkat. Hampir.",
        "Tanpa akun, tanpa analitik, tanpa iklan. Hitungan, uang, dorongan — semuanya hidup di ponselmu. Satu-satunya pengecualian adalah denyut saksi, dan hanya jika kamu menyalakannya: detak jantung pseudonim — jumlah hari dan keadaan perisai. Tidak pernah namamu, tidak pernah aplikasimu."
      ]
    ],
    "sub": "0bet memblokir kasino di iPhone-mu dengan Durasi Layar milik Apple, mengunci keputusan selama 72 jam, dan — kalau kamu mau — diam-diam menunjukkan kepada satu orang yang kamu percaya apakah perlindunganmu masih hidup.",
    "title": "0bet — nol taruhan sehari. Instrumen anti-judi untuk iPhone.",
    "witnessLink": "lihat halaman saksi langsung"
  },
  "it": {
    "desc": "Blocca i casinò sul tuo iPhone con Tempo di utilizzo di Apple, un lucchetto di 72 ore e una persona scelta che vede il tuo polso. Gratis, open source, senza account. La mamma lo saprà.",
    "dlIphone": "PER IPHONE",
    "dlMac": "PER MAC",
    "dlNote": "in revisione — i link si attivano quando Apple dice sì",
    "fine": "gratis · open source · senza account · senza tracking",
    "footer": "0bet.mom — perché la mamma dovrebbe saperlo.",
    "h1": "Zero scommesse al giorno.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Open source.",
    "ossP": "Ogni riga è leggibile: le liste di blocco, la matematica del laboratorio, il worker del testimone. Verificalo, forkalo o controlla semplicemente che facciamo ciò che questa pagina dice.",
    "over": "LO STRUMENTO CONTRO IL GIOCO D'AZZARDO",
    "sections": [
      [
        "01 · LO SCUDO",
        "La macchina smette di aprirsi.",
        "Le app di casinò e i siti di scommesse sono bloccati da Tempo di utilizzo di Apple e da uno scudo di contenuti Safari — lo stesso sistema di cui si fidano i genitori, ruotato dalla tua unica decisione. 0bet non può spegnerlo per te. È la sua forza più grande."
      ],
      [
        "02 · IL LUCCHETTO",
        "72 ore contro l'impulso.",
        "Indebolire la protezione richiede un'attesa, non un tap. L'impulso arriva al picco in minuti; il lucchetto tiene per giorni. Puoi sempre chiedere — la risposta arriva solo più tardi, quando non ti serve più."
      ],
      [
        "03 · IL TESTIMONE",
        "La mamma lo saprà.",
        "Un link, una persona che scegli. Nessuna app per lei, nessun account — una pagina silenziosa mostra il tuo giorno pulito, i tuoi scudi, il tuo ultimo polso. Se la protezione muore, il polso tace, e il silenzio è il messaggio. Quello è il momento in cui hanno promesso di esserci."
      ],
      [
        "04 · IL LABORATORIO",
        "La macchina, ai raggi x.",
        "La matematica vera della slot machine gira sul tuo dispositivo: la trappola del turnover, tre notti ai rulli, il gioco delle tre carte del provably-fair. Non avvertimenti — i numeri veri, che girano davanti a te."
      ],
      [
        "05 · L'ONESTÀ",
        "Cosa non possiamo bloccare.",
        "Un altro telefono. Una VPN di cui non abbiamo mai sentito parlare. Un ripristino di fabbrica. Le tue stesse 72 ore. Nessuna app può bloccare queste cose — chi promette di più mente. 0bet è un muro con una porta onesta, e la porta ha un testimone."
      ],
      [
        "06 · PRIVACY",
        "Niente lascia il dispositivo. Quasi.",
        "Nessun account, nessuna analytics, nessuna pubblicità. Il conteggio, i soldi, l'impulso — tutto vive sul tuo telefono. L'unica eccezione è il polso del testimone, e solo se lo attivi: un battito pseudonimo — il numero del giorno e lo stato degli scudi. Mai il tuo nome, mai le tue app."
      ]
    ],
    "sub": "0bet blocca i casinò sul tuo iPhone con Tempo di utilizzo di Apple, serra la decisione per 72 ore e — se vuoi — mostra in silenzio a una persona di fiducia se la tua protezione è ancora viva.",
    "title": "0bet — zero scommesse al giorno. Lo strumento anti-gioco per iPhone.",
    "witnessLink": "vedi una pagina testimone dal vivo"
  },
  "ja": {
    "desc": "Apple純正のスクリーンタイムでiPhoneのカジノをブロック。72時間のロックと、あなたの鼓動を見守る選んだひとり。無料、オープンソース、アカウント不要。お母さんに知られる。",
    "dlIphone": "IPHONE版",
    "dlMac": "MAC版",
    "dlNote": "審査中 — Appleの承認後にリンクが有効になります",
    "fine": "無料 · オープンソース · アカウント不要 · トラッキングなし",
    "footer": "0bet.mom — お母さんは知るべきだから。",
    "h1": "一日ゼロベット。",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "オープンソース。",
    "ossP": "すべての行が読めます：ブロックリスト、ラボの数学、証人のworker。監査するもよし、フォークするもよし、このページの通りにやっているか確かめるだけでもよし。",
    "over": "アンチギャンブル・インストゥルメント",
    "sections": [
      [
        "01 · シールド",
        "マシンは開かなくなる。",
        "カジノアプリとギャンブルサイトは、Apple純正のスクリーンタイムとSafariコンテンツシールドによってブロックされます——親が信頼するのと同じ仕組みを、あなたのひとつの決断で反転させたもの。0betはあなたの代わりにそれを切ることができません。それが最大の強みです。"
      ],
      [
        "02 · ロック",
        "衝動に抗する72時間。",
        "保護を弱めるには、タップではなく待機時間が必要です。衝動は数分でピークを迎え、ロックは数日持ちこたえます。いつでも頼めます——答えが届くのは後で、もう必要ない頃です。"
      ],
      [
        "03 · 証人",
        "お母さんに知られる。",
        "ひとつのリンク、あなたが選ぶひとり。相手にアプリはいらない、アカウントもいらない——静かなページが、クリーンな一日とシールドと最後の鼓動を映します。保護が死ねば鼓動は黙り、沈黙がメッセージになります。それが、彼らが気にかけると約束した瞬間です。"
      ],
      [
        "04 · ラボ",
        "マシン、レントゲン。",
        "スロットマシンの本当の数学があなたのデバイスで動きます：ターンオーバーの罠、リールの三夜、provably-fairのカップゲーム。警告ではなく——目の前で回る本物の数字です。"
      ],
      [
        "05 · 正直さ",
        "私たちにブロックできないもの。",
        "別の電話。聞いたことのないVPN。工場出荷時リセット。あなた自身の72時間。どのアプリもこれらをブロックできません——それ以上を約束する者は嘘をついています。0betは正直なドアのある壁であり、そのドアには証人がいます。"
      ],
      [
        "06 · プライバシー",
        "デバイスから何も出ない。ほぼ。",
        "アカウントなし、分析なし、広告なし。カウントもお金も衝動も——すべてあなたの電話に住んでいます。唯一の例外は証人の鼓動で、あなたがオンにした時だけ：仮名の心拍——日数とシールドの状態。あなたの名前は決して、アプリも決して。"
      ]
    ],
    "sub": "0betはApple純正のスクリーンタイムでiPhoneのカジノをブロックし、決断を72時間ロックし——望むなら——信頼するたったひとりに、あなたの保護がまだ生きているかを静かに伝えます。",
    "title": "0bet — 一日ゼロベット。iPhoneのためのギャンブル対策ツール。",
    "witnessLink": "ライブの証人ページを見る"
  },
  "ko": {
    "desc": "Apple의 스크린 타임으로 iPhone의 카지노를 차단하고, 72시간 잠금과 당신의 맥박을 보는 단 한 명의 사람. 무료, 오픈소스, 계정 없음. 엄마가 알게 돼.",
    "dlIphone": "IPHONE용",
    "dlMac": "MAC용",
    "dlNote": "심사 중 — Apple이 승인하면 링크가 활성화됩니다",
    "fine": "무료 · 오픈소스 · 계정 없음 · 추적 없음",
    "footer": "0bet.mom — 엄마는 알아야 하니까.",
    "h1": "하루 베팅 제로.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "오픈소스.",
    "ossP": "모든 줄을 읽을 수 있습니다: 차단 목록, 실험실 수학, 증인 worker. 감사하든, 포크하든, 이 페이지가 말하는 대로 하는지 확인만 해도 됩니다.",
    "over": "도박 차단 도구",
    "sections": [
      [
        "01 · 방패",
        "기계가 열리지 않는다.",
        "카지노 앱과 도박 사이트는 Apple의 스크린 타임과 Safari 콘텐츠 방패에 의해 차단됩니다 — 부모가 신뢰하는 바로 그 시스템을 당신의 하나의 결정으로 뒤집은 것입니다. 0bet은 당신을 위해 그것을 끌 수 없습니다. 그것이 가장 강력한 점입니다."
      ],
      [
        "02 · 자물쇠",
        "충동에 맞서는 72시간.",
        "보호를 약화하려면 탭이 아니라 대기 시간이 필요합니다. 충동은 몇 분 만에 정점에 달하고, 자물쇠는 며칠을 버팁니다. 언제든 요청할 수 있습니다 — 답은 그저 나중에 도착합니다, 더는 필요 없을 때쯤에요."
      ],
      [
        "03 · 증인",
        "엄마가 알게 돼.",
        "하나의 링크, 당신이 고른 한 사람. 그들에게 앱도 필요 없고 계정도 필요 없습니다 — 조용한 페이지가 깨끗한 하루와 방패와 마지막 맥박을 보여줍니다. 보호가 죽으면 맥박이 침묵하고, 침묵이 메시지입니다. 그것이 그들이 돌보기로 약속한 순간입니다."
      ],
      [
        "04 · 실험실",
        "기계, 엑스레이.",
        "슬롯머신의 진짜 수학이 당신의 기기에서 돌아갑니다: 회전율의 함정, 릴에서의 세 번의 밤, provably-fair 컵 게임. 경고가 아니라 — 눈앞에서 돌아가는 진짜 숫자들입니다."
      ],
      [
        "05 · 정직",
        "우리가 차단할 수 없는 것.",
        "다른 폰. 들어본 적 없는 VPN. 공장 초기화. 당신 자신의 72시간. 어떤 앱도 이것들을 차단할 수 없습니다 — 그 이상을 약속하는 자는 거짓말을 하는 것입니다. 0bet은 정직한 문이 있는 벽이고, 그 문에는 증인이 있습니다."
      ],
      [
        "06 · 프라이버시",
        "아무것도 기기를 떠나지 않는다. 거의.",
        "계정 없음, 분석 없음, 광고 없음. 카운트도 돈도 충동도 — 전부 당신의 폰에 살고 있습니다. 유일한 예외는 증인의 맥박이며, 켰을 때만입니다: 가명의 심장박동 — 날짜 수와 방패의 상태. 결코 당신의 이름도, 결코 당신의 앱도 아닙니다."
      ]
    ],
    "sub": "0bet은 Apple의 스크린 타임으로 iPhone의 카지노를 차단하고, 결정을 72시간 잠그고 — 원한다면 — 당신이 신뢰하는 단 한 사람에게 보호가 아직 살아 있는지 조용히 보여줍니다.",
    "title": "0bet — 하루 베팅 제로. iPhone을 위한 도박 차단 도구.",
    "witnessLink": "라이브 증인 페이지 보기"
  },
  "ms": {
    "desc": "Sekat kasino pada iPhone anda dengan Masa Skrin Apple sendiri, kunci 72 jam dan seorang insan pilihan yang melihat denyut anda. Percuma, sumber terbuka, tiada akaun. Mak akan tahu.",
    "dlIphone": "UNTUK IPHONE",
    "dlMac": "UNTUK MAC",
    "dlNote": "dalam semakan — pautan aktif apabila Apple berkata ya",
    "fine": "percuma · sumber terbuka · tiada akaun · tiada penjejakan",
    "footer": "0bet.mom — kerana mak patut tahu.",
    "h1": "Kosong taruhan sehari.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Sumber terbuka.",
    "ossP": "Setiap baris boleh dibaca: senarai sekatan, matematik makmal, worker saksi. Audit ia, fork ia, atau hanya periksa bahawa kami melakukan apa yang halaman ini katakan.",
    "over": "INSTRUMEN ANTI-JUDI",
    "sections": [
      [
        "01 · PERISAI",
        "Mesin berhenti terbuka.",
        "Aplikasi kasino dan laman judi disekat oleh Masa Skrin Apple sendiri dan perisai kandungan Safari — sistem sama yang dipercayai ibu bapa, diputar oleh satu keputusan anda. 0bet tidak dapat mematikannya untuk anda. Itulah yang paling kuat padanya."
      ],
      [
        "02 · KUNCI",
        "72 jam menentang impuls.",
        "Melemahkan perlindungan memerlukan tempoh menunggu, bukan satu ketukan. Keinginan memuncak dalam beberapa minit; kunci bertahan berhari-hari. Anda sentiasa boleh meminta — jawapannya hanya tiba kemudian, apabila anda tidak lagi memerlukannya."
      ],
      [
        "03 · SAKSI",
        "Mak akan tahu.",
        "Satu pautan, seorang insan yang anda pilih. Tiada aplikasi untuk mereka, tiada akaun — halaman sunyi memaparkan hari bersih anda, perisai anda, denyut terakhir anda. Jika perlindungan mati, denyut terdiam, dan keheningan adalah mesejnya. Itulah detik yang mereka janjikan untuk ambil berat."
      ],
      [
        "04 · MAKMAL",
        "Mesin, dirontgen.",
        "Matematik sebenar mesin slot berjalan pada peranti anda: perangkap turnover, tiga malam di gelendong, permainan tiga cawan provably-fair. Bukan amaran — angka sebenar, berputar di hadapan anda."
      ],
      [
        "05 · KEJUJURAN",
        "Apa yang kami tidak dapat sekat.",
        "Telefon lain. VPN yang kami tidak pernah dengar. Tetapan semula kilang. 72 jam anda sendiri. Tiada aplikasi dapat menyekat ini — sesiapa yang menjanjikan lebih sedang berbohong. 0bet adalah tembok dengan pintu yang jujur, dan pintu itu mempunyai saksi."
      ],
      [
        "06 · PRIVASI",
        "Tiada apa yang meninggalkan peranti. Hampir.",
        "Tiada akaun, tiada analitik, tiada iklan. Kiraan, wang, keinginan — semuanya hidup dalam telefon anda. Satu-satunya pengecualian ialah denyut saksi, dan hanya jika anda menghidupkannya: degupan jantung nama samaran — bilangan hari dan keadaan perisai. Tidak pernah nama anda, tidak pernah aplikasi anda."
      ]
    ],
    "sub": "0bet menyekat kasino pada iPhone anda dengan Masa Skrin Apple sendiri, mengunci keputusan selama 72 jam dan — jika anda mahu — secara senyap menunjukkan kepada seorang yang anda percayai sama ada perlindungan anda masih hidup.",
    "title": "0bet — kosong taruhan sehari. Instrumen anti-judi untuk iPhone.",
    "witnessLink": "lihat halaman saksi langsung"
  },
  "nb": {
    "desc": "Blokker casinoer på iPhonen din med Apples egen Skjermtid, en 72-timers lås og én utvalgt person som ser pulsen din. Gratis, åpen kildekode, ingen kontoer. Mamma vil vite.",
    "dlIphone": "FOR IPHONE",
    "dlMac": "FOR MAC",
    "dlNote": "til vurdering — lenkene våkner når Apple sier ja",
    "fine": "gratis · åpen kildekode · ingen kontoer · ingen sporing",
    "footer": "0bet.mom — fordi mamma burde vite.",
    "h1": "Null spill om dagen.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Åpen kildekode.",
    "ossP": "Hver linje er lesbar: blokkeringslistene, lab-matematikken, vitne-workern. Revider den, fork den eller bare sjekk at vi gjør det denne siden sier.",
    "over": "ANTI-SPILLVERKTØYET",
    "sections": [
      [
        "01 · SKJOLDET",
        "Maskinen slutter å åpne seg.",
        "Casino-apper og spillsider blokkeres av Apples egen Skjermtid og et Safari-innholdsskjold — det samme systemet foreldre stoler på, snudd av ditt ene valg. 0bet kan ikke skru det av for deg. Det er det sterkeste med det."
      ],
      [
        "02 · LÅSEN",
        "72 timer mot impulsen.",
        "Å svekke beskyttelsen krever en ventetid, ikke et trykk. Trangen topper seg på minutter; låsen holder i dager. Du kan alltid be — svaret kommer bare senere, når du ikke lenger trenger det."
      ],
      [
        "03 · VITNET",
        "Mamma vil vite.",
        "Én lenke, én person du velger. Ingen app for dem, ingen konto — en stille side viser den rene dagen din, skjoldene dine, siste puls. Hvis beskyttelsen dør, faller pulsen taus, og stillheten er meldingen. Det er øyeblikket de lovet å passe på."
      ],
      [
        "04 · LABEN",
        "Maskinen, røntgent.",
        "Spilleautomatens virkelige matematikk kjører på enheten din: omsetningsfellen, tre netter ved hjulene, provably-fair-bekerspillet. Ikke advarsler — de virkelige tallene, snurrende foran deg."
      ],
      [
        "05 · ÆRLIGHETEN",
        "Hva vi ikke kan blokkere.",
        "En annen telefon. En VPN vi aldri har hørt om. En fabrikktilbakestilling. Dine egne 72 timer. Ingen app kan blokkere det — den som lover mer, lyver. 0bet er en mur med en ærlig dør, og døren har et vitne."
      ],
      [
        "06 · PERSONVERN",
        "Ingenting forlater enheten. Nesten.",
        "Ingen kontoer, ingen analyse, ingen reklame. Tellingen, pengene, trangen — alt lever på telefonen din. Det eneste unntaket er vitnepulsen, og bare hvis du skrur den på: en pseudonym hjerterytme — dagens tall og skjoldenes tilstand. Aldri navnet ditt, aldri appene dine."
      ]
    ],
    "sub": "0bet blokkerer casinoer på iPhonen din med Apples egen Skjermtid, låser avgjørelsen i 72 timer og viser — hvis du vil — stille for én person du stoler på om beskyttelsen din fortsatt lever.",
    "title": "0bet — null spill om dagen. Anti-spillverktøyet for iPhone.",
    "witnessLink": "se en levende vitneside"
  },
  "nl": {
    "desc": "Blokkeer casino's op je iPhone met Apples eigen Schermtijd, een slot van 72 uur en één gekozen persoon die je pols ziet. Gratis, open source, geen accounts. Mam zal het weten.",
    "dlIphone": "VOOR IPHONE",
    "dlMac": "VOOR MAC",
    "dlNote": "in beoordeling — de links worden actief zodra Apple ja zegt",
    "fine": "gratis · open source · geen accounts · geen tracking",
    "footer": "0bet.mom — omdat mam het zou moeten weten.",
    "h1": "Nul weddenschappen per dag.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Open source.",
    "ossP": "Elke regel is leesbaar: de blokkeerlijsten, de lab-wiskunde, de getuigen-worker. Audit hem, fork hem, of check gewoon dat wij doen wat deze pagina zegt.",
    "over": "HET ANTI-GOKINSTRUMENT",
    "sections": [
      [
        "01 · HET SCHILD",
        "De machine gaat niet meer open.",
        "Casino-apps en goksites worden geblokkeerd door Apples eigen Schermtijd en een Safari-contentschild — hetzelfde systeem dat ouders vertrouwen, omgedraaid door jouw ene beslissing. 0bet kan het niet voor je uitzetten. Dat is het sterkste eraan."
      ],
      [
        "02 · HET SLOT",
        "72 uur tegen de impuls.",
        "De bescherming verzwakken kost een wachttijd, geen tik. De drang piekt in minuten; het slot houdt dagen stand. Vragen kan altijd — het antwoord komt gewoon later, als je het niet meer nodig hebt."
      ],
      [
        "03 · DE GETUIGE",
        "Mam zal het weten.",
        "Eén link, één persoon die jij kiest. Geen app voor hen, geen account — een stille pagina toont je schone dag, je schilden, je laatste pols. Als de bescherming sterft, zwijgt de pols, en de stilte is de boodschap. Dat is het moment waarop ze beloofden te letten."
      ],
      [
        "04 · HET LAB",
        "De machine, geröntgend.",
        "De echte wiskunde van de gokautomaat draait op je apparaat: de turnover-val, drie nachten aan de rollen, het balletje-onder-de-kop van provably-fair. Geen waarschuwingen — de echte cijfers, draaiend voor je neus."
      ],
      [
        "05 · DE EERLIJKHEID",
        "Wat wij niet kunnen blokkeren.",
        "Een andere telefoon. Een VPN waar we nooit van gehoord hebben. Een fabrieksreset. Je eigen 72 uur. Geen app kan dat blokkeren — wie meer belooft, liegt. 0bet is een muur met een eerlijke deur, en de deur heeft een getuige."
      ],
      [
        "06 · PRIVACY",
        "Niets verlaat het apparaat. Bijna.",
        "Geen accounts, geen analytics, geen advertenties. De telling, het geld, de drang — alles leeft op je telefoon. De enige uitzondering is de getuigenpuls, en alleen als je hem aanzet: een pseudonieme hartslag — het aantal dagen en de staat van de schilden. Nooit je naam, nooit je apps."
      ]
    ],
    "sub": "0bet blokkeert casino's op je iPhone met Apples eigen Schermtijd, vergrendelt de beslissing voor 72 uur en laat — als je wilt — stilletjes één persoon die je vertrouwt zien of je bescherming nog leeft.",
    "title": "0bet — nul weddenschappen per dag. Het anti-gokinstrument voor iPhone.",
    "witnessLink": "bekijk een live getuigenpagina"
  },
  "pl": {
    "desc": "Blokuje kasyna na twoim iPhonie przez ekranowy czas Apple, kłódkę na 72 godziny i jedną wybraną osobę, która widzi twój puls. Za darmo, open source, bez kont. Mama będzie wiedziała.",
    "dlIphone": "NA IPHONE'A",
    "dlMac": "NA MACA",
    "dlNote": "w recenzji — linki obudzą się, gdy Apple powie tak",
    "fine": "za darmo · otwarty kod · bez kont · bez śledzenia",
    "footer": "0bet.mom — bo mama powinna wiedzieć.",
    "h1": "Zero zakładów dziennie.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Otwarty kod.",
    "ossP": "Każda linia jest czytelna: listy blokowania, matematyka laboratorium, worker świadka. Audytuj, forkuj albo po prostu sprawdź, że robimy to, co mówi ta strona.",
    "over": "INSTRUMENT ANTYHAZARDOWY",
    "sections": [
      [
        "01 · TARCZA",
        "Maszyna przestaje się otwierać.",
        "Aplikacje kasyn i strony hazardowe są blokowane przez Czas przed ekranem Apple i tarczę treści Safari — ten sam system, któremu ufają rodzice, odwrócony twoją jedną decyzją. 0bet nie może go za ciebie wyłączyć. To jest w nim najsilniejsze."
      ],
      [
        "02 · KŁÓDKA",
        "72 godziny przeciw impulsowi.",
        "Osłabienie ochrony wymaga oczekiwania, nie dotknięcia. Pragnienie osiąga szczyt w minuty; kłódka trzyma dniami. Zawsze możesz poprosić — odpowiedź po prostu przychodzi później, gdy już jej nie potrzebujesz."
      ],
      [
        "03 · ŚWIADEK",
        "Mama będzie wiedziała.",
        "Jeden link, jedna osoba, którą wybierzesz. Bez aplikacji dla niej, bez konta — cicha strona pokazuje twój czysty dzień, twoje tarcze, twój ostatni puls. Jeśli ochrona umrze, puls milknie, a cisza jest wiadomością. To jest moment, na który obiecali czekać."
      ],
      [
        "04 · LABORATORIUM",
        "Maszyna, prześwietlona.",
        "Prawdziwa matematyka automatu działa na twoim urządzeniu: pułapka obrotu, trzy noce przy bębnach, gra w trzy kubki provably-fair. Nie ostrzeżenia — prawdziwe liczby, kręcące się przed tobą."
      ],
      [
        "05 · UCZCIWOŚĆ",
        "Czego nie potrafimy zablokować.",
        "Inny telefon. VPN, o którym nigdy nie słyszeliśmy. Reset fabryczny. Twoje własne 72 godziny. Żadna aplikacja tego nie zablokuje — kto obiecuje więcej, kłamie. 0bet jest murem z uczciwymi drzwiami, a drzwi mają świadka."
      ],
      [
        "06 · PRYWATNOŚĆ",
        "Nic nie opuszcza urządzenia. Prawie.",
        "Bez kont, bez analityki, bez reklam. Licznik, pieniądze, pragnienie — wszystko żyje w twoim telefonie. Jedyny wyjątek to puls świadka, i tylko jeśli go włączysz: pseudonimowe bicie serca — liczba dni i stan tarcz. Nigdy twoje imię, nigdy twoje aplikacje."
      ]
    ],
    "sub": "0bet blokuje kasyna na twoim iPhonie przez Czas przed ekranem Apple, zamyka decyzję na 72 godziny i — jeśli chcesz — po cichu pokazuje jednej zaufanej osobie, czy twoja ochrona wciąż żyje.",
    "title": "0bet — zero zakładów dziennie. Instrument antyhazardowy na iPhone'a.",
    "witnessLink": "zobacz żywą stronę świadka"
  },
  "pt": {
    "desc": "Bloqueia cassinos no teu iPhone com o Tempo de ecrã da Apple, um cadeado de 72 horas e uma pessoa escolhida que vê o teu pulso. Grátis, open source, sem contas. A mamã vai saber.",
    "dlIphone": "PARA IPHONE",
    "dlMac": "PARA MAC",
    "dlNote": "em revisão — os links acordam quando a Apple disser sim",
    "fine": "grátis · código aberto · sem contas · sem rastreio",
    "footer": "0bet.mom — porque a mamã devia saber.",
    "h1": "Zero apostas por dia.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Código aberto.",
    "ossP": "Cada linha é legível: as listas de bloqueio, a matemática do laboratório, o worker da testemunha. Audita-o, faz-lhe fork ou simplesmente confirma que fazemos o que esta página diz.",
    "over": "O INSTRUMENTO CONTRA O JOGO",
    "sections": [
      [
        "01 · O ESCUDO",
        "A máquina deixa de abrir.",
        "Apps de cassino e sites de apostas ficam bloqueados pelo Tempo de ecrã da Apple e por um escudo de conteúdo do Safari — o mesmo sistema em que os pais confiam, virado pela tua única decisão. O 0bet não o pode desligar por ti. É isso que tem de mais forte."
      ],
      [
        "02 · O CADEADO",
        "72 horas contra o impulso.",
        "Enfraquecer a proteção exige uma espera, não um toque. O impulso atinge o pico em minutos; o cadeado aguenta dias. Podes sempre pedir — a resposta simplesmente chega mais tarde, quando já não precisas dela."
      ],
      [
        "03 · A TESTEMUNHA",
        "A mamã vai saber.",
        "Um link, uma pessoa que escolhes. Sem app para ela, sem conta — uma página silenciosa mostra o teu dia limpo, os teus escudos, o teu último pulso. Se a proteção morrer, o pulso cala-se, e o silêncio é a mensagem. Esse é o momento em que ela prometeu estar."
      ],
      [
        "04 · O LABORATÓRIO",
        "A máquina, radiografada.",
        "A matemática real da slot machine corre no teu dispositivo: a armadilha do turnover, três noites aos rolos, o jogo dos copos do provably-fair. Não avisos — os números reais, a girar à tua frente."
      ],
      [
        "05 · A HONESTIDADE",
        "O que não conseguimos bloquear.",
        "Outro telemóvel. Uma VPN de que nunca ouvimos falar. Um reset de fábrica. As tuas próprias 72 horas. Nenhuma app consegue bloquear isto — quem promete mais está a mentir. O 0bet é um muro com uma porta honesta, e a porta tem uma testemunha."
      ],
      [
        "06 · PRIVACIDADE",
        "Nada sai do dispositivo. Quase.",
        "Sem contas, sem analítica, sem anúncios. A contagem, o dinheiro, o impulso — tudo vive no teu telemóvel. A única exceção é o pulso da testemunha, e só se o ligares: um batimento cardíaco pseudónimo — o número do dia e o estado dos escudos. Nunca o teu nome, nunca as tuas apps."
      ]
    ],
    "sub": "O 0bet bloqueia cassinos no teu iPhone com o Tempo de ecrã da Apple, tranca a decisão por 72 horas e — se quiseres — mostra em silêncio a uma pessoa em quem confias se a tua proteção ainda está viva.",
    "title": "0bet — zero apostas por dia. O instrumento anti-jogo para iPhone.",
    "witnessLink": "ver uma página de testemunha ao vivo"
  },
  "ro": {
    "desc": "Blochează cazinourile pe iPhone-ul tău cu Screen Time-ul Apple, o lacăt de 72 de ore și o persoană aleasă care îți vede pulsul. Gratuit, open source, fără conturi. Mama va ști.",
    "dlIphone": "PENTRU IPHONE",
    "dlMac": "PENTRU MAC",
    "dlNote": "în revizuire — linkurile se trezesc când Apple spune da",
    "fine": "gratuit · cod deschis · fără conturi · fără urmărire",
    "footer": "0bet.mom — pentru că mama ar trebui să știe.",
    "h1": "Zero pariuri pe zi.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Cod deschis.",
    "ossP": "Fiecare linie e citibilă: listele de blocare, matematica laboratorului, worker-ul martorului. Auditează-l, fork-uiește-l sau verifică pur și simplu că facem ce spune această pagină.",
    "over": "INSTRUMENTUL ANTI-JOCURI DE NOROC",
    "sections": [
      [
        "01 · SCUTUL",
        "Mașina nu se mai deschide.",
        "Aplicațiile de cazinou și site-urile de pariuri sunt blocate de Screen Time-ul Apple și un scut de conținut Safari — același sistem în care părinții au încredere, întors de singura ta decizie. 0bet nu îl poate opri în locul tău. Asta e ce mai tare lucru la el."
      ],
      [
        "02 · LACĂTUL",
        "72 de ore împotriva impulsului.",
        "Slăbirea protecției cere o perioadă de așteptare, nu o atingere. Pofta culminează în minute; lacătul ține zile întregi. Poți oricând cere — răspunsul pur și simplu sosește mai târziu, când nu îl mai ai nevoie."
      ],
      [
        "03 · MARTORUL",
        "Mama va ști.",
        "Un link, o persoană pe care o alegi. Fără aplicație pentru ei, fără cont — o pagină liniștită arată ziua ta curată, scuturile tale, ultimul puls. Dacă protecția moare, pulsul tace, și liniștea este mesajul. Acela e momentul de care au promis că vor avea grijă."
      ],
      [
        "04 · LABORATORUL",
        "Mașina, radiografiată.",
        "Matematica reală a păcănelei rulează pe dispozitivul tău: capcana rulajului, trei nopți la role, jocul cu paharele provably-fair. Nu avertismente — cifrele reale, rotindu-se în fața ta."
      ],
      [
        "05 · ONESTITATEA",
        "Ce nu putem bloca.",
        "Alt telefon. Un VPN de care n-am auzit vreodată. Un reset din fabrică. Propriile tale 72 de ore. Nicio aplicație nu poate bloca astea — cine promite mai mult minte. 0bet este un zid cu o ușă cinstită, iar ușa are un martor."
      ],
      [
        "06 · CONFIDENȚIALITATE",
        "Nimic nu părăsește dispozitivul. Aproape.",
        "Fără conturi, fără analitice, fără reclame. Numărătoarea, banii, pofta — totul trăiește în telefonul tău. Singura excepție este pulsul martorului, și numai dacă îl pornești: o bătaie de inimă pseudonimă — numărul zilei și starea scuturilor. Niciodată numele tău, niciodată aplicațiile tale."
      ]
    ],
    "sub": "0bet blochează cazinourile pe iPhone-ul tău cu Screen Time-ul Apple, încuie decizia pentru 72 de ore și — dacă vrei — arată în liniște unei persoane de încredere dacă protecția ta încă trăiește.",
    "title": "0bet — zero pariuri pe zi. Instrumentul anti-jocuri de noroc pentru iPhone.",
    "witnessLink": "vezi o pagină de martor live"
  },
  "ru": {
    "desc": "Блокировка казино и ставок на айфоне штатным Экранным временем Apple, замок на 72 часа и один близкий человек, который видит твой пульс. Бесплатно, open source, без аккаунтов. Мама будет знать.",
    "dlIphone": "ДЛЯ IPHONE",
    "dlMac": "ДЛЯ MAC",
    "dlNote": "в ревью — ссылки оживут, когда Apple скажет да",
    "fine": "бесплатно · открытый код · без аккаунтов · без слежки",
    "footer": "0bet.mom — потому что мама должна знать.",
    "h1": "Ни одной ставки в день.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Открытый код.",
    "ossP": "Каждая строка читается: списки блокировки, математика лаборатории, воркер свидетеля. Проверяй, форкай или просто убедись, что мы делаем то, что здесь написано.",
    "over": "ИНСТРУМЕНТ ПРОТИВ АЗАРТА",
    "sections": [
      [
        "01 · ЩИТ",
        "Машина перестаёт открываться.",
        "Казино-приложения и сайты блокируются Экранным временем Apple и щитом в Safari — та же система, которой родители доверяют детей, повёрнутая твоим одним решением. 0bet не может выключить её за тебя. Это самое сильное в ней место."
      ],
      [
        "02 · ЗАМОК",
        "72 часа против импульса.",
        "Ослабить защиту — это ожидание, а не один тап. Тяга пиковая в минутах; замок держит днями. Попросить можно всегда — просто ответ приходит позже, когда он уже не нужен."
      ],
      [
        "03 · СВИДЕТЕЛЬ",
        "Мама будет знать.",
        "Одна ссылка, один человек по твоему выбору. Ему не нужно ни приложения, ни аккаунта — тихая страница показывает твой чистый день, твои щиты, твой последний пульс. Если защита умрёт, пульс замолчит, и молчание — это и есть сообщение. Это тот момент, о котором он обещал заботиться."
      ],
      [
        "04 · ЛАБОРАТОРИЯ",
        "Машина под рентгеном.",
        "Настоящая математика слот-машины считается на твоём устройстве: ловушка оборота, три ночи у барабанов, честная-честная игра. Не предупреждения — сами числа, крутящиеся перед тобой."
      ],
      [
        "05 · ЧЕСТНОСТЬ",
        "Что мы не можем заблокировать.",
        "Другой телефон. VPN, о котором мы не знаем. Полный сброс. Твои собственные 72 часа. Ни одно приложение не может это — кто обещает больше, врёт. 0bet — это стена с честной дверью, а у двери есть свидетель."
      ],
      [
        "06 · ПРИВАТНОСТЬ",
        "Ничего не покидает устройство. Почти.",
        "Без аккаунтов, без аналитики, без рекламы. Счёт, деньги, тяга — всё живёт на твоём телефоне. Единственное исключение — пульс свидетеля, и только если ты сам его включил: псевдонимное сердцебиение — число дня и состояние щитов. Никогда имя, никогда список приложений."
      ]
    ],
    "sub": "0bet закрывает казино на твоём айфоне штатным Экранным временем Apple, замораживает решение на 72 часа и — если захочешь — тихо показывает одному близкому человеку, жива ли твоя защита.",
    "title": "0bet — ни одной ставки. Инструмент против казино для iPhone.",
    "witnessLink": "посмотреть живую страницу свидетеля"
  },
  "sk": {
    "desc": "Blokuje kasína na tvojom iPhone vlastným Časom pred obrazovkou Apple, zámkom na 72 hodín a jedným vybraným človekom, ktorý vidí tvoj pulz. Zadarmo, open source, bez účtov. Mama sa to dozvie.",
    "dlIphone": "PRE IPHONE",
    "dlMac": "PRE MAC",
    "dlNote": "v recenzii — odkazy sa prebudia, keď Apple povie áno",
    "fine": "zadarmo · otvorený kód · bez účtov · bez sledovania",
    "footer": "0bet.mom — pretože mama by to mala vedieť.",
    "h1": "Nula stávok denne.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Otvorený kód.",
    "ossP": "Každý riadok je čitateľný: blokovacie zoznamy, matematika laboratória, worker svedka. Audituj ho, forkni ho, alebo si jednoducho over, že robíme, čo táto stránka hovorí.",
    "over": "ANTI-HAZARDNÝ NÁSTROJ",
    "sections": [
      [
        "01 · ŠTÍT",
        "Stroj sa prestáva otvárať.",
        "Casino aplikácie a hazardné weby blokuje Čas pred obrazovkou Apple a safari obsahový štít — rovnaký systém, ktorému rodičia veria, otočený tvojím jediným rozhodnutím. 0bet ho za teba nemôže vypnúť. To je na ňom to najsilnejšie."
      ],
      [
        "02 · ZÁMOK",
        "72 hodín proti impulzu.",
        "Oslabiť ochranu vyžaduje čakaciu dobu, nie klepnutie. Túžba vrcholí v minútach; zámok drží dni. Opýtať sa môžeš vždy — odpoveď jednoducho dorazí neskôr, keď ju už nepotrebuješ."
      ],
      [
        "03 · SVEDOK",
        "Mama sa to dozvie.",
        "Jeden odkaz, jeden človek, ktorého vyberieš. Bez aplikácie pre neho, bez účtu — tichá stránka ukazuje tvoj čistý deň, tvoje štíty, tvoj posledný pulz. Ak ochrana zomrie, pulz stíchne, a ticho je správa. To je ten okamih, na ktorý sľúbili dávať pozor."
      ],
      [
        "04 · LABORATÓRIUM",
        "Stroj, röntgenový.",
        "Skutočná matematika hracieho automatu beží na tvojom zariadení: pasca obratu, tri noci pri valcoch, guličková hra provably-fair. Nie varovania — skutočné čísla, točiace sa pred tebou."
      ],
      [
        "05 · POCTIVOSŤ",
        "Čo nedokážeme zablokovať.",
        "Iný telefón. VPN, o ktorej sme nikdy nepočuli. Továrenský reset. Tvojich vlastných 72 hodín. Žiadna aplikácia toto nezablokuje — kto sľubuje viac, klame. 0bet je múr s poctivými dverami, a dvere majú svedka."
      ],
      [
        "06 · SÚKROMIE",
        "Nic neopustí zariadenie. Takmer.",
        "Bez účtov, bez analytiky, bez reklám. Počítadlo, peniaze, túžba — všetko žije v tvojom telefóne. Jediná výnimka je pulz svedka, a len ak ho zapneš: pseudonymné búšenie srdca — počet dní a stav štítov. Nikdy tvoje meno, nikdy tvoje aplikácie."
      ]
    ],
    "sub": "0bet blokuje kasína na tvojom iPhone Časom pred obrazovkou Apple, zamkne rozhodnutie na 72 hodín a — ak chceš — ticho ukazuje jednému človeku, ktorému veríš, či tvoja ochrana ešte žije.",
    "title": "0bet — nula stávok denne. Anti-hazardný nástroj pre iPhone.",
    "witnessLink": "pozrieť živú stránku svedka"
  },
  "sl": {
    "desc": "Blokira igralnice na tvojem iPhonu z Applovim lastnim Časom zaslona, ključavnico za 72 ur in eno izbrano osebo, ki vidi tvoj utrip. Brezplačno, odprta koda, brez računov. Mama bo vedela.",
    "dlIphone": "ZA IPHONE",
    "dlMac": "ZA MAC",
    "dlNote": "v pregledu — povezave se prebudijo, ko Apple reče da",
    "fine": "brezplačno · odprta koda · brez računov · brez sledenja",
    "footer": "0bet.mom — ker mama bi morala vedeti.",
    "h1": "Nič stav na dan.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Odprta koda.",
    "ossP": "Vsaka vrstica je berljiva: seznami blokiranja, matematika laboratorija, worker priče. Preglej jo, forkaj jo ali preprosto preveri, da delamo, kar ta stran pravi.",
    "over": "ANTI-IGRALNIŠKI INSTRUMENT",
    "sections": [
      [
        "01 · ŠČIT",
        "Stroj se neha odpirati.",
        "Casino aplikacije in igralniške strani blokira Čas zaslona Apple in safari vsebinski ščit — isti sistem, ki mu starši zaupajo, obrnjen s tvojo edino odločitvijo. 0bet ga ne more izklopiti namesto tebe. To je najmočnejše na njem."
      ],
      [
        "02 · KLJUČAVNICA",
        "72 ur proti impulzu.",
        "Oslabiti zaščito zahteva čakalno dobo, ne tap. Hrepenenje doseže vrh v minutah; ključavnica drži dneve. Vedno lahko prosiš — odgovor preprosto pride kasneje, ko ga ne potrebuješ več."
      ],
      [
        "03 · PRIČA",
        "Mama bo vedela.",
        "Ena povezava, ena oseba, ki jo izbereš. Brez aplikacije zanjo, brez računa — tiho stran prikazuje tvoj čisti dan, tvoje ščite, tvoj zadnji utrip. Če zaščita umre, utrip utihne, in tišina je sporočilo. To je trenutek, na katerega so obljubili paziti."
      ],
      [
        "04 · LABORATORIJ",
        "Stroj, rentgensko slikan.",
        "Prava matematika igralnega avtomata teče na tvoji napravi: past obračanja, tri noči ob kolutih, igra treh kozarcev provably-fair. Ne opozorila — prave številke, vrtijo se pred tabo."
      ],
      [
        "05 · POŠTENOST",
        "Česar ne moremo blokirati.",
        "Drug telefon. VPN, o katerem nikoli nismo slišali. Tovarniška ponastavitev. Tvojih lastnih 72 ur. Nobena aplikacija tega ne more blokirati — kdor obljublja več, laže. 0bet je zid s poštenimi vrati, in vrata imajo pričo."
      ],
      [
        "06 · ZASEBNOST",
        "Nič ne zapusti naprave. Skoraj.",
        "Brez računov, brez analitike, brez oglasov. Števec, denar, hrepenenje — vse živi v tvojem telefonu. Edina izjema je utrip priče, in samo če ga vklopiš: psevdonimni srčni utrip — število dni in stanje ščitov. Nikoli tvoje ime, nikoli tvoje aplikacije."
      ]
    ],
    "sub": "0bet blokira igralnice na tvojem iPhonu s Časom zaslona Apple, zaklene odločitev za 72 ur in — če želiš — tiho pokaže eni osebi, ki ji zaupaš, ali tvoja zaščita še živi.",
    "title": "0bet — nič stav na dan. Anti-igralniški instrument za iPhone.",
    "witnessLink": "poglej živo stran priče"
  },
  "sv": {
    "desc": "Blockera casinon på din iPhone med Apples egen Skärmtid, ett 72-timmarslås och en utvald person som ser din puls. Gratis, öppen källkod, inga konton. Mamma kommer att veta.",
    "dlIphone": "FÖR IPHONE",
    "dlMac": "FÖR MAC",
    "dlNote": "under granskning — länkarna vaknar när Apple säger ja",
    "fine": "gratis · öppen källkod · inga konton · ingen spårning",
    "footer": "0bet.mom — för att mamma borde veta.",
    "h1": "Noll spel om dagen.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Öppen källkod.",
    "ossP": "Varje rad är läsbar: blockeringslistorna, labbmatematiken, vittnes-workern. Granska den, forka den eller kontrollera bara att vi gör vad den här sidan säger.",
    "over": "ANTI-SPELVERKTYGET",
    "sections": [
      [
        "01 · SKÖLDEN",
        "Maskinen slutar öppnas.",
        "Casinoappar och spelsajter blockeras av Apples egen Skärmtid och en Safari-innehållssköld — samma system som föräldrar litar på, vänt av ditt enda beslut. 0bet kan inte stänga av det åt dig. Det är det starkaste med det."
      ],
      [
        "02 · LÅSET",
        "72 timmar mot impulsen.",
        "Att försvaga skyddet kräver en väntetid, inte ett tryck. Suget toppar på minuter; låset håller i dagar. Du kan alltid be om det — svaret kommer bara senare, när du inte längre behöver det."
      ],
      [
        "03 · VITTNET",
        "Mamma kommer att veta.",
        "En länk, en person du väljer. Ingen app för dem, inget konto — en tyst sida visar din rena dag, dina sköldar, din sista puls. Om skyddet dör tystnar pulsen, och tystnaden är meddelandet. Det är det ögonblicket de lovat att bry sig om."
      ],
      [
        "04 · LABBET",
        "Maskinen, röntgad.",
        "Spelautomatens riktiga matematik körs på din enhet: omsättningsfällan, tre nätter vid hjulen, provably-fair-kopparspelet. Inte varningar — de riktiga siffrorna, snurrande framför dig."
      ],
      [
        "05 · ÄRLIGHETEN",
        "Vad vi inte kan blockera.",
        "En annan telefon. En VPN vi aldrig hört talas om. En fabriksåterställning. Dina egna 72 timmar. Ingen app kan blockera det — den som lovar mer ljuger. 0bet är en mur med en ärlig dörr, och dörren har ett vittne."
      ],
      [
        "06 · INTEGRITET",
        "Ingenting lämnar enheten. Nästan.",
        "Inga konton, ingen analys, inga annonser. Räkningen, pengarna, suget — allt lever i din telefon. Det enda undantaget är vittnespulsen, och bara om du slår på den: en pseudonym hjärtrytm — dagens antal och sköldarnas tillstånd. Aldrig ditt namn, aldrig dina appar."
      ]
    ],
    "sub": "0bet blockerar casinon på din iPhone med Apples egen Skärmtid, låser beslutet i 72 timmar och visar — om du vill — tyst för en person du litar på om ditt skydd fortfarande lever.",
    "title": "0bet — noll spel om dagen. Anti-spelverktyget för iPhone.",
    "witnessLink": "se en levande vittnessida"
  },
  "th": {
    "desc": "บล็อกคาสิโนบน iPhone ของคุณด้วย Screen Time ของ Apple เอง ล็อก 72 ชั่วโมง และคนที่คุณเลือกเพียงคนเดียวที่เห็นการเต้นของคุณ ฟรี โอเพนซอร์ส ไม่ต้องมีบัญชี แม่จะรู้",
    "dlIphone": "สำหรับ IPHONE",
    "dlMac": "สำหรับ MAC",
    "dlNote": "อยู่ระหว่างตรวจสอบ — ลิงก์จะทำงานเมื่อ Apple อนุมัติ",
    "fine": "ฟรี · โอเพนซอร์ส · ไม่ต้องมีบัญชี · ไม่ติดตาม",
    "footer": "0bet.mom — เพราะแม่ควรรู้",
    "h1": "ไม่เดิมพันเลยในแต่ละวัน",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "โอเพนซอร์ส",
    "ossP": "ทุกบรรทัดอ่านได้: รายการบล็อก คณิตศาสตร์ของแล็บ worker ของพยาน ตรวจสอบมัน fork มัน หรือแค่เช็คว่าเราทำตามที่หน้านี้พูด",
    "over": "เครื่องมือต้านการพนัน",
    "sections": [
      [
        "01 · โล่",
        "เครื่องจักรหยุดเปิด",
        "แอปคาสิโนและเว็บพนันถูกบล็อกด้วย Screen Time ของ Apple และโล่เนื้อหา Safari — ระบบเดียวกับที่พ่อแม่ไว้ใจ หันกลับด้วยการตัดสินใจเพียงครั้งเดียวของคุณ 0bet ไม่สามารถปิดมันแทนคุณได้ นั่นคือจุดที่แข็งแกร่งที่สุดของมัน"
      ],
      [
        "02 · กุญแจ",
        "72 ชั่วโมงต้านแรงกระตุ้น",
        "การทำให้การป้องกันอ่อนลงต้องใช้เวลารอ ไม่ใช่แค่แตะครั้งเดียว ความอยากพุ่งสูงสุดในไม่กี่นาที แต่กุญแจยึดไว้ได้เป็นวัน คุณขอได้เสมอ — คำตอบแค่มาถึงทีหลัง เมื่อคุณไม่ต้องการมันแล้ว"
      ],
      [
        "03 · พยาน",
        "แม่จะรู้",
        "ลิงก์เดียว คนที่คุณเลือกเพียงคนเดียว ไม่ต้องมีแอปสำหรับพวกเขา ไม่ต้องมีบัญชี — หน้าเงียบ ๆ แสดงวันที่สะอาดของคุณ โล่ของคุณ การเต้นล่าสุดของคุณ ถ้าการป้องกันตาย การเต้นก็เงียบ และความเงียบคือข้อความ นั่นคือช่วงเวลาที่พวกเขาสัญญาว่าจะใส่ใจ"
      ],
      [
        "04 · แล็บ",
        "เครื่องจักร เอกซเรย์",
        "คณิตศาสตร์จริงของสล็อตแมชชีนทำงานบนอุปกรณ์ของคุณ: กับดักเทิร์นโอเวอร์ สามคืนที่วงล้อ เกมถ้วยสามใบของ provably-fair ไม่ใช่คำเตือน — แต่เป็นตัวเลขจริงที่หมุนอยู่ต่อหน้าคุณ"
      ],
      [
        "05 · ความซื่อสัตย์",
        "สิ่งที่เราบล็อกไม่ได้",
        "โทรศัพท์อีกเครื่อง VPN ที่เราไม่เคยได้ยิน การรีเซ็ตเป็นค่าจากโรงงาน 72 ชั่วโมงของคุณเอง ไม่มีแอปใดบล็อกสิ่งเหล่านี้ได้ — ใครที่สัญญามากกว่านี้กำลังโกหก 0bet คือกำแพงที่มีประตูซื่อสัตย์ และประตูนั้นมีพยาน"
      ],
      [
        "06 · ความเป็นส่วนตัว",
        "ไม่มีอะไรออกจากอุปกรณ์ เกือบทั้งหมด",
        "ไม่มีบัญชี ไม่มีการวิเคราะห์ ไม่มีโฆษณา การนับ เงิน ความอยาก — ทุกอย่างอยู่ในโทรศัพท์ของคุณ ข้อยกเว้นเดียวคือการเต้นของพยาน และเฉพาะเมื่อคุณเปิดมันเท่านั้น: หัวใจเต้นแบบไม่ระบุตัว — จำนวนวันและสถานะของโล่ ไม่ใช่ชื่อของคุณ ไม่ใช่แอปของคุณ ไม่เคย"
      ]
    ],
    "sub": "0bet บล็อกคาสิโนบน iPhone ของคุณด้วย Screen Time ของ Apple ล็อกการตัดสินใจไว้ 72 ชั่วโมง และ — ถ้าคุณต้องการ — ค่อย ๆ บอกคนที่คุณไว้ใจเพียงคนเดียวว่าการป้องกันของคุณยังมีชีวิตอยู่หรือไม่",
    "title": "0bet — ไม่เดิมพันเลยในแต่ละวัน เครื่องมือต้านการพนันสำหรับ iPhone",
    "witnessLink": "ดูหน้าพยานสด"
  },
  "tr": {
    "desc": "iPhone'undaki kumarhaneleri Apple'ın kendi Ekran Süresi ile engelle, 72 saatlik kilit ve nabzını gören seçilmiş bir kişi. Ücretsiz, açık kaynak, hesapsız. Anne bilecek.",
    "dlIphone": "IPHONE İÇİN",
    "dlMac": "MAC İÇİN",
    "dlNote": "incelemede — Apple evet deyince bağlantılar uyanır",
    "fine": "ücretsiz · açık kaynak · hesapsız · takipsiz",
    "footer": "0bet.mom — çünkü anne bilmeli.",
    "h1": "Günde sıfır bahis.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Açık kaynak.",
    "ossP": "Her satır okunabilir: engelleme listeleri, laboratuvar matematiği, tanık worker'ı. Denetle, çatalla ya da sadece bu sayfanın dediğini yaptığımızı doğrula.",
    "over": "KUMAR KARŞITI ARAÇ",
    "sections": [
      [
        "01 · KALKAN",
        "Makine artık açılmıyor.",
        "Kumarhane uygulamaları ve kumar siteleri, Apple'ın kendi Ekran Süresi ve bir Safari içerik kalkanı tarafından engellenir — ebeveynlerin güvendiği aynı sistem, senin tek kararınla tersine çevrilmiş. 0bet onu senin için kapatamaz. En güçlü yanı bu."
      ],
      [
        "02 · KİLİT",
        "Dürtüye karşı 72 saat.",
        "Korumayı zayıflatmak bir dokunuş değil, bekleme süresi gerektirir. Dürtü dakikalar içinde zirve yapar; kilit günlerce dayanır. Her zaman isteyebilirsin — cevap sadece sonra gelir, artık ihtiyacın kalmadığında."
      ],
      [
        "03 · TANIK",
        "Anne bilecek.",
        "Bir bağlantı, seçtiğin bir kişi. Onlar için uygulama yok, hesap yok — sessiz bir sayfa temiz gününü, kalkanlarını, son nabzını gösterir. Koruma ölürse nabız susar ve sessizlik mesajdır. İşte önemsemeye söz verdikleri an budur."
      ],
      [
        "04 · LABORATUVAR",
        "Makine, röntgenlenmiş.",
        "Slot makinesinin gerçek matematiği cihazında çalışır: çevrim tuzağı, makaralarda üç gece, provably-fair bardak oyunu. Uyarılar değil — önünde dönen gerçek sayılar."
      ],
      [
        "05 · DÜRÜSTLÜK",
        "Engelleyemediklerimiz.",
        "Başka bir telefon. Hiç duymadığımız bir VPN. Fabrika ayarlarına sıfırlama. Kendi 72 saatin. Hiçbir uygulama bunları engelleyemez — daha fazlasını vadeden yalan söyler. 0bet, dürüst bir kapısı olan bir duvardır ve kapının bir tanığı vardır."
      ],
      [
        "06 · GİZLİLİK",
        "Hiçbir şey cihazdan çıkmaz. Neredeyse.",
        "Hesap yok, analitik yok, reklam yok. Sayaç, para, dürtü — hepsi telefonunda yaşar. Tek istisna tanık nabzıdır ve yalnızca açarsan: takma adlı bir kalp atışı — gün sayısı ve kalkanların durumu. Asla adın değil, asla uygulamaların değil."
      ]
    ],
    "sub": "0bet, iPhone'undaki kumarhaneleri Apple'ın kendi Ekran Süresi ile engeller, kararı 72 saat kilitler ve — istersen — güvendiğin tek bir kişiye korumasının hâlâ canlı olup olmadığını sessizce gösterir.",
    "title": "0bet — günde sıfır bahis. iPhone için kumar karşıtı araç.",
    "witnessLink": "canlı bir tanık sayfası gör"
  },
  "uk": {
    "desc": "Блокує казино на твоєму iPhone штатним Екранним часом Apple, замком на 72 години і однією вибраною людиною, яка бачить твій пульс. Безкоштовно, open source, без акаунтів. Мама буде знати.",
    "dlIphone": "ДЛЯ IPHONE",
    "dlMac": "ДЛЯ MAC",
    "dlNote": "на ревью — посилання оживуть, коли Apple скаже так",
    "fine": "безкоштовно · відкритий код · без акаунтів · без стеження",
    "footer": "0bet.mom — бо мама має знати.",
    "h1": "Жодної ставки на день.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Відкритий код.",
    "ossP": "Кожен рядок читається: списки блокування, математика лабораторії, воркер свідка. Аудить, форкай або просто переконайся, що ми робимо те, що тут написано.",
    "over": "ІНСТРУМЕНТ ПРОТИ АЗАРТНИХ ІГОР",
    "sections": [
      [
        "01 · ЩИТ",
        "Машина перестає відкриватися.",
        "Казино-застосунки й сайти азартних ігор блокуються Екранним часом Apple і щитом контенту Safari — та сама система, якій довіряють батьки, повернута твоїм одним рішенням. 0bet не може вимкнути її за тебе. Це найсильніше в ньому."
      ],
      [
        "02 · ЗАМОК",
        "72 години проти імпульсу.",
        "Щоб послабити захист, потрібне очікування, а не тап. Тяга сягає піку за хвилини; замок тримає днями. Просити можна завжди — відповідь просто приходить пізніше, коли вона вже не потрібна."
      ],
      [
        "03 · СВІДОК",
        "Мама буде знати.",
        "Одне посилання, одна людина, яку ти обереш. Без застосунку для неї, без акаунта — тиха сторінка показує твій чистий день, твої щити, твій останній пульс. Якщо захист помре, пульс мовкне, і тиша — це повідомлення. Саме заради цього моменту вони обіцяли бути поруч."
      ],
      [
        "04 · ЛАБОРАТОРІЯ",
        "Машина, просвічена.",
        "Справжня математика ігрового автомата працює на твоєму пристрої: пастка обороту, три ночі біля барабанів, напівчесна гра в наперстки provably-fair. Не застереження — справжні числа, що крутяться перед тобою."
      ],
      [
        "05 · ЧЕСНІСТЬ",
        "Чого ми не можемо заблокувати.",
        "Інший телефон. VPN, про який ми ніколи не чули. Заводське скидання. Твої власні 72 години. Жоден застосунок цього не заблокує — хто обіцяє більше, той бреше. 0bet — це мур з чесними дверима, а в дверей є свідок."
      ],
      [
        "06 · ПРИВАТНІСТЬ",
        "Ніщо не покидає пристрій. Майже.",
        "Без акаунтів, без аналітики, без реклами. Лічильник, гроші, тяга — все живе в твоєму телефоні. Єдиний виняток — пульс свідка, і тільки якщо ти його увімкнеш: псевдонімне серцебиття — число дня і стан щитів. Ніколи твоє ім'я, ніколи твої застосунки."
      ]
    ],
    "sub": "0bet блокує казино на твоєму iPhone Екранним часом Apple, замикає рішення на 72 години і — якщо хочеш — тихо показує одній людині, якій ти довіряєш, чи твій захист ще живий.",
    "title": "0bet — жодної ставки на день. Інструмент проти казино для iPhone.",
    "witnessLink": "подивитися живу сторінку свідка"
  },
  "vi": {
    "desc": "Chặn sòng bạc trên iPhone của bạn bằng chính Thời gian sử dụng của Apple, khóa 72 giờ và một người được chọn nhìn thấy nhịp của bạn. Miễn phí, mã nguồn mở, không tài khoản. Mẹ sẽ biết.",
    "dlIphone": "CHO IPHONE",
    "dlMac": "CHO MAC",
    "dlNote": "đang xét duyệt — liên kết sẽ hoạt động khi Apple đồng ý",
    "fine": "miễn phí · mã nguồn mở · không tài khoản · không theo dõi",
    "footer": "0bet.mom — vì mẹ nên biết.",
    "h1": "Không một ván cược mỗi ngày.",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "Mã nguồn mở.",
    "ossP": "Mọi dòng đều đọc được: danh sách chặn, toán học phòng lab, worker nhân chứng. Kiểm toán nó, fork nó, hoặc đơn giản kiểm tra rằng chúng tôi làm đúng như trang này nói.",
    "over": "CÔNG CỤ CHỐNG CỜ BẠC",
    "sections": [
      [
        "01 · TẤM KHIÊN",
        "Cỗ máy ngừng mở.",
        "Ứng dụng casino và trang cờ bạc bị chặn bởi chính Thời gian sử dụng của Apple và một tấm khiên nội dung Safari — cùng hệ thống mà cha mẹ tin dùng, được xoay chuyển bởi một quyết định của bạn. 0bet không thể tắt nó thay bạn. Đó là điều mạnh nhất của nó."
      ],
      [
        "02 · Ổ KHÓA",
        "72 giờ chống lại xung động.",
        "Làm suy yếu sự bảo vệ cần một thời gian chờ, không phải một cú chạm. Cơn thúc đẩy đạt đỉnh trong vài phút; ổ khóa giữ được vài ngày. Bạn luôn có thể hỏi — câu trả lời chỉ đến muộn hơn, khi bạn không còn cần nó nữa."
      ],
      [
        "03 · NHÂN CHỨNG",
        "Mẹ sẽ biết.",
        "Một liên kết, một người do bạn chọn. Không cần app cho họ, không tài khoản — một trang lặng yên hiển thị ngày sạch của bạn, các tấm khiên, nhịp cuối cùng. Nếu sự bảo vệ chết, nhịp im lặng, và sự im lặng chính là thông điệp. Đó là khoảnh khắc họ đã hứa sẽ để ý."
      ],
      [
        "04 · PHÒNG LAB",
        "Cỗ máy, dưới tia x.",
        "Toán học thật của máy slot chạy trên thiết bị của bạn: bẫy doanh thu, ba đêm bên guồng quay, trò ba cốc provably-fair. Không phải lời cảnh báo — những con số thật, quay ngay trước mặt bạn."
      ],
      [
        "05 · SỰ TRUNG THỰC",
        "Những gì chúng tôi không thể chặn.",
        "Một chiếc điện thoại khác. Một VPN mà chúng tôi chưa từng nghe. Một lần khôi phục cài đặt gốc. Chính 72 giờ của bạn. Không app nào chặn được những thứ này — ai hứa nhiều hơn là nói dối. 0bet là bức tường có một cánh cửa trung thực, và cánh cửa có một nhân chứng."
      ],
      [
        "06 · QUYỀN RIÊNG TƯ",
        "Không gì rời khỏi thiết bị. Gần như.",
        "Không tài khoản, không phân tích, không quảng cáo. Bộ đếm, tiền, cơn thúc đẩy — mọi thứ sống trong điện thoại của bạn. Ngoại lệ duy nhất là nhịp nhân chứng, và chỉ khi bạn bật nó: một nhịp tim ẩn danh — số ngày và trạng thái các tấm khiên. Không bao giờ tên bạn, không bao giờ các app của bạn."
      ]
    ],
    "sub": "0bet chặn sòng bạc trên iPhone của bạn bằng chính Thời gian sử dụng của Apple, khóa quyết định trong 72 giờ và — nếu bạn muốn — lặng lẽ cho một người bạn tin tưởng thấy liệu sự bảo vệ của bạn còn sống không.",
    "title": "0bet — không một ván cược mỗi ngày. Công cụ chống cờ bạc cho iPhone.",
    "witnessLink": "xem một trang nhân chứng trực tiếp"
  },
  "zh-Hans": {
    "desc": "用 Apple 自家的屏幕使用时间封锁 iPhone 上的赌场，72 小时的锁，和一个能看到你脉搏的你选定的人。免费，开源，无账户。妈妈会知道。",
    "dlIphone": "下载 IPHONE 版",
    "dlMac": "下载 MAC 版",
    "dlNote": "审核中 — Apple 通过后链接即可使用",
    "fine": "免费 · 开源 · 无账户 · 无追踪",
    "footer": "0bet.mom — 因为妈妈应该知道。",
    "h1": "每天零注。",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "开源。",
    "ossP": "每一行都可读：封锁列表、实验室数学、证人 worker。审计它，fork 它，或者只是核实我们确实在做这个页面所说的事。",
    "over": "反赌博工具",
    "sections": [
      [
        "01 · 盾",
        "机器不再打开。",
        "赌场应用和赌博网站被 Apple 自家的屏幕使用时间和 Safari 内容盾所封锁——正是父母信任的那个系统，被你的一个决定所反转。0bet 无法替你关掉它。这正是它最强的地方。"
      ],
      [
        "02 · 锁",
        "72 小时对抗冲动。",
        "削弱防护需要等待时间，而不是一次轻点。冲动在几分钟内达到顶峰；锁能守住数天。你随时可以请求——答案只是晚些到达，那时你已不再需要它。"
      ],
      [
        "03 · 证人",
        "妈妈会知道。",
        "一个链接，一个你选定的人。对方不需要应用，不需要账户——一个安静的页面展示你干净的一天、你的盾、你最后的脉搏。如果防护死了，脉搏就沉默，而沉默就是讯息。那就是他们答应过会在意的时刻。"
      ],
      [
        "04 · 实验室",
        "机器，X 光透视。",
        "老虎机的真实数学在你的设备上运行：流水陷阱、轮盘旁的三个夜晚、provably-fair 的三杯游戏。不是警告——是在你眼前旋转的真实数字。"
      ],
      [
        "05 · 诚实",
        "我们无法封锁的东西。",
        "另一部手机。一个我们从未听说过的 VPN。一次恢复出厂设置。你自己的 72 小时。没有任何应用能封锁这些——承诺更多的人在说谎。0bet 是一堵带有一扇诚实的门的墙，而那扇门有一个证人。"
      ],
      [
        "06 · 隐私",
        "什么都不离开设备。几乎。",
        "没有账户，没有分析，没有广告。计数、金钱、冲动——一切都活在你的手机里。唯一的例外是证人脉搏，而且只有当你打开它：一个匿名的心跳——天数和盾的状态。永远不是你的名字，永远不是你的应用。"
      ]
    ],
    "sub": "0bet 用 Apple 自家的屏幕使用时间封锁你 iPhone 上的赌场，把决定锁定 72 小时，并且——如果你愿意——悄悄向你信任的那一个人展示你的防护是否还活着。",
    "title": "0bet — 每天零注。iPhone 的反赌博工具。",
    "witnessLink": "查看实时证人页面"
  },
  "zh-Hant": {
    "desc": "用 Apple 自家的螢幕使用時間封鎖 iPhone 上的賭場，72 小時的鎖，和一個能看到你脈搏的你選定的人。免費，開源，無帳戶。媽媽會知道。",
    "dlIphone": "下載 IPHONE 版",
    "dlMac": "下載 MAC 版",
    "dlNote": "審核中 — Apple 通過後連結即可使用",
    "fine": "免費 · 開源 · 無帳戶 · 無追蹤",
    "footer": "0bet.mom — 因為媽媽應該知道。",
    "h1": "每天零注。",
    "ossBtn": "GITHUB.COM/EGORFEDOROV/0BET",
    "ossH": "開源。",
    "ossP": "每一行都可讀：封鎖列表、實驗室數學、證人 worker。審計它，fork 它，或者只是核實我們確實在做這個頁面所說的事。",
    "over": "反賭博工具",
    "sections": [
      [
        "01 · 盾",
        "機器不再打開。",
        "賭場應用和賭博網站被 Apple 自家的螢幕使用時間和 Safari 內容盾所封鎖——正是父母信任的那個系統，被你的一個決定所反轉。0bet 無法替你關掉它。這正是它最強的地方。"
      ],
      [
        "02 · 鎖",
        "72 小時對抗衝動。",
        "削弱防護需要等待時間，而不是一次輕點。衝動在幾分鐘內達到頂峰；鎖能守住數天。你隨時可以請求——答案只是晚些到達，那時你已不再需要它。"
      ],
      [
        "03 · 證人",
        "媽媽會知道。",
        "一個連結，一個你選定的人。對方不需要應用，不需要帳戶——一個安靜的頁面展示你乾淨的一天、你的盾、你最後的脈搏。如果防護死了，脈搏就沉默，而沉默就是訊息。那就是他們答應過會在意的時刻。"
      ],
      [
        "04 · 實驗室",
        "機器，X 光透視。",
        "老虎機的真實數學在你的裝置上運行：流水陷阱、輪盤旁的三個夜晚、provably-fair 的三杯遊戲。不是警告——是在你眼前旋轉的真實數字。"
      ],
      [
        "05 · 誠實",
        "我們無法封鎖的東西。",
        "另一部手機。一個我們從未聽說過的 VPN。一次恢復出廠設定。你自己的 72 小時。沒有任何應用能封鎖這些——承諾更多的人在說謊。0bet 是一堵帶有一扇誠實的門的牆，而那扇門有一個證人。"
      ],
      [
        "06 · 隱私",
        "什麼都不離開裝置。幾乎。",
        "沒有帳戶，沒有分析，沒有廣告。計數、金錢、衝動——一切都活在你的手機裡。唯一的例外是證人脈搏，而且只有當你打開它：一個匿名的心跳——天數和盾的狀態。永遠不是你的名字，永遠不是你的應用。"
      ]
    ],
    "sub": "0bet 用 Apple 自家的螢幕使用時間封鎖你 iPhone 上的賭場，把決定鎖定 72 小時，並且——如果你願意——悄悄向你信任的那一個人展示你的防護是否還活著。",
    "title": "0bet — 每天零注。iPhone 的反賭博工具。",
    "witnessLink": "查看即時證人頁面"
  }
};


// Accept-Language negotiation: exact tag first, then base language, zh resolved
// to Hans/Hant by region/script hint, en as the floor. Languages follow the app's 34.
function pickLang(header) {
  const supported = Object.keys(LAND);
  const parts = (header || '').toLowerCase().split(',').map(s => s.split(';')[0].trim()).filter(Boolean);
  for (const p of parts) {
    if (p.startsWith('zh')) {
      if (/hant|tw|hk|mo/.test(p) && supported.includes('zh-Hant')) return 'zh-Hant';
      if (supported.includes('zh-Hans')) return 'zh-Hans';
    }
    if (supported.includes(p)) return p;
    const base = p.split('-')[0];
    const hit = supported.find(s => s.toLowerCase() === base || s.toLowerCase().startsWith(base + '-'));
    if (hit) return hit;
  }
  return 'en';
}

const LAND_ORDER = ['en','ru','de','fr','es','it','pt','nl','pl','uk','sv','nb','da','fi','cs','sk','hr','sl','hu','ro','tr','ca','vi','id','ms','el','he','ar','hi','ja','ko','th','zh-Hans','zh-Hant'];

function landing(lang, canonicalUrl = 'https://0bet.mom/') {
  const c = LAND[lang];
  const sections = c.sections.map(([cap, h, p], i) => {
    const extra = i === 2
      ? '<a class="wl" href="/w/' + DEMO_TOKEN + '">' + c.witnessLink + (lang === 'he' || lang === 'ar' ? ' ←' : ' →') + '</a>'
      : '';
    return '<section><div class="cap">' + cap + '</div><h2>' + h + '</h2><p>' + p + '</p>' + extra + '</section>';
  }).join('\n');
  const endonyms = {
    en: 'English', ru: 'Русский', de: 'Deutsch', fr: 'Français', es: 'Español', it: 'Italiano',
    pt: 'Português', nl: 'Nederlands', pl: 'Polski', uk: 'Українська', sv: 'Svenska', nb: 'Norsk',
    da: 'Dansk', fi: 'Suomi', cs: 'Čeština', sk: 'Slovenčina', hr: 'Hrvatski', sl: 'Slovenščina',
    hu: 'Magyar', ro: 'Română', tr: 'Türkçe', ca: 'Català', vi: 'Tiếng Việt', id: 'Indonesia',
    ms: 'Bahasa Melayu', el: 'Ελληνικά', he: 'עברית', ar: 'العربية', hi: 'हिन्दी', ja: '日本語',
    ko: '한국어', th: 'ไทย', 'zh-Hans': '简体中文', 'zh-Hant': '繁體中文',
  };
  const order = LAND_ORDER;
  const picker = '<details class="langpick"><summary>' + (endonyms[lang] || lang) + '</summary><div>' +
    order.filter(l => l !== lang).map(l => '<a href="' + (l === 'en' ? '/' : '/?lang=' + l) + '" hreflang="' + l + '">' + endonyms[l] + '</a>').join('') +
    '</div></details>';
  const alternates = order.map(l => '<link rel="alternate" hreflang="' + l + '" href="' + (l === 'en' ? 'https://0bet.mom/' : 'https://0bet.mom/?lang=' + l) + '">').join('\n') + '\n<link rel="alternate" hreflang="x-default" href="https://0bet.mom/">';
  const jsonld = JSON.stringify({
    '@context': 'https://schema.org', '@type': 'MobileApplication',
    name: '0bet', operatingSystem: 'iOS', applicationCategory: 'HealthApplication',
    offers: { '@type': 'Offer', price: '0', priceCurrency: 'USD' },
    description: c.desc, url: canonicalUrl,
  });
  return `<!doctype html><html lang="${lang}"${lang === 'he' || lang === 'ar' ? ' dir="rtl"' : ''}><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${c.title}</title>
<meta name="description" content="${c.desc}">
<meta property="og:type" content="website">
<meta property="og:url" content="${canonicalUrl}">
<meta property="og:title" content="${c.title}">
<meta property="og:description" content="${c.desc}">
<meta property="og:image" content="https://0bet.mom/og.png">
<meta property="og:image:width" content="1200"><meta property="og:image:height" content="630">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="data:image/svg+xml,${encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><rect width="100" height="100" fill="#000"/><g fill="none" stroke="#fff" stroke-linecap="round"><circle cx="30" cy="70" r="15" stroke-width="7"/><circle cx="67" cy="77" r="16" stroke-width="7"/><path d="M 31 55 C 33 38 43 25 60 17" stroke-width="6"/><path d="M 66 61 C 64 45 62 30 60 17" stroke-width="6"/><line x1="13" y1="9" x2="91" y2="93" stroke-width="9"/></g></svg>')}">
<link rel="canonical" href="${canonicalUrl}">
${alternates}
<script type="application/ld+json">${jsonld}</script>
<style>
:root { color-scheme: dark; }
* { margin: 0; box-sizing: border-box; border-radius: 0 !important; }
body { background: #000; color: #fff; font-family: -apple-system, 'Helvetica Neue', sans-serif; }
.wrap { max-width: 660px; margin: 0 auto; padding: 88px 24px 72px; }
.cap { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .14em; color: #555; }
.over { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .18em; color: #8a8a8a; margin-top: 34px; }
h1 { font-size: clamp(34px, 6vw, 56px); font-weight: 700; letter-spacing: -0.02em; margin-top: 12px; }
.sub { font-size: 17px; line-height: 1.6; color: #c9c9c9; margin-top: 18px; max-width: 33em; }
section { border-top: 1px solid #1f1f1f; margin-top: 46px; padding-top: 30px; }
h2 { font-size: 24px; font-weight: 700; margin-top: 10px; }
section p { font-size: 15.5px; line-height: 1.65; color: #c9c9c9; margin-top: 12px; max-width: 36em; }
.wl { display: inline-block; margin-top: 14px; font-family: ui-monospace, monospace; font-size: 12px; letter-spacing: .1em; color: #fff; text-decoration: none; border: 1px solid #3a3a3a; padding: 10px 14px; }
.wl:hover { background: #fff; color: #000; }
.langpick { position: absolute; top: 18px; inset-inline-end: 20px; font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .08em; z-index: 5; }
.langpick summary { cursor: pointer; color: #8a8a8a; list-style: none; padding: 6px 10px; border: 1px solid #2a2a2a; user-select: none; }
.langpick summary:hover { color: #fff; }
.langpick[open] summary { color: #fff; border-color: #3a3a3a; }
.langpick div { position: absolute; inset-inline-end: 0; margin-top: 4px; background: #0a0a0a; border: 1px solid #2a2a2a; max-height: 60vh; overflow-y: auto; min-width: 150px; }
.langpick a { display: block; color: #8a8a8a; text-decoration: none; padding: 8px 12px; }
.langpick a:hover { color: #000; background: #fff; }
body { position: relative; }
.oss { border: 1px solid #3a3a3a; margin-top: 52px; padding: 26px 22px; }
.oss h2 { margin-top: 0; }
.oss p { font-size: 15.5px; line-height: 1.65; color: #c9c9c9; margin-top: 12px; }
.gh { display: block; margin-top: 18px; background: #fff; color: #000; font-family: ui-monospace, monospace; font-size: 13px; font-weight: 700; letter-spacing: .1em; text-decoration: none; text-align: center; padding: 15px 12px; }
.store { display: flex; gap: 10px; margin-top: 26px; flex-wrap: wrap; }
.stbtn { flex: 1; min-width: 150px; font-family: ui-monospace, monospace; font-size: 13px; font-weight: 700; letter-spacing: .1em; text-decoration: none; text-align: center; padding: 14px 10px; border: 1px solid #fff; color: #000; background: #fff; }
a.stbtn:hover { background: #000; color: #fff; }
span.stbtn { background: transparent; color: #555; border-color: #2a2a2a; cursor: default; }
.stnote { width: 100%; font-family: ui-monospace, monospace; font-size: 10px; letter-spacing: .08em; color: #555; margin-top: 2px; }
footer { margin-top: 64px; }
footer .f1 { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .14em; color: #555; }
footer .f2 { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .1em; color: #333; margin-top: 8px; }
footer .f3 { font-family: ui-monospace, monospace; font-size: 11px; letter-spacing: .1em; color: #555; margin-top: 12px; }
footer .f3 a { color: inherit; }
/* the cherry assembles, then the slash strikes — the same second as the app's launch */
.d1, .d2 { stroke-dasharray: 130; animation: drawin 0.9s ease-out; }
.d2 { animation-delay: 0.15s; animation-fill-mode: backwards; }
.d3 { stroke-dasharray: 115; animation: drawin 0.28s ease-in 1.05s backwards; }
@keyframes drawin { from { stroke-dashoffset: 130; } to { stroke-dashoffset: 0; } }
@media (prefers-reduced-motion: reduce) { .d1, .d2, .d3 { animation: none; } }
</style></head><body>${picker}<div class="wrap">
${CHERRY_SVG}
<div class="over">${c.over}</div>
<h1>${c.h1}</h1>
<p class="sub">${c.sub}</p>
<div class="store">${STORE_LIVE
  ? '<a class="stbtn" href="' + STORE_URL + '" rel="noopener">' + c.dlIphone + '</a><a class="stbtn" href="' + STORE_URL + '" rel="noopener">' + c.dlMac + '</a>'
  : '<span class="stbtn">' + c.dlIphone + '</span><span class="stbtn">' + c.dlMac + '</span><div class="stnote">' + c.dlNote + '</div>'}
</div>
${sections}
<div class="oss"><h2>${c.ossH}</h2><p>${c.ossP}</p><a class="gh" href="https://github.com/egorfedorov/0bet" rel="noopener">${c.ossBtn}</a></div>
<footer><div class="f1">${c.footer}</div><div class="f2">${c.fine}</div><div class="f3"><a href="https://x.com/egorfdrv" rel="me">by @egorfdrv</a> · <a href="/privacy">privacy</a></div></footer>
</div><script defer src="/privacy-pop.js" data-mode="info" data-privacy-href="/privacy"></script></body></html>`;
}


// The App Store link is deterministic from the app id and covers BOTH platforms
// through universal purchase — one URL, the store shows what the visitor's device runs.
// False while in review: the buttons render honestly as "soon" and point nowhere.
// Flip to true and redeploy the moment the approval mail lands.
const STORE_LIVE = false;
const STORE_URL = 'https://apps.apple.com/app/id6846932500';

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

  return `<!doctype html><html lang="${lang}"${lang === 'he' || lang === 'ar' ? ' dir="rtl"' : ''}><head><meta charset="utf-8">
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

    if (url.pathname === '/privacy-pop.js') {
      return new Response(PRIVACY_POP_JS, {
        headers: { 'content-type': 'text/javascript; charset=utf-8', 'cache-control': 'public, max-age=3600' } });
    }

    if (url.pathname === '/privacy' || url.pathname === '/privacy.html') {
      const html = PRIVACY_HTML.replace('</body>', '<script defer src="/privacy-pop.js" data-mode="info" data-privacy-href="/privacy"></script></body>');
      return new Response(html, {
        headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=300' } });
    }

    if (url.pathname === '/robots.txt') {
      return new Response('User-agent: *\nAllow: /\nDisallow: /w/\nDisallow: /api/\nSitemap: https://0bet.mom/sitemap.xml\n', {
        headers: { 'content-type': 'text/plain; charset=utf-8' } });
    }

    if (url.pathname === '/sitemap.xml') {
      const alternates = LAND_ORDER.map(l => '<xhtml:link rel="alternate" hreflang="' + l + '" href="' + (l === 'en' ? 'https://0bet.mom/' : 'https://0bet.mom/?lang=' + l) + '"/>').join('') +
        '<xhtml:link rel="alternate" hreflang="x-default" href="https://0bet.mom/"/>';
      const urls = ['https://0bet.mom/', ...LAND_ORDER.filter(l => l !== 'en').map(l => 'https://0bet.mom/?lang=' + l)]
        .map(loc => '<url><loc>' + loc + '</loc><changefreq>weekly</changefreq>' + alternates + '</url>').join('\n');
      return new Response('<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xhtml="http://www.w3.org/1999/xhtml">' + urls + '</urlset>', {
        headers: { 'content-type': 'application/xml; charset=utf-8' } });
    }

    if (url.pathname === '/') {
      const forced = url.searchParams.get('lang');
      const explicit = !!(forced && LAND[forced]);
      const lang = explicit ? forced : pickLang(request.headers.get('accept-language'));
      const canonical = explicit && lang !== 'en' ? 'https://0bet.mom/?lang=' + lang : 'https://0bet.mom/';
      return new Response(landing(lang, canonical), {
        headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=300', 'vary': 'Accept-Language' },
      });
    }

    return new Response('not found', { status: 404 });
  },
};
