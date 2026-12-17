import type { ImageMetadata } from 'astro';
import content from '../data/content.json';

export const site = content as any;

/** The new CV file does not exist yet: every "Download CV" button stays
 *  hidden until it does (HANDOFF §7 "Còn thiếu"). */
export const CV_AVAILABLE = false;

/** Resolves an href from content: "links.email" → the URL in `links`.
 *  Returns null when the target is not available (the CV). */
export function href(v: string | null | undefined): string | null {
  if (!v) return null;
  if (v.startsWith('links.')) {
    const key = v.slice(6);
    if (key === 'cv' && !CV_AVAILABLE) return null;
    return site.links[key] ?? null;
  }
  return v;
}

const rasters = import.meta.glob<{ default: ImageMetadata }>(
  [
    '/assets/portfolio/**/*.webp',
    // Spare captures the page does not use (HANDOFF §7).
    '!/assets/portfolio/projects/goobne-web.webp',
    '!/assets/portfolio/projects/papercove-web.webp',
    '!/assets/portfolio/projects/play-in-the-box-app-products.webp',
  ],
  { eager: true },
);

/** Image metadata for a content path such as "assets/portfolio/x.webp". */
export function raster(path: string): ImageMetadata {
  const m = rasters['/' + path];
  if (!m) throw new Error(`Missing image: ${path}`);
  return m.default;
}

const techSvgs = import.meta.glob<string>('/assets/portfolio/icons/tech/*.svg', {
  eager: true,
  query: '?url',
  import: 'default',
});

/** URL of a one-colour tech icon by Simple Icons slug. */
export function techIcon(slug: string | null | undefined): string | null {
  if (!slug) return null;
  const u = techSvgs[`/assets/portfolio/icons/tech/${slug}.svg`];
  if (!u) throw new Error(`Missing tech icon: ${slug}`);
  return u;
}
