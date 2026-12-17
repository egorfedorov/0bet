#!/usr/bin/env node
// Verifies the public SEO contract of witness/worker.js without touching D1.
import { copyFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import assert from 'node:assert/strict';

const dir = mkdtempSync(join(tmpdir(), 'zerobet-witness-seo-'));
const mod = join(dir, 'worker.mjs');
copyFileSync(new URL('./worker.js', import.meta.url), mod);
const worker = (await import(mod)).default;

async function get(path) {
  const res = await worker.fetch(new Request('https://0bet.mom' + path), {});
  return { res, text: await res.text() };
}
const canonical = (html) => /<link rel="canonical" href="([^"]+)">/.exec(html)?.[1];
const alt = (html, lang) => new RegExp(`<link rel="alternate" hreflang="${lang}" href="([^"]+)"`).exec(html)?.[1];

const root = await get('/');
assert.equal(root.res.status, 200);
assert.equal(canonical(root.text), 'https://0bet.mom/');
assert.equal(alt(root.text, 'en'), 'https://0bet.mom/');
assert.equal(alt(root.text, 'ru'), 'https://0bet.mom/?lang=ru');

const en = await get('/?lang=en');
assert.equal(canonical(en.text), 'https://0bet.mom/');
const ru = await get('/?lang=ru');
assert.equal(canonical(ru.text), 'https://0bet.mom/?lang=ru');

const sitemap = await get('/sitemap.xml');
assert.match(sitemap.res.headers.get('content-type'), /xml/);
assert.equal((sitemap.text.match(/<url>/g) || []).length, 34);
assert.ok(!sitemap.text.includes('<loc>https://0bet.mom/?lang=en</loc>'));
assert.ok(sitemap.text.includes('hreflang="en" href="https://0bet.mom/"'));
assert.ok(sitemap.text.includes('hreflang="ru" href="https://0bet.mom/?lang=ru"'));

const privacy = await get('/privacy');
assert.equal(canonical(privacy.text), 'https://0bet.mom/privacy');
assert.match(privacy.text, /<meta name="description"/);

rmSync(dir, { recursive: true, force: true });
console.log('witness seo checks ok');
