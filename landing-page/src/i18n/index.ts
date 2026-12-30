/**
 * Site copy, in the two languages the landing page ships.
 *
 * Same approach as the app's src/core/i18n: French is the source of truth and
 * exports the key type, so an English catalogue missing a key fails the build
 * instead of silently rendering `undefined`.
 *
 * The voice matches the app: second person, "tu" in French, playful but never
 * shouty. Product claims here must stay true to what the app actually does:
 * see the native app's Localizable.xcstrings for the in-product wording.
 *
 * House rules for this copy:
 *   - No em-dashes (—). Use a colon, a comma or a full stop instead.
 *   - No mention of Android. The app ships on iOS and nothing promises more.
 *   - Avoid gendered past participles in French ("tu es pris", not "absorbé"),
 *     since the reader's gender is unknown.
 */

export const LANGS = ['fr', 'en'] as const;
export type Lang = (typeof LANGS)[number];

export const fr = {
  'a11y.skip': 'Aller au contenu',
  'a11y.langSwitch': 'Changer de langue',

  'nav.how': 'Le rituel',
  'nav.features': 'Fonctionnalités',
  'nav.pricing': 'Tarifs',
  'nav.faq': 'Questions',
  'nav.cta': 'Télécharger',

  // ── Hero ──────────────────────────────────────────────────────────────────
  'hero.badge': 'iPhone et Apple Watch',
  // The slogan is the big text; the headline under it is the page's h1 and
  // says what the app is, in the words people search for.
  'hero.slogan': 'Bois.\nDébloque.\nAvance.',
  'hero.title': 'L’app qui bloque tes apps jusqu’à ce que tu boives',
  'hero.body':
    'Hydravia est l’app iPhone et Apple Watch qui te fait vraiment boire : à l’heure du rappel, les apps de ton choix se verrouillent. Tu bois ton verre, tout se débloque. Sans caméra, sans compte.',
  'hero.cta': 'Télécharger sur l’App Store',
  'hero.soon': 'Bientôt disponible',
  'hero.ctaNote': 'Gratuit · Pro avec 7 jours d’essai',
  'hero.chip': 'apps débloquées',
  'hero.shotAlt':
    'Écran d’accueil de Hydravia : 1 650 ml bus sur un objectif de 2 300 ml, avec le niveau d’eau qui monte.',

  // ── Problem ───────────────────────────────────────────────────────────────
  'problem.title': 'Tu sais qu’il faut boire.\nCe n’est pas le problème.',
  'problem.body':
    'Les apps d’hydratation envoient une notification de plus, tu la balaies, et rien ne change. Le rappel passif ne marche pas : il demande de la volonté au pire moment, quand tu es déjà pris par autre chose.',
  'problem.kicker':
    'Hydravia ne te rappelle pas de boire. Il rend l’instant impossible à ignorer.',

  // ── How it works ──────────────────────────────────────────────────────────
  'how.eyebrow': 'LE RITUEL',
  'how.title': 'Trois temps, quelques secondes',
  'how.step1.title': 'Le verrou tombe',
  'how.step1.body':
    'À l’intervalle que tu as choisi, les apps que tu as sélectionnées se bloquent. Uniquement pendant tes heures actives, jamais la nuit.',
  'how.step2.title': 'Tu dis comment tu vas',
  'how.step2.body':
    'Une seule question. Ta réponse et ce que tu as déjà bu (et, avec Pro, la météo du jour) donnent la quantité juste, pas un chiffre au hasard.',
  'how.step3.title': 'Tu bois, tu reprends la main',
  'how.step3.body':
    'Tu confirmes, et le verrou se lève jusqu’au prochain rappel. Le niveau d’eau monte derrière l’écran. Objectif atteint ? Le verrou se repose jusqu’au lendemain.',
  'how.shotAlt':
    'Écran de Hydravia demandant « Comment tu te sens, là, maintenant ? » avec une jauge de soif à faire glisser.',
  'how.doseAlt':
    'Hydravia affichant une quantité recommandée de 530 ml, des boutons moins et plus pour l’ajuster, et le bouton « J’ai bu ».',

  // ── Features ──────────────────────────────────────────────────────────────
  'feat.eyebrow': 'CE QUI CHANGE',
  'feat.title': 'Pensé pour tenir dans la durée',

  'feat.dose.title': 'La quantité juste, calculée pour toi',
  'feat.dose.body':
    'Ton poids fixe l’objectif. Ce que tu as déjà bu, le temps qu’il reste avant le coucher, ta soif du moment et, avec Pro, la température extérieure ajustent chaque verre.',

  'feat.lock.title': 'Un vrai verrou, pas une notification',
  'feat.lock.body':
    'Hydravia s’appuie sur Temps d’écran d’Apple pour bloquer les apps que tu choisis. C’est toi qui décides lesquelles : Instagram et TikTok, ou rien du tout.',

  'feat.streak.title': 'Ta régularité, sans culpabilité',
  'feat.streak.body':
    'Une semaine d’un coup d’œil, ta série en cours, ton record. De quoi te motiver, sans jamais te faire la morale.',

  'feat.pause.title': 'Objectif atteint, tu as la paix',
  'feat.pause.body':
    'Dès que ton objectif du jour est atteint, les rappels s’arrêtent et le verrou se repose jusqu’au lendemain. Pas un rappel de trop.',

  'feat.streakAlt':
    'Écran de régularité de Hydravia : série en cours de 12 jours, 21 objectifs atteints et graphique de la semaine dernière.',

  // ── Widgets & Apple Watch ─────────────────────────────────────────────────
  'every.eyebrow': 'PARTOUT OÙ TU REGARDES',
  'every.title': 'Ton eau, d’un coup d’œil',
  'every.widgets.title': 'Des widgets qui servent vraiment',
  'every.widgets.body':
    'Ta progression sur l’écran d’accueil, gratuitement. Avec Pro, ajoute un verre depuis le widget sans ouvrir l’app, et suis ta journée sur l’écran verrouillé.',
  'every.watch.title': 'Et sur ton Apple Watch',
  'every.watch.body':
    'L’eau du jour qui monte dans l’écran, l’heure du prochain rappel, tes sept derniers jours et des complications pour ton cadran. Avec Pro, règle ta quantité à la couronne et verse ton verre depuis ton poignet.',
  'every.widgetAlt': 'Écran d’accueil de l’iPhone avec le widget Hydravia : la progression du jour (1 650 ml sur 2 300 ml, 72 %) et l’heure du prochain rappel.',
  'every.watchAlt': 'Hydravia sur Apple Watch : l’eau du jour, l’ajout d’un verre et les sept derniers jours.',

  // ── Pricing ───────────────────────────────────────────────────────────────
  'price.eyebrow': 'TARIFS',
  'price.title': 'Gratuit pour commencer',
  'price.free.name': 'Gratuit',
  'price.free.price': '0 €',
  'price.free.per': 'pour toujours',
  'price.free.f1': 'Suivi de l’eau et historique complet',
  'price.free.f2': 'Rappels pendant tes heures actives',
  'price.free.f3': 'Le rituel sur une app',
  'price.free.f4': 'Widget de progression, Apple Watch et complications',
  'price.pro.name': 'Hydravia Pro',
  'price.pro.price': '2,99 €',
  'price.pro.per': 'par mois',
  'price.pro.alt': 'ou 19,99 € par an, ou 39,99 € une fois pour toutes',
  'price.pro.lead': 'Tout le gratuit, plus :',
  'price.pro.f1': 'Autant d’apps et de sites verrouillés que tu veux',
  'price.pro.f2': 'La dose ajustée à la météo du jour',
  'price.pro.f3': 'Widgets d’ajout rapide et d’écran verrouillé',
  'price.pro.f4': 'Verser un verre depuis ton Apple Watch',
  'price.pro.trial': '7 jours d’essai sur les abonnements',
  'price.note': 'Prix en euros. L’App Store affiche le prix dans ta devise.',

  // ── Privacy strip ─────────────────────────────────────────────────────────
  'privacy.title': 'Local d’abord. Vraiment.',
  'privacy.p1': 'Aucun compte à créer',
  'privacy.p2': 'Ton historique reste sur ton iPhone et ta montre',
  'privacy.p3': 'Aucun traqueur publicitaire',
  'privacy.p4': 'Hydravia ne lit aucune de tes données Temps d’écran',
  'privacy.link': 'Lire la politique de confidentialité',

  // ── FAQ ───────────────────────────────────────────────────────────────────
  'faq.eyebrow': 'QUESTIONS',
  'faq.title': 'Ce qu’on nous demande',

  'faq.q1': 'Est-ce que ça bloque vraiment mon téléphone ?',
  'faq.a1':
    'Ça bloque les apps que tu as choisies, pas le téléphone entier. Les appels, les messages et tout ce que tu n’as pas sélectionné restent accessibles. Et uniquement pendant tes heures actives.',

  'faq.q12': 'Faut-il prendre une photo pour prouver que j’ai bu ?',
  'faq.a12':
    'Non. Hydravia n’utilise ni la caméra ni tes photos : pas de selfie, pas de verre à photographier. Tu confirmes que tu as bu et le verrou se lève jusqu’au prochain rappel. Aucun compte à créer non plus.',

  'faq.q2': 'Et si j’ai vraiment besoin de mon app maintenant ?',
  'faq.a2':
    'Le rituel prend quelques secondes : tu réponds à une question et tu confirmes. Rien ne t’oblige à boire pour de vrai, Hydravia te fait confiance. L’idée est de créer un temps d’arrêt, pas une prison.',

  'faq.q3': 'Pourquoi une autorisation Temps d’écran ?',
  'faq.a3':
    'C’est la seule façon, sur iOS, de bloquer d’autres apps. Apple encadre cet accès très strictement : Hydravia peut poser un verrou, mais ne peut lire aucune de tes statistiques d’usage. Tu peux retirer l’autorisation à tout moment dans les réglages.',

  'faq.q4': 'Comment la quantité est-elle calculée ?',
  'faq.a4':
    'L’objectif quotidien se calcule à partir de ton poids : environ 33 ml par kilo, toujours entre 1,5 et 4 litres. Chaque verre répartit ensuite ce qu’il te reste à boire sur les rappels qui précèdent ton heure de coucher, puis s’ajuste selon ta soif et, avec Pro, la température extérieure.',

  'faq.q5': 'Combien ça coûte ?',
  'faq.a5':
    'Le suivi, les rappels, le widget de progression, l’Apple Watch et le rituel sur une app sont gratuits. Hydravia Pro débloque le reste : abonnement mensuel ou annuel avec sept jours d’essai, annulable à tout moment depuis les réglages de ton téléphone (on te prévient avant la fin de l’essai), ou achat à vie en un seul paiement.',

  'faq.q6': 'Est-ce que ça marche avec l’Apple Watch ?',
  'faq.a6':
    'Oui. L’app Apple Watch affiche l’eau du jour et le prochain rappel, avec des complications pour ton cadran, gratuitement. Avec Pro, tu ajoutes un verre depuis ta montre. L’iPhone garde l’historique : les deux échangent directement, sans passer par un serveur.',

  'faq.q7': 'Que se passe-t-il quand j’atteins mon objectif ?',
  'faq.a7':
    'Les rappels du jour s’arrêtent et le verrou se repose jusqu’au lendemain. Si tu relèves ton objectif ou supprimes un verre, ils reprennent.',

  'faq.q8': 'Combien d’eau faut-il boire par jour ?',
  'faq.a8':
    'L’Autorité européenne de sécurité des aliments (EFSA) recommande environ 2 litres d’eau par jour pour une femme adulte et 2,5 litres pour un homme, aliments compris : ils en apportent à peu près 20 %. Hydravia calcule ton propre objectif à partir de ton poids, environ 33 ml par kilo.',
  'faq.src8': 'Source : EFSA, valeurs de référence pour l’eau (2010)',

  'faq.q9': 'Faut-il une Apple Watch ?',
  'faq.a9':
    'Non. Tout fonctionne avec l’iPhone seul : rappels, verrou, suivi et widgets. L’Apple Watch est un plus pour voir ton eau du jour d’un coup d’œil et, avec Pro, verser un verre depuis ton poignet.',

  'faq.q10': 'Sur quels appareils fonctionne Hydravia ?',
  'faq.a10':
    'Sur iPhone avec iOS 26 ou plus récent, et en option sur Apple Watch avec watchOS 26. Le verrou passe par Temps d’écran, le système d’Apple, sur l’iPhone.',

  'faq.q11': 'Quelle différence avec un simple rappel ?',
  'faq.a11':
    'Un rappel classique se balaie d’un geste. Avec Hydravia, les apps que tu as choisies se verrouillent à l’heure du rappel et ne se rouvrent qu’après le rituel, le temps de boire ton verre. Le rappel ne peut plus passer inaperçu.',

  // ── Pricing comparison ────────────────────────────────────────────────────
  'price.cmp.summary': 'Comparer les formules en détail',
  'price.cmp.feature': 'Fonction',
  'price.cmp.r1': 'Suivi de l’eau et historique',
  'price.cmp.r2': 'Rappels pendant tes heures actives',
  'price.cmp.r3': 'Apps et sites verrouillés',
  'price.cmp.one': '1 app',
  'price.cmp.all': 'Sans limite',
  'price.cmp.r4': 'Widget de progression, Apple Watch et complications',
  'price.cmp.r5': 'Widgets d’ajout rapide et d’écran verrouillé',
  'price.cmp.r6': 'Dose ajustée à la météo du jour',
  'price.cmp.r7': 'Verser un verre depuis l’Apple Watch',
  'price.cmp.r8': 'Prix',
  'price.cmp.proPrice': '2,99 € par mois, 19,99 € par an ou 39,99 € à vie',
  'price.cmp.yes': 'Inclus',
  'price.cmp.no': 'Non inclus',

  // ── About ─────────────────────────────────────────────────────────────────
  'about.eyebrow': 'QUI EST DERRIÈRE',
  'about.title': 'Conçu et développé en Suisse',
  'about.body':
    'Hydravia est conçu et développé à Cugy, dans le canton de Fribourg, par Nicolas Meuwly, à titre indépendant. L’idée est partie d’un constat simple : un rappel se balaie, un verrou non.',
  'about.contact': 'Une question, une idée, un bug ? Écris à',
  'about.contactEnd': ': c’est la personne qui fait l’app qui te répond.',

  'og.alt': 'Hydravia, l’app iPhone et Apple Watch qui verrouille tes apps jusqu’à ce que tu boives.',

  // ── Final CTA ─────────────────────────────────────────────────────────────
  'final.title': 'Commence ce soir.',
  'final.body':
    'Gratuit pour commencer. Pro s’essaie sept jours, et s’annule en deux taps si ça ne te va pas.',

  // ── Footer ────────────────────────────────────────────────────────────────
  'footer.tagline': 'Le rituel d’hydratation qui tient.',
  'footer.legal': 'Légal',
  'footer.privacy': 'Confidentialité',
  'footer.terms': 'Conditions d’utilisation',
  'footer.support': 'Support',
  'footer.contact': 'Nous contacter',
  'footer.press': 'Presse',
  'footer.rights': 'Tous droits réservés.',

  'common.backHome': 'Retour à l’accueil',
  'common.updated': 'Dernière mise à jour',

  // ── Press kit ─────────────────────────────────────────────────────────────
  // Read by journalists, so neither "tu" nor "vous": neutral wording that can
  // be pasted into an article.
  'press.title': 'Kit presse',
  'press.lead':
    'De quoi parler d’Hydravia sans attendre de réponse : des textes à reprendre, les faits, des captures, l’icône et un film.',
  'press.zip': 'Télécharger les images',
  'press.appStore': 'Voir sur l’App Store',
  'press.use': 'Textes, images et film sont libres d’utilisation pour parler d’Hydravia.',

  'press.texts.title': 'À reprendre tel quel',
  'press.short.title': 'En une phrase',
  'press.short.body':
    'Hydravia est une app iPhone et Apple Watch qui verrouille les apps que l’on a choisies à l’heure du rappel, jusqu’à ce que l’on boive.',
  'press.long.title': 'En un paragraphe',
  'press.long.body':
    'À l’heure du rappel, les apps que l’on a choisies se verrouillent. Hydravia pose une question sur la soif, propose une quantité d’eau, et tout se débloque une fois le verre confirmé. Pas de photo à prendre, pas de compte à créer. Le verrou s’appuie sur Temps d’écran, le système d’Apple, et ne tombe jamais en dehors des heures actives. Hydravia est conçu et développé à Cugy, dans le canton de Fribourg, par Nicolas Meuwly, à titre indépendant.',
  'press.points.title': 'À retenir',
  'press.point1': 'Un rappel se balaie, un verrou non : c’est l’idée de départ.',
  'press.point2': 'Ni caméra, ni selfie, ni photo du verre. L’app ne vérifie pas que l’on boit : elle fait confiance.',
  'press.point3':
    'La quantité tient compte du poids, de ce qui a déjà été bu, de la soif et, avec Pro, de la météo.',
  'press.point4': 'Hydravia n’est pas un dispositif médical et ne remplace pas l’avis d’un professionnel de santé.',

  'press.facts.title': 'Les faits',
  'press.fact.category': 'Catégorie',
  'press.fact.categoryValue': 'Forme et santé',
  'press.fact.release': 'Sortie',
  'press.fact.devices': 'Appareils',
  'press.fact.devicesValue': 'iPhone avec iOS 26, Apple Watch en option avec watchOS 26',
  'press.fact.languages': 'Langues',
  'press.fact.languagesValue': 'Français, anglais, allemand, espagnol',
  'press.fact.price': 'Prix',
  'press.fact.priceFree': 'Gratuit pour commencer, avec le verrou sur une app.',
  'press.fact.pricePro': 'Hydravia Pro',
  'press.fact.data': 'Données',
  'press.fact.dataValue':
    'Ni compte ni traqueur publicitaire. L’historique reste sur l’iPhone et la montre.',
  'press.fact.publisher': 'Éditeur',
  'press.fact.publisherPlace': 'Cugy (Fribourg), Suisse',

  'press.shots.title': 'Captures et icône',
  'press.shots.body':
    'Chaque image se télécharge seule, sans le cadre de l’appareil. Le dossier complet contient aussi les versions avec cadre, sur fond transparent.',
  'press.shot.home': 'L’eau du jour',
  'press.shot.thirst': 'La question sur la soif',
  'press.shot.dose': 'La quantité proposée',
  'press.shot.history': 'La régularité',
  'press.shot.widgets': 'Le widget',
  'press.shot.watchToday': 'Apple Watch : l’eau du jour',
  'press.shot.watchPour': 'Apple Watch : verser un verre (Pro)',
  'press.shot.watchWeek': 'Apple Watch : la semaine',
  'press.shot.icon': 'L’icône',
  'press.download': 'Télécharger',

  'press.film.title': 'Le film',
  'press.film.body':
    '« Une gorgée d’abord », 29 secondes, vertical (1080 × 1920), avec musique. C’est un film d’animation : les écrans de l’app y sont redessinés.',
  'press.film.cta': 'Télécharger le film',

  'press.contact.title': 'Contact',
  'press.contact.body': 'Pour une question, une interview ou une autre image, écrire à',
  'press.contact.end': '. C’est la personne qui fait l’app qui répond.',
} as const;

