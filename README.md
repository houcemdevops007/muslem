# MUSLEM

**رفيق المسلم في حياته اليومية — Votre compagnon musulman au quotidien**

100 % gratuit — sans publicité — sans abonnement. Projet à but non lucratif, لوجه الله تعالى.

- Interface et menus : **français et arabe** (LTR / RTL), changement de langue sans redémarrage.
- Contenus religieux (Coran, Adhkar, Douaa) : **arabe uniquement**, sans traduction ni translittération.
- Horaires de prière, Qibla et calendrier hégirien **calculés sur l'appareil** : rien n'est envoyé à un serveur.

Référence : *MUSLEM — Cahier des charges v2*.

## Contenu du dépôt

| Dossier | Rôle |
| --- | --- |
| `apps/mobile` | Application Flutter (Android, iOS, Web) |
| `services/api` | API NestJS : contenus en lecture seule, ETag, cache |
| `content/` | Contenus générés (`dist/`) et empreinte figée du texte coranique (`quran.sha256`) |
| `tools/content` | Génération et contrôle des contenus, contrôle i18n FR/AR |
| `deploy/` | Chart Helm (Traefik, HPA, PDB) et Application Argo CD |
| `.github/workflows` | CI : contenus, i18n, Flutter, API, image Docker + Trivy |

## Ce qui est livré (Phase 0 + début de Phase 1)

| Module | État |
| --- | --- |
| Choix de la langue au premier lancement, interface FR/AR, RTL | ✅ |
| Horaires de prière (12 méthodes dont UOIF, Asr hanafite), prochaine prière avec compte à rebours | ✅ |
| Rappels de prière planifiés localement, dans la langue choisie | ✅ |
| Qibla (boussole, vibration à l'alignement) | ✅ |
| Saint Coran : 114 sourates, recherche, lecture, marque-page et reprise | ✅ |
| Adhkar (matin/soir, après la prière, sommeil, réveil, adhan) et Douaa (Hisn al-Muslim) | ✅ — textes en attente de validation |
| Tasbih (objectifs 33/99/100, total) | ✅ |
| Calendrier hégirien (Umm al-Qura, ajustement ±2 j, événements, convertisseur) | ✅ |
| Paramètres, À propos (texte de mission), confidentialité | ✅ |
| API de contenus + Helm + Argo CD + CI | ✅ |
| Récitations, Tafsir, Hadiths, Ramadan, Zakat, Academy, Kids, Family, cartes… | Phases 2 à 4 |

## Démarrer

### Contenus

```bash
cd tools/content
npm ci
npm run build        # régénère content/dist et apps/mobile/assets/data
npm run verify       # 114 sourates, 6 236 versets, empreinte inchangée
npm run check-i18n   # parité des clés FR/AR, placeholders, aucun texte en dur
```

Si la source du Coran change, `build` échoue : vérifier la nouvelle version puis relancer avec `--update-pin`.

### Application mobile

Flutter ≥ 3.32 requis.

```bash
cd apps/mobile
python3 tool/setup_platforms.py   # une fois : crée android/ ios/ web/ et ajoute permissions + desugaring
flutter test
flutter run
```

### API

```bash
cd services/api
npm ci
npm test
npm run build && npm start        # http://localhost:3000/api/v1/quran/surahs
```

Image : `docker build -f services/api/Dockerfile .` (depuis la racine).

| Route | Réponse |
| --- | --- |
| `GET /health` | Sonde Kubernetes |
| `GET /api/v1/content/manifest` | Versions et empreintes des contenus |
| `GET /api/v1/quran/surahs` | Liste des sourates |
| `GET /api/v1/quran/surahs/:n` | Une sourate (arabe) |
| `GET /api/v1/quran/surahs/:n/verses/:v` | Un verset |
| `GET /api/v1/adhkar/categories?kind=adhkar\|douaa` | Catégories |
| `GET /api/v1/adhkar/categories/:id` | Textes d'une catégorie |

## Sources des contenus

| Contenu | Source | Licence | Validation |
| --- | --- | --- | --- |
| Texte du Coran (uthmani) | The Noble Qur'an Encyclopedia (quranenc.com), via `quran-json` 3.1.2 | CC-BY-SA 4.0 | Contrôles automatiques ; empreinte figée |
| Adhkar et Douaa | Hisn al-Muslim, via `@kazishariar/hisnul-muslim-data` 1.0.3 | CC-BY-4.0 | **En attente du comité** (nombres de répétitions et références à ajouter) |
| Polices | Amiri, Amiri Quran, Noto Naskh/Sans Arabic, Inter | SIL OFL 1.1 | — |

## Points ouverts

- Licence du code source (AGPL-3.0 ou GPL-3.0) : aucun fichier `LICENSE` tant que ce n'est pas décidé.
- Comité scientifique pour valider Adhkar et Douaa avant publication sur les stores.
- Hébergement des images : `deploy/helm/muslem-api/values.yaml` pointe vers `ghcr.io/houcemdevops007/muslem-api` à ajuster.
