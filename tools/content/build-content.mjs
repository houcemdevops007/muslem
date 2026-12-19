#!/usr/bin/env node
/**
 * Génère les contenus religieux de MUSLEM (arabe uniquement) et les contrôle.
 *
 *   node build-content.mjs            → génère content/dist/* et les copie dans l'app mobile
 *   node build-content.mjs --verify   → régénère en mémoire et échoue si les fichiers diffèrent
 *   node build-content.mjs --update-pin → accepte une nouvelle empreinte du texte coranique
 *
 * Règles (cahier des charges v2, sections 4.2 et 10) :
 *  - aucun texte traduit ou translittéré n'est exporté ;
 *  - le texte coranique n'est jamais modifié ; son empreinte SHA-256 est figée dans content/quran.sha256 ;
 *  - 114 sourates, 6 236 versets, nombre de versets par sourate contrôlé contre la liste canonique ;
 *  - chaque fichier porte sa source, sa licence et un statut de validation humaine.
 */
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync, existsSync, mkdirSync, copyFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = resolve(here, '../..');

const DIST = join(root, 'content/dist');
const MOBILE_DATA = join(root, 'apps/mobile/assets/data');
const PIN_FILE = join(root, 'content/quran.sha256');

const args = new Set(process.argv.slice(2));
const VERIFY = args.has('--verify');
const UPDATE_PIN = args.has('--update-pin');

// Nombre de versets par sourate (numérotation de Koufa, 6 236 versets).
export const CANONICAL_VERSE_COUNTS = [
  7, 286, 200, 176, 120, 165, 206, 75, 129, 109, 123, 111, 43, 52, 99, 128, 111, 110, 98, 135,
  112, 78, 118, 64, 77, 227, 93, 88, 69, 60, 34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
  54, 53, 89, 59, 37, 35, 38, 29, 18, 45, 60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
  14, 11, 11, 18, 12, 12, 30, 52, 52, 44, 28, 28, 20, 56, 40, 31, 50, 40, 46, 42,
  29, 19, 36, 25, 22, 17, 19, 26, 30, 20, 15, 21, 11, 8, 8, 19, 5, 8, 8, 11,
  11, 8, 3, 9, 5, 4, 7, 3, 6, 3, 5, 4, 5, 6,
];

// Sections de Hisn al-Muslim rangées dans le module Adhkar ; les autres vont dans Douaa.
const ADHKAR_SECTIONS = new Map([
  ['أذكار الصباح والمساء', 'morning-evening'],
  ['الأذكار بعد السلام من الصلاة', 'after-prayer'],
  ['أذكار النوم', 'sleep'],
  ['أذكار الاستيقاظ من النوم', 'waking'],
  ['أذكار الأذان', 'adhan'],
]);
// Sections qui ne sont pas des invocations à réciter (introduction, mérites).
const EXCLUDED_SECTION = (s) => s === 'المقدمة' || s.startsWith('فضل ');

const sha256 = (s) => createHash('sha256').update(s, 'utf8').digest('hex');

function fail(msg) {
  console.error(`✗ ${msg}`);
  process.exitCode = 1;
  throw new Error(msg);
}

const pkgFile = (name, file) => join(here, 'node_modules', name, file);
function packageVersion(name) {
  return JSON.parse(readFileSync(pkgFile(name, 'package.json'), 'utf8')).version;
}

export function buildQuran(raw) {
  if (!Array.isArray(raw) || raw.length !== 114) fail(`114 sourates attendues, ${raw?.length} trouvées`);
  const total = CANONICAL_VERSE_COUNTS.reduce((a, b) => a + b, 0);
  if (total !== 6236) fail(`liste canonique incohérente : ${total} versets`);

  const surahs = raw.map((s, i) => {
    const n = i + 1;
    if (s.id !== n) fail(`sourate ${n} : identifiant ${s.id}`);
    const verses = s.verses.map((v, j) => {
      if (v.id !== j + 1) fail(`sourate ${n} : verset ${j + 1} mal numéroté`);
      if (typeof v.text !== 'string' || v.text.trim() === '') fail(`sourate ${n}:${j + 1} vide`);
      return v.text; // texte repris tel quel, sans normalisation
    });
    if (verses.length !== CANONICAL_VERSE_COUNTS[i]) {
      fail(`sourate ${n} : ${verses.length} versets au lieu de ${CANONICAL_VERSE_COUNTS[i]}`);
    }
    if (!['meccan', 'medinan'].includes(s.type)) fail(`sourate ${n} : type ${s.type}`);
    return { n, name: s.name, type: s.type, verses };
  });

  const verseCount = surahs.reduce((a, s) => a + s.verses.length, 0);
  if (verseCount !== 6236) fail(`${verseCount} versets au lieu de 6236`);
  const textHash = sha256(surahs.map((s) => s.verses.join('\n')).join('\n\n'));
  return { surahs, verseCount, textHash };
}

