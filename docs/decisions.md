# Décisions d'architecture

| # | Décision | Pourquoi |
| --- | --- | --- |
| 1 | Horaires de prière, Qibla et calendrier hégirien calculés sur l'appareil (paquets `adhan` et `hijri`) | Fonctionne hors connexion, aucun coût serveur, la position n'est jamais transmise |
| 2 | Contenus religieux embarqués en JSON dans l'app et servis tels quels par l'API | Une seule source (`content/dist`), générée et contrôlée par `tools/content` |
| 3 | Contenus religieux en arabe uniquement ; seules l'interface et les menus sont bilingues FR/AR | Exigence du projet ; aucune traduction à faire valider |
| 4 | Empreinte SHA-256 du texte coranique figée dans `content/quran.sha256`, revérifiée par la CI et au démarrage de l'API | Garantir que le texte n'est jamais modifié, même par erreur |
| 5 | Pas de module d'IA | Retiré du périmètre |
| 6 | Réglages et compteurs stockés localement (SharedPreferences) ; pas de compte en Phase 1 | Confidentialité par défaut ; la synchronisation facultative (Keycloak, PostgreSQL) arrive en Phase 2 |
| 7 | Rappels de prière planifiés localement (6 jours glissants, 30 notifications) | Pas de serveur de push ; reste sous la limite iOS de 64 notifications |
| 8 | Contrôle i18n en CI : parité des clés ARB, placeholders, aucun texte en dur dans les widgets | Garantir une interface complète dans les deux langues |
