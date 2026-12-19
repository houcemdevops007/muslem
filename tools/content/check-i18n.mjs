#!/usr/bin/env node
/**
 * Contrôle de l'internationalisation FR/AR (cahier des charges v2, sections 4.1 et 4.5).
 *
 *   node check-i18n.mjs <dossier ARB> <dossier lib Dart>
 *
 * Échoue si :
 *  - une clé existe dans un fichier ARB et pas dans l'autre ;
 *  - une traduction est vide ;
 *  - les placeholders ({name}) diffèrent entre français et arabe ;
 *  - un widget Dart contient un texte d'interface écrit en dur.
 */
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';

const [arbDir = '../../apps/mobile/lib/l10n', libDir = '../../apps/mobile/lib'] = process.argv.slice(2);
const LOCALES = ['fr', 'ar'];
const errors = [];

const load = (l) => JSON.parse(readFileSync(join(arbDir, `app_${l}.arb`), 'utf8'));
const arbs = Object.fromEntries(LOCALES.map((l) => [l, load(l)]));
const messageKeys = (arb) => Object.keys(arb).filter((k) => !k.startsWith('@'));

// Les placeholders ICU de premier niveau : {name} ou {count, plural, …}.
function placeholders(msg) {
  const out = new Set();
  let depth = 0, start = -1;
  for (let i = 0; i < msg.length; i++) {
    if (msg[i] === '{') { if (depth === 0) start = i + 1; depth++; }
    else if (msg[i] === '}') { depth--; if (depth === 0) out.add(msg.slice(start, i).split(',')[0].trim()); }
  }
  return [...out].sort().join(',');
}

const [ref, ...others] = LOCALES;
const refKeys = new Set(messageKeys(arbs[ref]));
for (const l of others) {
  const keys = new Set(messageKeys(arbs[l]));
  for (const k of refKeys) if (!keys.has(k)) errors.push(`clé « ${k} » absente de app_${l}.arb`);
  for (const k of keys) if (!refKeys.has(k)) errors.push(`clé « ${k} » absente de app_${ref}.arb`);
}
for (const l of LOCALES) {
  for (const k of messageKeys(arbs[l])) {
    const v = arbs[l][k];
    if (typeof v !== 'string' || v.trim() === '') errors.push(`app_${l}.arb : « ${k} » est vide`);
  }
}
for (const k of refKeys) {
  const p = LOCALES.map((l) => placeholders(arbs[l][k] ?? ''));
  if (new Set(p).size > 1) errors.push(`placeholders différents pour « ${k} » : ${p.join(' / ')}`);
}

// Textes en dur : Text('…'), label: '…', tooltip: '…', hintText: '…', title: '…'
// contenant au moins une lettre une fois les interpolations (${…}, $nom) retirées.
const LITERAL = /\b(?:Text|label|tooltip|hintText|labelText|title|semanticLabel)\s*[:(]\s*(['"])((?:\\.|(?!\1).)*)\1/gu;
const hasFixedText = (lit) => /\p{L}/u.test(lit.replace(/\$\{[^}]*\}/g, '').replace(/\$[A-Za-z_]\w*/g, '').replace(/\\[nt]/g, ''));
function* dartFiles(dir) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) {
      if (name === 'l10n' || name === 'generated') continue;
      yield* dartFiles(p);
    } else if (name.endsWith('.dart') && !name.endsWith('.g.dart')) yield p;
  }
}
for (const file of dartFiles(libDir)) {
  const lines = readFileSync(file, 'utf8').split('\n');
  lines.forEach((line, i) => {
    if (line.includes('i18n-ignore')) return;
    for (const m of line.matchAll(LITERAL)) {
      if (!hasFixedText(m[2])) continue;
      errors.push(`${relative(process.cwd(), file)}:${i + 1} texte en dur : ${m[0].trim()}`);
    }
  });
}

if (errors.length) {
  for (const e of errors) console.error(`✗ ${e}`);
  console.error(`\n${errors.length} problème(s) d'internationalisation`);
  process.exit(1);
}
console.log(`✓ i18n conforme : ${refKeys.size} clés en ${LOCALES.join(' et ')}, aucun texte en dur`);