export function buildAdhkar(raw) {
  const items = raw?.data;
  if (!Array.isArray(items) || items.length === 0) fail('données Hisn al-Muslim vides');
  const categories = [];
  const bySection = new Map();
  let douaaCount = 0;
  for (const it of items) {
    const section = (it.section || '').trim();
    if (!section || EXCLUDED_SECTION(section)) continue;
    const text = (it.arabic || '').trim();
    if (!text) continue;
    if (!bySection.has(section)) {
      const cat = {
        id: ADHKAR_SECTIONS.get(section) ?? `douaa-${++douaaCount}`,
        kind: ADHKAR_SECTIONS.has(section) ? 'adhkar' : 'douaa',
        title: section,
        items: [],
      };
      bySection.set(section, cat);
      categories.push(cat);
    }
    bySection.get(section).items.push({ id: it.id, text });
  }
  for (const s of ADHKAR_SECTIONS.keys()) {
    if (!bySection.has(s)) fail(`section Adhkar manquante : ${s}`);
  }
  // Les Adhkar d'abord, dans l'ordre de ADHKAR_SECTIONS, puis les Douaa dans l'ordre du livre.
  const order = [...ADHKAR_SECTIONS.values()];
  categories.sort((a, b) => {
    const ia = order.indexOf(a.id), ib = order.indexOf(b.id);
    if (ia !== -1 || ib !== -1) return (ia === -1 ? 99 : ia) - (ib === -1 ? 99 : ib);
    return 0;
  });
  return categories;
}

function stableJson(obj) {
  return JSON.stringify(obj) + '\n';
}

function main() {
  const quranVersion = packageVersion('quran-json');
  const hisnVersion = packageVersion('@kazishariar/hisnul-muslim-data');

  const quranRaw = JSON.parse(readFileSync(pkgFile('quran-json', 'dist/quran.json'), 'utf8'));
  const { surahs, verseCount, textHash } = buildQuran(quranRaw);

  const pinned = existsSync(PIN_FILE) ? readFileSync(PIN_FILE, 'utf8').trim() : null;
  if (pinned && pinned !== textHash && !UPDATE_PIN) {
    fail(`le texte coranique a changé (empreinte ${textHash} ≠ ${pinned}). Vérifier la source puis relancer avec --update-pin`);
  }

  const hisnRaw = JSON.parse(readFileSync(pkgFile('@kazishariar/hisnul-muslim-data', 'data.json'), 'utf8'));
  const categories = buildAdhkar(hisnRaw);

  const files = {
    'quran.json': stableJson({
      schema: 1,
      source: {
        name: 'Texte uthmani — The Noble Qur\'an Encyclopedia (quranenc.com), via quran-json',
        package: `quran-json@${quranVersion}`,
        license: 'CC-BY-SA-4.0',
      },
      sha256: textHash,
      surahs,
    }),
    'adhkar.json': stableJson({
      schema: 1,
      source: {
        name: 'حصن المسلم — Hisn al-Muslim (Sa\'id ibn Wahf al-Qahtani)',
        package: `@kazishariar/hisnul-muslim-data@${hisnVersion}`,
        license: 'CC-BY-4.0',
      },
      // Aucun contenu n'est publié en production tant que le comité ne l'a pas validé.
      review: { status: 'pending', note: 'Textes, nombres de répétitions et références à valider par le comité scientifique' },
      categories,
    }),
  };
  files['manifest.json'] = stableJson({
    schema: 1,
    files: Object.fromEntries(
      Object.entries(files).map(([name, body]) => [name, { sha256: sha256(body), bytes: Buffer.byteLength(body) }]),
    ),
    quran: { surahs: surahs.length, verses: verseCount, textSha256: textHash },
    adhkar: {
      categories: categories.length,
      adhkar: categories.filter((c) => c.kind === 'adhkar').length,
      douaa: categories.filter((c) => c.kind === 'douaa').length,
      items: categories.reduce((a, c) => a + c.items.length, 0),
    },
  });

  if (VERIFY) {
    for (const [name, body] of Object.entries(files)) {
      for (const dir of [DIST, MOBILE_DATA]) {
        const p = join(dir, name);
        if (!existsSync(p)) fail(`${p} manquant — lancer npm run build`);
        if (readFileSync(p, 'utf8') !== body) fail(`${p} ne correspond pas aux sources — lancer npm run build`);
      }
    }
    if (!pinned) fail('content/quran.sha256 manquant');
    console.log(`✓ contenus conformes : ${surahs.length} sourates, ${verseCount} versets, ${categories.length} catégories d'invocations`);
    return;
  }

  mkdirSync(DIST, { recursive: true });
  mkdirSync(MOBILE_DATA, { recursive: true });
  for (const [name, body] of Object.entries(files)) {
    writeFileSync(join(DIST, name), body);
    copyFileSync(join(DIST, name), join(MOBILE_DATA, name));
  }
  if (!pinned || UPDATE_PIN) writeFileSync(PIN_FILE, textHash + '\n');
  console.log(`✓ ${surahs.length} sourates, ${verseCount} versets (sha256 ${textHash.slice(0, 12)}…)`);
  console.log(`✓ ${categories.length} catégories d'invocations écrites dans content/dist et apps/mobile/assets/data`);
}

if (import.meta.url === `file://${process.argv[1]}`) {
  try {
    main();
  } catch (e) {
    if (!process.exitCode) {
      console.error(e);
      process.exitCode = 1;
    }
  }
}
