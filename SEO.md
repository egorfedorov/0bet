# SEO.md — yakseo layer for 0bet.mom

Generated 2026-12-18 from the live yakseo ledger. Do not edit by hand;
regenerate with `seoops/scripts/gen-seo-md.py`. This is a repository snapshot:
if it conflicts with the live ledger or the yakseo MCP, the ledger/MCP wins.

You are working in a repository whose search presence is **actively measured**.
yakseo runs controlled SEO experiments here. Breaking measurement discipline
destroys the only evidence we have. Read fully before touching metadata,
titles, sitemaps, robots, canonicals, hreflang, redirects, app-store metadata,
or page templates.

## Hard rules for any agent

1. **Never touch an actively measuring scope** — listed below — except for the
   experiment owner. A "small improvement" mid-window invalidates attribution.
2. Every user-facing SEO/ASO-affecting change (titles, templates, internal
   linking, new pages, redirects, robots, store metadata) must be **registered**:
   append to the yakseo ledger via MCP (`register_change`) or tell the owner.
   Unregistered changes are noise in every active experiment.
3. One hypothesis per scope per window. Don't stack changes.
4. No fabricated proof: no invented reviews, stats, or authority claims.
5. Honest 404/410 for dead pages; never soft-404; never redirect-to-home.

## Active experiments — DO NOT TOUCH these scopes

- none right now

## Open opportunities (planned, not yet shipped)

- none currently open

## Standing product notes

- Localized landing pages intentionally live at query URLs such as `?lang=ru`; keep every localized URL self-canonical and never canonicalize it to the English root. Moving to path locales is a redirect/continuity project, not a copy edit.

## How to register a change

MCP endpoint lives on the machine host (`https://api.yakseo.monster/mcp`,
bearer token in the owner's env; `https://dash.yakseo.monster/mcp` is a
legacy alias during migration). If unreachable — note the change in your
commit message with the prefix `seo:` and the owner syncs it.
