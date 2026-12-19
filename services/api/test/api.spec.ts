import 'reflect-metadata';
import { mkdtempSync, readFileSync, writeFileSync, copyFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { CONTENT_DIR, ContentService } from '../src/content/content.service';
import { configureApp } from '../src/setup';

describe('API MUSLEM', () => {
  let app: INestApplication;

  beforeAll(async () => {
    const mod = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = configureApp(mod.createNestApplication());
    await app.init();
  });

  afterAll(() => app.close());

  const http = () => request(app.getHttpServer());

  it('GET /health', async () => {
    await http().get('/health').expect(200, { status: 'ok' });
  });

  it('liste les 114 sourates avec leur nombre de versets', async () => {
    const res = await http().get('/api/v1/quran/surahs').expect(200);
    expect(res.body.surahs).toHaveLength(114);
    expect(res.body.surahs[0]).toEqual({ n: 1, name: 'الفاتحة', type: 'meccan', verseCount: 7 });
    expect(res.body.surahs.reduce((a: number, s: { verseCount: number }) => a + s.verseCount, 0)).toBe(6236);
    expect(res.body.source.license).toBe('CC-BY-SA-4.0');
  });

  it('sert une sourate en arabe uniquement, avec cache et ETag', async () => {
    const res = await http().get('/api/v1/quran/surahs/112').expect(200);
    expect(res.body.verses).toHaveLength(4);
    expect(res.body.verses.join(' ')).not.toMatch(/[A-Za-z]/);
    expect(res.headers['cache-control']).toContain('max-age=86400');
    const etag = res.headers['etag'];
    expect(etag).toBeDefined();
    await http().get('/api/v1/quran/surahs/112').set('If-None-Match', etag).expect(304);
  });

  it('refuse une sourate inexistante', async () => {
    await http().get('/api/v1/quran/surahs/115').expect(404);
    await http().get('/api/v1/quran/surahs/0').expect(404);
    await http().get('/api/v1/quran/surahs/abc').expect(400);
  });

  it('sert un verset précis', async () => {
    const res = await http().get('/api/v1/quran/surahs/2/verses/255').expect(200);
    expect(res.body).toMatchObject({ surah: 2, verse: 255 });
    await http().get('/api/v1/quran/surahs/1/verses/8').expect(404);
  });

  it('filtre les catégories Adhkar / Douaa et signale la validation en attente', async () => {
    const adhkar = await http().get('/api/v1/adhkar/categories?kind=adhkar').expect(200);
    expect(adhkar.body.categories.map((c: { id: string }) => c.id)).toEqual([
      'morning-evening',
      'after-prayer',
      'sleep',
      'waking',
      'adhan',
    ]);
    expect(adhkar.body.source.review.status).toBe('pending');
    const douaa = await http().get('/api/v1/adhkar/categories?kind=douaa').expect(200);
    expect(douaa.body.categories.length).toBeGreaterThan(50);
    await http().get('/api/v1/adhkar/categories?kind=autre').expect(400);
  });

  it('sert le détail d’une catégorie', async () => {
    const res = await http().get('/api/v1/adhkar/categories/morning-evening').expect(200);
    expect(res.body.items.length).toBeGreaterThan(10);
    await http().get('/api/v1/adhkar/categories/inconnue').expect(404);
  });

  it('expose le manifeste des contenus sans cache', async () => {
    const res = await http().get('/api/v1/content/manifest').expect(200);
    expect(res.body.quran).toMatchObject({ surahs: 114, verses: 6236 });
    expect(res.headers['cache-control']).toBe('no-cache');
  });

  it('n’envoie aucun cookie et pose les en-têtes de sécurité', async () => {
    const res = await http().get('/api/v1/quran/surahs/1').expect(200);
    expect(res.headers['set-cookie']).toBeUndefined();
    expect(res.headers['x-content-type-options']).toBe('nosniff');
  });
});

describe('intégrité du texte coranique', () => {
  it('refuse de démarrer si un verset a été modifié', () => {
    const dir = mkdtempSync(join(tmpdir(), 'muslem-'));
    for (const f of ['adhkar.json', 'manifest.json']) copyFileSync(join(CONTENT_DIR, f), join(dir, f));
    const quran = JSON.parse(readFileSync(join(CONTENT_DIR, 'quran.json'), 'utf8'));
    quran.surahs[0].verses[1] = quran.surahs[0].verses[1] + ' ';
    writeFileSync(join(dir, 'quran.json'), JSON.stringify(quran));
    expect(() => new ContentService(dir).load()).toThrow(/Empreinte du texte coranique invalide/);
  });
});