export type CopyKey = keyof typeof fr;
export type Catalogue = Record<CopyKey, string>;

export const en: Catalogue = {
  'a11y.skip': 'Skip to content',
  'a11y.langSwitch': 'Change language',

  'nav.how': 'The ritual',
  'nav.features': 'Features',
  'nav.pricing': 'Pricing',
  'nav.faq': 'FAQ',
  'nav.cta': 'Download',

  'hero.badge': 'iPhone and Apple Watch',
  'hero.slogan': 'Drink.\nUnlock.\nCarry on.',
  'hero.title': 'The app that locks your apps until you drink water',
  'hero.body':
    'Hydravia is the iPhone and Apple Watch app that actually gets you drinking: when the reminder lands, the apps you chose lock. Drink your dose and everything opens back up. No camera, no account.',
  'hero.cta': 'Download on the App Store',
  'hero.soon': 'Coming soon',
  'hero.ctaNote': 'Free · Pro with a 7-day trial',
  'hero.chip': 'apps unlocked',
  'hero.shotAlt':
    'Hydravia home screen showing 1,650 ml of a 2,300 ml goal, with the water level rising.',

  'problem.title': 'You already know you should drink.\nThat was never the problem.',
  'problem.body':
    'Hydration apps send one more notification, you swipe it away, and nothing changes. Passive reminders ask for willpower at the worst possible moment: when you are already deep in something else.',
  'problem.kicker':
    'Hydravia does not remind you to drink. It makes the moment impossible to ignore.',

  'how.eyebrow': 'THE RITUAL',
  'how.title': 'Three beats, a few seconds',
  'how.step1.title': 'The lock lands',
  'how.step1.body':
    'At the interval you chose, the apps you picked refuse to open. Only during your active hours, never at night.',
  'how.step2.title': 'You say how you feel',
  'how.step2.body':
    'One question. Your answer and what you have already drunk (plus today’s weather with Pro) add up to a precise dose, not a generic glass.',
  'how.step3.title': 'You drink, you get your phone back',
  'how.step3.body':
    'Confirm, and the lock lifts until the next reminder. The water level rises behind the screen. Goal reached? The lock rests until tomorrow.',
  'how.shotAlt':
    'Hydravia asking “How are you feeling right now?” with a thirst gauge to slide.',
  'how.doseAlt':
    'Hydravia showing a recommended dose of 530 ml, minus and plus buttons to adjust it, and a “Done, I drank it” button.',

  'feat.eyebrow': 'WHAT CHANGES',
  'feat.title': 'Built to last past week one',

  'feat.dose.title': 'A calculated dose, not a random glass',
  'feat.dose.body':
    'Your weight sets the daily goal. What you have already drunk, the time left before bed, how thirsty you are and, with Pro, the outside temperature adjust every dose.',

  'feat.lock.title': 'A real lock, not a notification',
  'feat.lock.body':
    'Hydravia uses Apple’s Screen Time to block the apps you choose. You decide which ones: Instagram and TikTok, or none at all.',

  'feat.streak.title': 'Your consistency, without the guilt',
  'feat.streak.body':
    'A week at a glance, your current streak, your record. Enough to keep you going, without ever lecturing you.',

  'feat.pause.title': 'Goal reached, you get some peace',
  'feat.pause.body':
    'As soon as today’s goal is reached, the reminders stop and the lock rests until tomorrow. Not one reminder too many.',

  'feat.streakAlt':
    'Hydravia consistency screen: a current streak of 12 days, 21 goals reached and last week’s chart.',

  'every.eyebrow': 'WHEREVER YOU LOOK',
  'every.title': 'Your water, at a glance',
  'every.widgets.title': 'Widgets that actually help',
  'every.widgets.body':
    'Your progress on the Home Screen, for free. With Pro, add a glass from the widget without opening the app, and follow your day on the Lock Screen.',
  'every.watch.title': 'And on your Apple Watch',
  'every.watch.body':
    'Today’s water rising up the screen, the time of the next reminder, your last seven days and complications for your watch face. With Pro, set the amount with the crown and pour your glass right from your wrist.',
  'every.widgetAlt': 'iPhone Home Screen with the Hydravia widget: today’s progress (1,650 ml of 2,300 ml, 72%) and the time of the next reminder.',
  'every.watchAlt': 'Hydravia on Apple Watch: today’s water, adding a glass and the last seven days.',

  'price.eyebrow': 'PRICING',
  'price.title': 'Free to start',
  'price.free.name': 'Free',
  'price.free.price': '€0',
  'price.free.per': 'forever',
  'price.free.f1': 'Water tracking and full history',
  'price.free.f2': 'Reminders during your active hours',
  'price.free.f3': 'The ritual on one app',
  'price.free.f4': 'Progress widget, Apple Watch and complications',
  'price.pro.name': 'Hydravia Pro',
  'price.pro.price': '€2.99',
  'price.pro.per': 'per month',
  'price.pro.alt': 'or €19.99 a year, or €39.99 once and for all',
  'price.pro.lead': 'Everything in Free, plus:',
  'price.pro.f1': 'As many apps and sites locked as you like',
  'price.pro.f2': 'A dose tuned to today’s weather',
  'price.pro.f3': 'Quick-add and Lock Screen widgets',
  'price.pro.f4': 'Pour a glass from your Apple Watch',
  'price.pro.trial': '7-day trial on subscriptions',
  'price.note': 'Prices in euros. The App Store shows the price in your currency.',

  'privacy.title': 'Local first. Actually.',
  'privacy.p1': 'No account to create',
  'privacy.p2': 'Your history stays on your iPhone and your watch',
  'privacy.p3': 'No advertising trackers',
  'privacy.p4': 'Hydravia cannot read any of your Screen Time data',
  'privacy.link': 'Read the privacy policy',

  'faq.eyebrow': 'QUESTIONS',
  'faq.title': 'What people ask',

  'faq.q1': 'Does it really lock my phone?',
  'faq.a1':
    'It locks the apps you picked, not the whole phone. Calls, messages and anything you did not select stay available. And only during your active hours.',

  'faq.q12': 'Do I have to take a photo to prove I drank?',
  'faq.a12':
    'No. Hydravia uses neither the camera nor your photos: no selfie, no glass to snap. You confirm that you drank and the lock lifts until the next reminder. No account to create either.',

  'faq.q2': 'What if I genuinely need that app right now?',
  'faq.a2':
    'The ritual takes seconds: answer one question and confirm. Nothing forces you to actually drink, Hydravia takes your word for it. The point is a pause, not a prison.',

  'faq.q3': 'Why does it need Screen Time access?',
  'faq.a3':
    'On iOS it is the only way to block other apps. Apple keeps that access very tightly controlled: Hydravia can put a lock in place, but cannot read any of your usage statistics. You can revoke the permission at any time in Settings.',

  'faq.q4': 'How is the dose calculated?',
  'faq.a4':
    'The daily goal is worked out from your weight: roughly 33 ml per kilo, always between 1.5 and 4 litres. Each dose then spreads whatever you have left to drink across the reminders before bedtime, and adjusts for your thirst and, with Pro, the outside temperature.',

  'faq.q5': 'What does it cost?',
  'faq.a5':
    'Tracking, reminders, the progress widget, the Apple Watch app and the ritual on one app are free. Hydravia Pro unlocks the rest: a monthly or yearly subscription with a seven-day free trial, cancellable at any time from your phone’s settings (we let you know before the trial ends), or a one-time lifetime purchase.',

  'faq.q6': 'Does it work with Apple Watch?',
  'faq.a6':
    'Yes. The Apple Watch app shows today’s water and the next reminder, with complications for your watch face, for free. With Pro, you add a glass from your watch. Your iPhone keeps the history: the two talk directly, without going through a server.',

  'faq.q7': 'What happens when I reach my goal?',
  'faq.a7':
    'Today’s reminders stop and the lock rests until tomorrow. If you raise your goal or delete a glass, they come back.',

  'faq.q8': 'How much water should I drink a day?',
  'faq.a8':
    'The European Food Safety Authority (EFSA) recommends about 2 litres of water a day for adult women and 2.5 litres for men, food included: it provides roughly 20% of it. Hydravia works out your own goal from your weight, about 33 ml per kilo.',
  'faq.src8': 'Source: EFSA, dietary reference values for water (2010)',

  'faq.q9': 'Do I need an Apple Watch?',
  'faq.a9':
    'No. Everything works with the iPhone alone: reminders, the lock, tracking and widgets. The Apple Watch is a bonus to see today’s water at a glance and, with Pro, pour a glass from your wrist.',

  'faq.q10': 'Which devices does Hydravia run on?',
  'faq.a10':
    'iPhone with iOS 26 or later, and optionally Apple Watch with watchOS 26. The lock uses Screen Time, Apple’s own system, on the iPhone.',

  'faq.q11': 'How is it different from a plain reminder?',
  'faq.a11':
    'A plain reminder is gone with one swipe. With Hydravia, the apps you picked lock when the reminder lands and only open again after the ritual, the time it takes to drink your glass. The reminder can no longer slip by.',

  'price.cmp.summary': 'Compare the plans in detail',
  'price.cmp.feature': 'Feature',
  'price.cmp.r1': 'Water tracking and history',
  'price.cmp.r2': 'Reminders during your active hours',
  'price.cmp.r3': 'Apps and sites locked',
  'price.cmp.one': '1 app',
  'price.cmp.all': 'No limit',
  'price.cmp.r4': 'Progress widget, Apple Watch and complications',
  'price.cmp.r5': 'Quick-add and Lock Screen widgets',
  'price.cmp.r6': 'Dose tuned to today’s weather',
  'price.cmp.r7': 'Pour a glass from your Apple Watch',
  'price.cmp.r8': 'Price',
  'price.cmp.proPrice': '€2.99 a month, €19.99 a year or €39.99 for life',
  'price.cmp.yes': 'Included',
  'price.cmp.no': 'Not included',

  'about.eyebrow': 'WHO MAKES IT',
  'about.title': 'Designed and built in Switzerland',
  'about.body':
    'Hydravia is designed and built in Cugy, in the canton of Fribourg, by Nicolas Meuwly, independently. It started from a simple observation: you can swipe a reminder away, not a lock.',
  'about.contact': 'A question, an idea, a bug? Write to',
  'about.contactEnd': ': the person who makes the app answers.',

  'og.alt': 'Hydravia, the iPhone and Apple Watch app that locks your apps until you drink.',

  'final.title': 'Start tonight.',
  'final.body':
    'Free to start. Pro has a seven-day trial, and cancels in two taps if it is not for you.',

  'footer.tagline': 'The hydration ritual that sticks.',
  'footer.legal': 'Legal',
  'footer.privacy': 'Privacy',
  'footer.terms': 'Terms of Use',
  'footer.support': 'Support',
  'footer.contact': 'Contact us',
  'footer.press': 'Press',
  'footer.rights': 'All rights reserved.',

  'common.backHome': 'Back to home',
  'common.updated': 'Last updated',

  'press.title': 'Press kit',
  'press.lead':
    'Everything needed to write about Hydravia without waiting for a reply: ready-made texts, the facts, screenshots, the icon and a film.',
  'press.zip': 'Download the images',
  'press.appStore': 'See it on the App Store',
  'press.use': 'Texts, images and film are free to use when writing about Hydravia.',

  'press.texts.title': 'Ready to use',
  'press.short.title': 'In one sentence',
  'press.short.body':
    'Hydravia is an iPhone and Apple Watch app that locks the apps of your choice when a reminder lands, until you drink water.',
  'press.long.title': 'In one paragraph',
  'press.long.body':
    'When a reminder lands, the apps people have picked lock. Hydravia asks one question about thirst, suggests an amount of water, and everything opens again once the glass is confirmed. No photo to take, no account to create. The lock relies on Screen Time, Apple’s own system, and never lands outside active hours. Hydravia is designed and built in Cugy, in the canton of Fribourg, Switzerland, by Nicolas Meuwly, independently.',
  'press.points.title': 'Worth knowing',
  'press.point1': 'You can swipe a reminder away, not a lock: that is where the idea came from.',
  'press.point2': 'No camera, no selfie, no photo of the glass. The app does not check that people drink: it takes their word for it.',
  'press.point3':
    'The amount depends on body weight, what has already been drunk, thirst and, with Pro, the weather.',
  'press.point4': 'Hydravia is not a medical device and does not replace advice from a health professional.',

  'press.facts.title': 'The facts',
  'press.fact.category': 'Category',
  'press.fact.categoryValue': 'Health & Fitness',
  'press.fact.release': 'Released',
  'press.fact.devices': 'Devices',
  'press.fact.devicesValue': 'iPhone with iOS 26, optionally Apple Watch with watchOS 26',
  'press.fact.languages': 'Languages',
  'press.fact.languagesValue': 'English, French, German, Spanish',
  'press.fact.price': 'Price',
  'press.fact.priceFree': 'Free to start, with the lock on one app.',
  'press.fact.pricePro': 'Hydravia Pro',
  'press.fact.data': 'Data',
  'press.fact.dataValue':
    'No account, no advertising tracker. The history stays on the iPhone and the watch.',
  'press.fact.publisher': 'Publisher',
  'press.fact.publisherPlace': 'Cugy (Fribourg), Switzerland',

  'press.shots.title': 'Screenshots and icon',
  'press.shots.body':
    'Each image downloads on its own, without the device frame. The full folder also has the framed versions, on a transparent background.',
  'press.shot.home': 'Today’s water',
  'press.shot.thirst': 'The thirst question',
  'press.shot.dose': 'The suggested amount',
  'press.shot.history': 'Consistency',
  'press.shot.widgets': 'The widget',
  'press.shot.watchToday': 'Apple Watch: today’s water',
  'press.shot.watchPour': 'Apple Watch: pouring a glass (Pro)',
  'press.shot.watchWeek': 'Apple Watch: the week',
  'press.shot.icon': 'The icon',
  'press.download': 'Download',

  'press.film.title': 'The film',
  'press.film.body':
    '“A sip first”, 29 seconds, vertical (1080 × 1920), with music. It is an animated film: the app’s screens are redrawn in it.',
  'press.film.cta': 'Download the film',

  'press.contact.title': 'Contact',
  'press.contact.body': 'For a question, an interview or another image, write to',
  'press.contact.end': '. The person who makes the app answers.',
};

const CATALOGUES: Record<Lang, Catalogue> = { fr, en };

export function t(lang: Lang, key: CopyKey): string {
  return CATALOGUES[lang][key];
}

/** Prefix a path for the given language. French is at the root. */
export function localePath(lang: Lang, path = ''): string {
  const clean = path === '/' ? '' : path;
  return lang === 'fr' ? clean || '/' : `/en${clean}`;
}
