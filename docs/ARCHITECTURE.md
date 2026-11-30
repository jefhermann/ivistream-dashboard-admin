# Architecture du projet

> Statut : **proposition v1 — à valider en équipe**. Une fois validée, ce document fait foi : le CLI (bricks Mason) génère du code qui la respecte, et la revue de code s'y réfère.

Stack : Flutter · Riverpod 3 (Notifier / AsyncNotifier) · auto_route · Dio + Retrofit · fpdart (`Either`) · envied · flutter_secure_storage · intl (ARB) · flutter_gen.

---

## 1. Vue d'ensemble

```
lib/
├── main.dart                     # point d'entrée minimal → bootstrap()
├── bootstrap.dart                # init SDK (OneSignal, Crashlytics…), ProviderScope, runApp
├── gen/                          # généré par flutter_gen (assets, fonts) — ne pas éditer
├── l10n/                         # *.arb (sources) + fichiers générés par gen-l10n
└── src/
    ├── app/                      # assemblage de l'application
    │   ├── app.dart              # widget App (MaterialApp.router)
    │   ├── router/               # app_router.dart (+ .gr.dart), guards
    │   └── theme/                # AppTheme, AppColors, AppTextStyles, ThemeModeNotifier
    │
    ├── core/                     # infrastructure, AUCUNE UI, AUCUNE feature
    │   ├── core.dart
    │   ├── env/                  # Env (envied)
    │   ├── errors/               # Failure, ErrorHandler, Result
    │   ├── network/              # dio_provider, interceptors, DataResponse, safeApiCall
    │   ├── storage/              # SecureStorageService + provider
    │   ├── session/              # SessionNotifier (token en mémoire, logout global)
    │   └── services/             # connectivity, biometric, push, permission, turnstile, ip…
    │
    ├── shared/                   # réutilisable par plusieurs features (ex-"commons")
    │   ├── shared.dart
    │   ├── widgets/              # buttons, inputs, texts, dialogs, modals, containers,
    │   │                         # spacers, gestures, feedback, layout
    │   ├── extensions/           # BuildContextX, StringX, DateTimeX…
    │   ├── utils/                # fonctions pures : amount, validators, formatters
    │   └── models/               # modèles transverses : Pagination, AppLanguage
    │
    └── features/
        ├── features.dart
        └── <feature>/
            ├── <feature>.dart    # barrel PUBLIC de la feature
            ├── data/
            │   ├── api/          # Retrofit (@RestApi)
            │   ├── models/       # DTO (fromJson / toJson), immuables
            │   └── repositories/ # appelle l'API, renvoie Result<T>
            ├── application/
            │   ├── <feature>_providers.dart   # api, repository, providers de lecture
            │   ├── <feature>_controller.dart  # actions utilisateur (AsyncNotifier)
            │   └── <feature>_state.dart       # (optionnel) états scellés d'un flow
            └── presentation/
                ├── screens/      # @RoutePage, un écran = un fichier
                └── widgets/      # widgets utilisés uniquement par cette feature
```

---

## 2. Règles de dépendance

```
app ──► features ──► shared ──► core
  └──────────────────────┴────────► core
```

| Module     | Peut importer                         | Ne doit JAMAIS importer      |
|------------|---------------------------------------|------------------------------|
| `core`     | packages externes                     | `shared`, `features`, `app`  |
| `shared`   | `core`, `l10n`, `gen`                 | `features`, `app`            |
| `features` | `core`, `shared`, `l10n`, `gen`, `app/theme`, barrel d'une autre feature | `app/router` (sauf routes générées), fichiers internes d'une autre feature |
| `app`      | tout                                  | —                            |

Entre features : on importe **uniquement le barrel** (`package:manna_mobile/src/features/auth/auth.dart`) et on consomme des **providers** ou des **modèles**, jamais un écran ou un widget interne d'une autre feature. Si deux features partagent un widget, il monte dans `shared/widgets`.

Un modèle utilisé par `core` ou `shared` (ex. `AppLanguage`) vit dans `shared/models`, pas dans une feature.

---

## 3. Responsabilités par couche

**data/api** — Déclaration Retrofit uniquement. Les flags Dio passent par `@Extra({ApiFlags.skipAuth: true})`.

**data/models** — DTO immuables (`final`, constructeur `const`, `fromJson`, `toJson`, `copyWith`). Pas de logique métier, pas de données sensibles persistées (PIN, OTP).

**data/repositories** — Seul endroit qui appelle l'API. Chaque méthode renvoie `Future<Result<T>>` via `safeApiCall`. Pas de `try/catch` manuel, pas de `response.when`. Les écritures en stockage passent par le provider de stockage injecté et sont **awaitées**.

```dart
class BeneficiaryRepository {
  BeneficiaryRepository(this._api);
  final BeneficiaryApi _api;

  Future<Result<List<BeneficiaryModel>>> getAll({String? search, required int page, required int limit}) =>
      safeApiCall(() => _api.getBeneficiaries(search ?? '', page, limit), (r) => r.item?.result ?? const []);

  Future<Result<Unit>> delete(String id) =>
      safeApiCall(() => _api.deleteBeneficiary(id), (_) => unit);
}
```

