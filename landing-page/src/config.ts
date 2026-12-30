/**
 * The publisher's details, shown on both legal pages in both languages.
 *
 * Centralised so they can't drift between pages. Hydravia is published by
 * a private individual (no company): Swiss unfair competition law (LCD art.
 * 3 al. 1 let. s) asks an online seller for their identity, a postal
 * address (not a PO box alone) and an email.
 */

/** Who publishes the app and the site. */
export const LEGAL_ENTITY = 'Nicolas Meuwly';

/**
 * Postal address, without the country: the pages add it in their own
 * language. Governing law and courts follow from it (Swiss law, the courts
 * of the publisher's domicile, canton of Fribourg).
 */
export const LEGAL_ADDRESS = 'Route de Fétigny 11, 1482 Cugy FR';

/**
 * Contact address for support and privacy requests.
 *
 * Apple requires a working support URL or email on the App Store listing, and
 * GDPR requires a reachable contact for data-subject requests. A personal
 * inbox works, but a dedicated alias ages better.
 */
export const CONTACT_EMAIL = 'contact@hydravia.app';

/**
 * True once CONTACT_EMAIL is a real address.
 *
 * While it is still a placeholder, the templates render it as plain text
 * instead of a `mailto:` link — a link built from the placeholder opens an
 * empty draft addressed to nonsense, which looks worse than no link at all.
 */
export const HAS_CONTACT_EMAIL = !CONTACT_EMAIL.startsWith('[');

/**
 * The app's numeric App Store id. Safari on iPhone shows its "Open in App
 * Store" banner for it.
 */
export const APP_STORE_ID = '6821415336';

/**
 * App Store listing URL, without a country: Apple sends each visitor to
 * their own storefront. Emptying it turns the download buttons back into
 * greyed "Coming soon" ones.
 */
export const APP_STORE_URL = `https://apps.apple.com/app/id${APP_STORE_ID}`;

/**
 * Prices as numbers, for the structured data search engines read. They must
 * match the copy in src/i18n and App Store Connect.
 */
export const PRICES = { currency: 'EUR', monthly: 2.99, yearly: 19.99, lifetime: 39.99 } as const;

/** Date shown on each legal page, by path. Update a page's date whenever its
 * text changes, and only then. */
export const LEGAL_UPDATED = {
  '/privacy': '2026-12-30',
  '/terms': '2026-11-06',
} as const;

/** When the home page's content last changed, for the sitemap. Update
 * whenever its copy or its screenshots change. */
export const HOME_UPDATED = '2026-12-30';

/** When the press page's texts, images or film last changed, for the sitemap. */
export const PRESS_UPDATED = '2026-12-30';

/** The day the app came out on the App Store. */
export const RELEASE_DATE = '2026-12-01';

/** Subscription products, mirroring App Store Connect (StoreKit 2). */
export const PRODUCTS = {
  monthly: 'com.nicomeuwly.hydravia.pro.monthly',
  yearly: 'com.nicomeuwly.hydravia.pro.yearly',
  lifetime: 'com.nicomeuwly.hydravia.pro.lifetime',
  trialDays: 7,
} as const;
