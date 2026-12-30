/**
 * The guides, in French only for now. The footer, the sitemap and each guide's
 * own page read this list. A guide's text lives in its page, not in
 * src/i18n: that catalogue requires an English value for every key.
 */
export interface Guide {
  path: string;
  /** Name of the guide in links and breadcrumbs. */
  title: string;
  published: string;
  /** When its text last changed. Update it then, and only then. */
  updated: string;
}

export const INSTAGRAM_HOURS: Guide = {
  path: '/guides/bloquer-instagram-certaines-heures',
  title: 'Bloquer Instagram à certaines heures',
  published: '2026-12-30',
  updated: '2026-12-30',
};

export const GUIDES: readonly Guide[] = [INSTAGRAM_HOURS];
