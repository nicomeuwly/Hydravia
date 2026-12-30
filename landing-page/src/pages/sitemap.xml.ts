import type { APIRoute } from 'astro';
import { LANGS, localePath } from '../i18n';
import { HOME_UPDATED, LEGAL_UPDATED, PRESS_UPDATED } from '../config';
import { GUIDES } from '../guides';

/**
 * Sitemap generated from the route list rather than hand-maintained, so a new
 * page cannot be added and silently left out. Each entry declares its
 * alternates, which is how Google learns the two language versions are the
 * same page rather than duplicates. The guides exist in French only, so they
 * declare none.
 */
const PAGES = ['', '/press', '/privacy', '/terms'] as const;

/** When each page's content last changed, not when the site was last built:
 * Google stops trusting `lastmod` when it moves without the page moving.
 * (No `priority`: Google ignores it.) */
const LASTMOD = { '': HOME_UPDATED, '/press': PRESS_UPDATED, ...LEGAL_UPDATED };

export const GET: APIRoute = ({ site }) => {
  const base = site ?? new URL('https://www.hydravia.app');
  const abs = (p: string) => new URL(p, base).href;

  const urls = PAGES.flatMap((path) =>
    LANGS.map((lang) => {
      const alternates = LANGS.map(
        (l) =>
          `    <xhtml:link rel="alternate" hreflang="${l}" href="${abs(localePath(l, path))}"/>`,
      ).join('\n');

      return `  <url>
    <loc>${abs(localePath(lang, path))}</loc>
    <lastmod>${LASTMOD[path]}</lastmod>
${alternates}
  </url>`;
    }),
  )
    .concat(
      GUIDES.map(
        (g) => `  <url>
    <loc>${abs(g.path)}</loc>
    <lastmod>${g.updated}</lastmod>
  </url>`,
      ),
    )
    .join('\n');

  const xml = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"
        xmlns:xhtml="http://www.w3.org/1999/xhtml">
${urls}
</urlset>
`;

  return new Response(xml, {
    headers: { 'Content-Type': 'application/xml; charset=utf-8' },
  });
};
