import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { Injectable, Logger, NotFoundException, OnModuleInit } from '@nestjs/common';

export interface Source {
  name: string;
  package: string;
  license: string;
}

export interface Surah {
  n: number;
  name: string;
  type: 'meccan' | 'medinan';
  verses: string[];
}

export interface DhikrCategory {
  id: string;
  kind: 'adhkar' | 'douaa';
  title: string;
  items: { id: string; text: string }[];
}

interface QuranFile {
  schema: number;
  source: Source;
  sha256: string;
  surahs: Surah[];
}

interface AdhkarFile {
  schema: number;
  source: Source;
  review: { status: string; note?: string };
  categories: DhikrCategory[];
}

/** Dossier des contenus générés par tools/content (même source que l'app mobile). */
export const CONTENT_DIR = resolve(process.env.CONTENT_DIR ?? join(__dirname, '../../../../content/dist'));

/**
 * Contenus religieux en lecture seule, chargés une fois en mémoire.
 * L'empreinte du texte coranique est recalculée au démarrage : le service refuse de démarrer
 * si le texte ne correspond pas à l'empreinte déclarée.
 */
@Injectable()
export class ContentService implements OnModuleInit {
  private readonly logger = new Logger(ContentService.name);
  private quran!: QuranFile;
  private adhkar!: AdhkarFile;
  private manifestRaw!: string;
  /** ETag par ressource, pour que les clients ne retéléchargent que ce qui a changé. */
  readonly etags = new Map<string, string>();

  constructor(private readonly dir: string = CONTENT_DIR) {}

  onModuleInit(): void {
    this.load();
  }

  load(): void {
    const read = (f: string) => readFileSync(join(this.dir, f), 'utf8');
    const quranRaw = read('quran.json');
    const adhkarRaw = read('adhkar.json');
    this.manifestRaw = read('manifest.json');
    this.quran = JSON.parse(quranRaw) as QuranFile;
    this.adhkar = JSON.parse(adhkarRaw) as AdhkarFile;

    const text = this.quran.surahs.map((s) => s.verses.join('\n')).join('\n\n');
    const actual = createHash('sha256').update(text, 'utf8').digest('hex');
    if (actual !== this.quran.sha256) {
      throw new Error(`Empreinte du texte coranique invalide (${actual} ≠ ${this.quran.sha256})`);
    }
    const verses = this.quran.surahs.reduce((a, s) => a + s.verses.length, 0);
    if (this.quran.surahs.length !== 114 || verses !== 6236) {
      throw new Error(`Coran incomplet : ${this.quran.surahs.length} sourates, ${verses} versets`);
    }

    const tag = (s: string) => `"${createHash('sha256').update(s).digest('base64url').slice(0, 22)}"`;
    this.etags.set('quran', tag(quranRaw));
    this.etags.set('adhkar', tag(adhkarRaw));
    this.etags.set('manifest', tag(this.manifestRaw));
    this.logger.log(`Contenus chargés : ${verses} versets, ${this.adhkar.categories.length} catégories d'invocations`);
  }

  manifest(): unknown {
    return JSON.parse(this.manifestRaw);
  }

  quranSource(): Source {
    return this.quran.source;
  }

  surahs() {
    return this.quran.surahs.map(({ n, name, type, verses }) => ({ n, name, type, verseCount: verses.length }));
  }

  surah(n: number): Surah {
    const s = Number.isInteger(n) ? this.quran.surahs[n - 1] : undefined;
    if (!s) throw new NotFoundException(`Sourate ${n} inexistante (1 à 114)`);
    return s;
  }

  verse(n: number, v: number) {
    const s = this.surah(n);
    const text = Number.isInteger(v) ? s.verses[v - 1] : undefined;
    if (text === undefined) throw new NotFoundException(`Verset ${n}:${v} inexistant`);
    return { surah: n, verse: v, text };
  }

  adhkarSource() {
    return { ...this.adhkar.source, review: this.adhkar.review };
  }

  categories(kind?: 'adhkar' | 'douaa') {
    return this.adhkar.categories
      .filter((c) => !kind || c.kind === kind)
      .map(({ id, kind: k, title, items }) => ({ id, kind: k, title, count: items.length }));
  }

  category(id: string): DhikrCategory {
    const c = this.adhkar.categories.find((x) => x.id === id);
    if (!c) throw new NotFoundException(`Catégorie ${id} inexistante`);
    return c;
  }
}
