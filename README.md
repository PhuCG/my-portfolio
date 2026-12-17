# my-portfolio

Personal site of Phu Nguyen: https://phucg.cg-solo.space

A static site built with [Astro](https://astro.build). One HTML page with inlined CSS, about 1 KB of JavaScript, and responsive WebP images, so it scrolls natively on every browser, iPhone included.

## Develop

```bash
pnpm install
pnpm dev        # http://localhost:4321
pnpm build      # writes dist/
pnpm preview    # serves dist/
```

Node 22.22 or later (`.nvmrc`).

## Where things are

| What | Where |
|---|---|
| All text and data | `src/data/content.json`: edit text here, never in the components |
| Page and sections | `src/pages/index.astro`, `src/components/` |
| Colours, type, layout, motion | `src/styles/global.css` (Midnight Cobalt tokens at the top) |
| Script (reveal, count-up, marquee pause) | `src/scripts/main.ts` |
| Images, icons, font sources | `assets/portfolio/` (resized at build time) |
| Font served to the page | `public/fonts/host-grotesk.woff2` (Latin subset of Host Grotesk) |
| Static files, cache headers | `public/` (`_headers`, favicon, OG image) |

## Deploy

GitHub Actions (`.github/workflows/deploy.yml`) builds and deploys to Cloudflare Workers:

- Pull request: preview at `pr-<number>-phucg-portfolio.<account>.workers.dev`
- Merge into `main` (or a `v*` tag): production