**application** — Riverpod.
- *Lecture* : `FutureProvider` / `AsyncNotifier` (avec pagination si besoin) qui transforment `Result` en `AsyncValue` (`fold((f) => throw f, (v) => v)`).
- *Écriture* : un `AsyncNotifier<void>` (ou état scellé pour un flow multi-étapes comme l'auth) avec un helper `_run` qui bloque les doubles appels et passe par `AsyncValue.guard`.
- Après une écriture réussie : `ref.invalidate(<listProvider>)`.

**presentation** — Widgets uniquement. `ref.watch` dans `build`, `ref.read` uniquement dans les callbacks, `ref.listen` pour les effets (navigation, snackbar). Aucune instanciation de service ou de repository.

---

## 4. Gestion des erreurs

```
DioException / parsing ─┐
backend {error: true} ──┴─► safeApiCall ─► Result<T> = Either<Failure, T>
                                                │
                       controller : fold → throw Failure → AsyncError
                                                │
                       écran : ref.listen → failure.localizedMessage(context)
```

- `Failure` (scellée) : `NetworkFailure`, `UnauthorizedFailure`, `ServerFailure(message, statusCode)`, `UnknownFailure`.
- Les messages par défaut ne sont **pas** écrits en dur en français dans `core` : une extension `Failure.localizedMessage(BuildContext)` dans `shared` traduit via `AppLocalizations`, et n'utilise le message serveur que s'il est non vide.
- Statuts HTTP : `validateStatus` laisse Dio lever une exception pour tout statut ≥ 400 ; `ErrorHandler` extrait le message backend de `response.data`. Une seule voie d'erreur, pas deux.

---

## 5. Session et stockage

- `secureStorageProvider` est la **seule** façon d'accéder au stockage (`ref.read(secureStorageProvider)`), jamais `SecureStorageService()` directement — sinon le provider ne sert à rien et les tests sont impossibles.
- `SessionNotifier` (core/session) garde le token en mémoire après lecture initiale ; l'`AuthInterceptor` lit la mémoire, pas le disque à chaque requête.
- Le refresh échoué déclenche `SessionNotifier.expire()` ; l'`AuthGuard` du router redirige vers la connexion. Vider le stockage ne suffit pas : l'UI doit être notifiée.
- Le PIN n'est jamais stocké en clair sur l'appareil. Le déverrouillage rapide passe par la biométrie qui protège l'accès au refresh token.

---

## 6. Conventions de nommage

| Élément                 | Fichier                          | Classe / symbole                  |
|-------------------------|----------------------------------|-----------------------------------|
| Écran                   | `transfer_screen.dart`           | `TransferScreen` → `TransferRoute`|
| Widget                  | `amount_keypad.dart`             | `AmountKeypad` (pas de suffixe `Widget`) |
| API                     | `transfer_api.dart`              | `TransferApi`, `transferApiProvider` |
| Repository              | `transfer_repository.dart`       | `TransferRepository`, `transferRepositoryProvider` |
| Controller (actions)    | `transfer_controller.dart`       | `TransferController`, `transferControllerProvider` |
| Lecture                 | `transfer_providers.dart`        | `transfersProvider`, `transferDetailsProvider` |
| Modèle                  | `transfer_model.dart`            | `TransferModel`                   |
| États d'un flow         | `transfer_state.dart`            | `sealed class TransferState`      |
| Util pur                | `amount_util.dart`               | `abstract final class AmountUtil` |
| Extension               | `string_extension.dart`          | `extension StringX on String`     |
| Service                 | `biometric_service.dart`         | `BiometricService`, `biometricServiceProvider` |
| Barrel                  | `<dossier>.dart`                 | —                                 |

Interdits : dossiers `utils/utils`, `widgets/widgets` ; classes « fourre-tout » (`AppExtension`) ; widgets dans `utils/`.

---

## 7. Imports

- **Toujours** des imports `package:` (pas de `../../../../`). Activé par le lint `always_use_package_imports`.
- Hors de sa feature, on importe le barrel ; dans sa feature, on peut importer le fichier précis.
- Pas d'import `flutter_riverpod` **et** `hooks_riverpod` dans le même projet : `hooks_riverpod` ré-exporte tout, on n'utilise que lui si on garde les hooks.

---

## 8. Génération de code

```bash
dart run build_runner build -d   # retrofit, auto_route, envied
flutter gen-l10n                 # traductions
fluttergen                       # assets (si non intégré à build_runner)
```

Les fichiers `*.g.dart`, `*.gr.dart` et `gen/` sont générés : ne jamais les éditer à la main.

---

## 9. Lints (`analysis_options.yaml`)

```yaml
include: package:very_good_analysis/analysis_options.yaml   # ou flutter_lints au minimum
linter:
  rules:
    always_use_package_imports: true
    unawaited_futures: true          # attrape les saveData() non awaités
    avoid_print: true
    public_member_api_docs: false
analyzer:
  exclude: ["**/*.g.dart", "**/*.gr.dart", "lib/gen/**", "lib/l10n/l10n*.dart"]
```

---

## 10. Tests

```
test/
├── core/            # ErrorHandler, safeApiCall, AuthInterceptor
├── shared/          # utils, extensions (tests unitaires purs)
└── features/<feature>/
    ├── data/        # repository avec API mockée (mocktail)
    └── application/ # controllers via ProviderContainer + overrides
```

Minimum exigé par feature : un test de repository (succès, `error: true`, exception Dio) et un test de controller.

---

## 11. Checklist d'une nouvelle feature

1. `mason make feature -o lib/src/features --name <nom>`
2. Endpoints dans `data/api`, modèles dans `data/models`
3. Méthodes du repository via `safeApiCall`
4. Providers de lecture + actions du controller
5. Écran(s) + route dans `app_router.dart`
6. Clés l10n FR/EN
7. `dart run build_runner build -d` puis `flutter analyze` sans warning
8. Tests repository + controller
