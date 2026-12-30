// Prepares the downloads of the press page (/press) in public/press/, from the
// captures of fr/ and en/ and the app icon: one JPEG per screenshot, and one
// zip per language with the PNGs (bare and framed), the icon and a contact note.
// Run it after build-mockups.sh.   usage: node captures/build-press.mjs
//
// It also gives the page its file sizes (src/press-files.json). The film is
// put in public/press/ beforehand, by encode-film.swift.
import { execFileSync } from 'node:child_process';
import { copyFileSync, mkdirSync, mkdtempSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import sharp from 'sharp';

const here = import.meta.dirname;
const out = join(here, '../public/press');
const icon = join(here, '../../ios-app/Hydravia/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon.png');
const SHOTS = [
  'iphone-1-home', 'iphone-2-thirst', 'iphone-3-dose', 'iphone-4-history', 'iphone-5-widgets',
  'watch-1-today', 'watch-2-pour', 'watch-3-week',
];
const KITS = {
  fr: {
    zip: 'hydravia-kit-presse.zip', bare: 'captures', framed: 'captures-avec-cadre', note: 'lisez-moi.txt',
    text: 'Kit presse Hydravia\n\nTextes, chiffres et film : https://www.hydravia.app/press\nContact : contact@hydravia.app\n\nCes images peuvent être utilisées librement pour parler d’Hydravia.\n',
  },
  en: {
    zip: 'hydravia-press-kit.zip', bare: 'screenshots', framed: 'screenshots-framed', note: 'read-me.txt',
    text: 'Hydravia press kit\n\nTexts, facts and film: https://www.hydravia.app/en/press\nContact: contact@hydravia.app\n\nThese images are free to use when writing about Hydravia.\n',
  },
};

mkdirSync(out, { recursive: true });
copyFileSync(icon, join(out, 'hydravia-icon.png'));

for (const [lang, kit] of Object.entries(KITS)) {
  const tmp = mkdtempSync(join(tmpdir(), 'hydravia-press-'));
  for (const dir of [kit.bare, kit.framed]) mkdirSync(join(tmp, dir));
  await Promise.all(
    SHOTS.map((shot) => {
      const bare = join(here, lang, `${shot}.png`);
      const name = `hydravia-${shot}-${lang}`;
      copyFileSync(bare, join(tmp, kit.bare, `${name}.png`));
      copyFileSync(join(here, lang, `mockup-${shot}.png`), join(tmp, kit.framed, `${name}.png`));
      return sharp(bare).jpeg({ quality: 90, chromaSubsampling: '4:4:4' }).toFile(join(out, `${name}.jpg`));
    }),
  );
  copyFileSync(icon, join(tmp, 'hydravia-icon.png'));
  writeFileSync(join(tmp, kit.note), kit.text);
  rmSync(join(out, kit.zip), { force: true });
  execFileSync('zip', ['-qrX', join(out, kit.zip), '.'], { cwd: tmp });
  rmSync(tmp, { recursive: true });
}

const files = [KITS.fr.zip, KITS.en.zip, 'hydravia-film-fr.mp4', 'hydravia-film-en.mp4'];
const sizes = Object.fromEntries(files.map((f) => [f, statSync(join(out, f)).size]));
writeFileSync(join(here, '../src/press-files.json'), `${JSON.stringify(sizes, null, 2)}\n`);
console.log(sizes);
