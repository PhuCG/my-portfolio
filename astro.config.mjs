// @ts-check
import { defineConfig } from 'astro/config';

// Static site: one HTML page, inlined CSS, a few KB of JS.
export default defineConfig({
  site: 'https://phucg.cg-solo.space',
  build: { inlineStylesheets: 'always', assets: '_assets' },
  compressHTML: true,
  devToolbar: { enabled: false },
  // Icons stay separate, cacheable files instead of base64 repeated in the HTML.
  vite: { build: { assetsInlineLimit: 0 } },
});
