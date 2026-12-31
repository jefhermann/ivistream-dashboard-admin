# IviStream Admin

Back-office web (Flutter Web) de la plateforme IviStream.

L'architecture fait foi dans [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) :
`app → features → shared → core`, Riverpod 3, auto_route, Dio + Retrofit, `Result` (fpdart), envied, l10n ARB.

> Flutter 3.47+ : Material vient du package **`material_ui`** (`import 'package:material_ui/material_ui.dart'`),
> plus de `package:flutter/material.dart` dans le code applicatif.

## Démarrer

```bash
cp .env.example .env               # API_URL=http://localhost:3000/api
flutter pub get
dart run tool/l10n_merge.dart && flutter gen-l10n
dart run build_runner build -d     # retrofit, auto_route, envied, flutter_gen
flutter run -d chrome
```

`--dart-define=API_URL=...` reste prioritaire sur `.env`.

## Traductions

Chaque feature a son fragment dans `lib/l10n/fragments/<feature>.<locale>.json` (clés préfixées par la feature).
`tool/l10n_merge.dart` les fusionne dans `app_fr.arb` / `app_en.arb` (ne pas éditer ces deux fichiers à la main).

## Nouvelle feature

```bash
mason get
mason make feature --name <nom> --package ivistream_dashboard_admin
```

La route est ajoutée dans `lib/src/app/router/routes/common_routes.dart` (marqueur `// mason:routes`).
Pour un onglet du tableau de bord, la déplacer dans `dashboard_routes.dart` et l'ajouter au menu
(`DashboardShellScreen`).

## Qualité

```bash
flutter analyze
flutter test
```

## Déploiement

GitHub Actions (`.github/workflows/firebase-hosting-merge.yml`) : analyse + tests sur chaque PR,
build `--wasm --web-content-hash` et déploiement Firebase Hosting sur `main` (prod) et `staging`.
La variable de dépôt `API_URL` alimente `.env` et `--dart-define`.

Pour reproduire le build de production :

```bash
flutter build web --release --wasm --web-content-hash --no-source-maps
dart run tool/web_postbuild.dart   # retire les polices inutiles, précharge les autres
```

Ne pas réintroduire d'imports différés : `--web-content-hash` les refuse.
