import type { Lang } from './i18n';

/**
 * The guides. The footer, the sitemap and each guide's own page read this
 * list. A guide's text lives in its page, one per language, not in src/i18n:
 * each version is written for its readers, and English may come later.
 */
export interface GuidePage {
  /** Full address, in the language's own words: people search with them. */
  path: string;
  /** Name of the guide in links and breadcrumbs. */
  title: string;
  published: string;
  /** When its text last changed. Update it then, and only then. */
  updated: string;
}

/** A language left out has no version of the guide: nothing links to one. */
export type Guide = Partial<Record<Lang, GuidePage>>;

export const INSTAGRAM_HOURS = {
  fr: {
    path: '/guides/bloquer-instagram-certaines-heures',
    title: 'Bloquer Instagram à certaines heures',
    published: '2026-12-30',
    updated: '2026-12-30',
  },
  en: {
    path: '/en/guides/block-instagram-at-certain-times',
    title: 'Block Instagram at certain times',
    published: '2026-12-30',
    updated: '2026-12-30',
  },
} satisfies Guide;

export const GUIDES: readonly Guide[] = [INSTAGRAM_HOURS];
