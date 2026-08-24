# labees_dashboard Development Guidelines

**Master Reference**: `.specify/memory/constitution.md` (v1.13.0) — all detailed rules sourced from here.
Auto-updated: 2026-06-15

## Technologies

- Dart 3.8+ / Flutter 3.x
- State: `flutter_bloc` (Cubits only)
- Dependency injection: `get_it`
- Routing: `go_router`
- Networking: `retrofit` + `dio` + `pretty_dio_logger`
- Serialisation: `freezed` (states) + `json_serializable` (models)
- Localisation: `easy_localization` (ar, en)
- Responsive UI: `flutter_screenutil`
- Error handling: `dartz` `Either<ApiErrorHandler, T>` (left is `ApiErrorHandler` from `ApiErrorHandler.handle(e)`; access message via `error.apiErrorModel.errorMessage`)

## Project Structure

```text
lib/
├── core/
│   ├── di/                      # GetIt registrations
│   ├── helpers/                 # constants.dart (ALL enums), regex, extensions
│   ├── localization/            # app_languages.dart
│   ├── network/                 # Dio, Retrofit, ApiErrorHandler, ApiErrorModel
│   ├── routing/                 # app_router.dart (GoRouter)
│   ├── themes/                  # app_colors.dart, app_text_styles.dart, font_helper.dart
│   ├── screens/                 # shared full-screen widgets
│   └── widgets/                 # AppTextFormField, AppTextButton, reusable components
│
├── features/
│   └── [feature]/
│       ├── data/
│       │   ├── apis/            # endpoint constants, Retrofit service
│       │   ├── models/          # @JsonSerializable response models
│       │   └── repos/           # repository implementations
│       ├── domain/              # OPTIONAL — omit if no business logic
│       │   ├── repos/           # abstract repo interfaces
│       │   └── usecases/        # single-operation use cases
│       └── presentation/
│           ├── cubits/          # ONE Cubit per feature (@freezed states)
│           ├── screens/         # routable screen widgets
│           └── widgets/         # screen-specific sub-widgets
│
├── assets/
│   ├── fonts/                   # Cairo, Changa, Tajawal
│   ├── images/
│   ├── langs/                   # ar.json, en.json
│   └── lottie/
│
└── test/                        # mirrors lib/ structure
```

## Code Generation

```bash
# Retrofit, Freezed, json_serializable, go_router
flutter pub run build_runner build --delete-conflicting-outputs

# Easy Localization (keys)
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization

# Easy Localization (asset loader)
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization

# Analysis + tests
flutter analyze
flutter test
flutter run -d chrome
```

## Core Principles

### I. Clean Architecture (NON-NEGOTIABLE)

- **Presentation** → **Domain** ← **Data**
- Domain layer is OPTIONAL when: (1) no business logic, (2) single stable data source, (3) not shared across screens
- Use cases and repositories return `Either<ApiErrorHandler, T>` via `dartz`; left is `ApiErrorHandler` from `ApiErrorHandler.handle(e)`; never wrap in `Failure` class
- When domain is omitted: Cubit injects concrete repo directly + comment `// Domain layer omitted: pure pass-through`

### II. SOLID Principles

- Single Responsibility, Open/Closed, Liskov Substitution, Interface Segregation, Dependency Inversion
- All DI wiring via `get_it` in `lib/core/di/`; no `new ConcreteClass()` outside DI modules

### III. User Experience Consistency

- **Responsive**: All dimensions use `flutter_screenutil` (`.w`, `.h`, `.sp`, `.r`); no hard-coded pixels
- **RTL**: Bidirectional testing for ar/en; use `easy_localization` for every user-facing string
- **Loading/Error**: Every network screen MUST show shimmer + meaningful error with retry
- **Routes**: Declare centrally in `app_router.dart`; every screen class has `static const String routePath = '/...'`
- **Theme**: Use `AppColors.xxx`, `TextStyles.xxx` only; no inline hex literals or `TextStyle(...)`
- **Feedback**: Immediate visual feedback for user actions (progress, Lottie, dialogs)
- **Colors**: When a design specifies a color visually indistinguishable from existing `AppColors`, reuse it
- **Text styles**: New styles MUST be added to `app_text_styles.dart` first, then referenced in widgets

### IV. Testing Standards

- Unit tests: ≥ 80% coverage for `domain/` and `core/`
- Widget tests: Happy-path for critical UI flows (login, checkout, etc.)
- Integration tests: P1 user stories
- Test files mirror `lib/` under `test/`; use `bloc_test`, `mockito`
- Every Cubit state transition verified with `bloc_test` or explicit `emit` assertions

### V. Code Quality

- **Immutability**: Cubit states use `@freezed` (sealed unions); data models use `@JsonSerializable`
- **Null safety**: Full sound null safety; justify nullable types; never force-unwrap without guard
- **Linting**: Zero warnings on `flutter_lints`; custom rules in `analysis_options.yaml` must be documented
- **Code generation**: Never manually edit `*.g.dart`, `*.freezed.dart`, `*.gr.dart`; always run `build_runner`
- **Dead code**: Remove commented code, unused imports, unreachable branches before merge
- **Naming**: `UpperCamelCase` (classes), `lowerCamelCase` (vars/methods/files), `snake_case` (feature folders)
- **File length**: No file > 300 lines; refactor before adding new logic
- **Enums**: ALL enums (shared + feature-scoped) → `core/helpers/constants.dart` ONLY
  - Every variant MUST have `@JsonValue('...')`
  - Never add `fromString()` factory; use `$enumDecode` for JSON decoding
  - Enums MAY carry `final` fields (displayName, color, percentage, etc.)
- **Vendor/Brand Owner Alias**: `UserRole.brandOwner` is the ONLY vendor identity; `UserRole.vendor` is forbidden
- **Model Field Typing**: Use most specific Dart types — enums for finite string/int sets, `DateTime` for dates, `bool` for flags

### VI. Performance Requirements

- **60 fps**: Expensive ops (JSON, image decode) off the main isolate
- **Timeouts**: All Dio requests ≤ 10 s connect, ≤ 15 s receive
- **Images**: `cached_network_image` with placeholder + fallback; never `Image.network`
- **Pagination**: `infinite_scroll_pagination` for unbounded lists
- **Build-time config**: Flavours via `main_development.dart` / `main_production.dart`; no runtime env switching
- **Startup**: Cold-start to interactive ≤ 3 s on mid-range device
- **Memory**: Close/dispose Cubits, repos, streams when scope ends; `@lazySingleton` with `dispose` hooks

### VII. Cubit & State Conventions

- **One Cubit per feature (NON-NEGOTIABLE)**
- States are `@freezed` sealed unions in `[feature]_state.dart`
- Every async operation: loading → (success OR error); never both
- Three variants per operation: `[action]Loading`, `[action]Success`, `[action]Error`
- Cubit owns `TextEditingController`s, `FocusNode`s, `PagingController`s; dispose in `close()`
- **Simple UI state rule**: Password show/hide, checkbox toggle, tab index, accordion state → `StatefulWidget/setState`, NOT Cubit
- `GlobalKey<FormState>` may live in Cubit when it owns the form; widget calls `validate()` before invoking Cubit method
- Error values on `Either` left side: ALWAYS `ApiErrorHandler` (from `ApiErrorHandler.handle(e)`); access message via `error.apiErrorModel.errorMessage`; never wrap in `Failure` class
- Use `result.fold((error) → emit error, (data) → emit success)` from `dartz`; never bare `try/catch`
- **Consuming state**:
  - `BlocListener`: side-effects only (navigation, dialogs, Lottie, snackbars); MUST use `state.whenOrNull(...)`
  - `BlocBuilder`: UI rebuilds only; MUST use `state.maybeWhen(orElse: () → SizedBox.shrink(), ...)`
  - `context.read<Cubit>()`: one-time imperative reads
  - `context.watch<Cubit>()`: FORBIDDEN; use `BlocBuilder` instead
- **Granular rebuilds**: Wrap only specific sub-trees that depend on relevant state; never wrap entire screen unless all pixels change
- **Multi-concern Cubits**: Use `buildWhen` / `listenWhen` to filter state changes by concern
- **Pattern matching**: Use `maybeWhen`, `whenOrNull`, `when` (exhaustive); never bare `if (state is X)` in builder/listener bodies

### VIII. Core Infrastructure Reuse

- **Asset paths**: Reference via constants in `core/helpers/constants.dart` (AppImages/AppAssets class); no string literals in widgets
- **Validation**: Use `RegExp` from `core/helpers/app_regex.dart`; no inline patterns
- **Local storage**: All `SharedPreferences` via `core/helpers/shared_pref_helper.dart`
- **HTTP**: All `Dio` calls via `core/network/dio_client.dart` (`DioClient.getDio()`); never construct new `Dio`
- **Retrofit services**: Always annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)`; keep `{String baseUrl}` in factory only for non-standard endpoints; never pass `baseUrl:` in `setupGetIt()` registrations — just `ServiceClass(dio)`
- **Core widgets**: Use `AppTextFormField`, `AppTextButton` directly; never wrap or sub-class
  - Missing params MUST be added to core widget, not created as parallel feature widget
- **Screen decomposition rules**:
  1. **Inline**: Simple text, single-style labels, `TextButton` links, direct core widget usage → stay in `build` method
  2. **Extract as form widget**: Two+ related inputs with shared form key / validators → named feature widget (e.g. `LoginFormFields`)
  3. **Extract as text widget**: `RichText` / `TextSpan` / multi-style text → named feature widget (e.g. `CreateAccountText`)
  4. **Location**: Extracted widgets → `lib/features/<feature>/presentation/widgets/` (public named classes); never as private `_` helpers in screen file
  5. **Core widgets never wrapped**: `AppTextButton` + `AppTextFormField` used directly; wrappers forbidden
- **Promote to core**: Any feature widget needed by 2+ screens → move to `core/widgets/` before second usage
- **Ask before duplicating**: If a need overlaps with existing core but doesn't fully fit, raise it with maintainer before alternative implementation

## Quick Reference — Command Checklist

```bash
# After any code changes
flutter pub run build_runner build --delete-conflicting-outputs
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization

# Before merge
flutter analyze       # zero warnings required
flutter test          # all tests pass
flutter run -d chrome # verify on target device
```

## Key Files

| File | Responsibility |
|------|-----------------|
| `core/helpers/constants.dart` | App-wide constants, AppImages/AppAssets, ALL enums |
| `core/helpers/app_regex.dart` | Validation patterns |
| `core/helpers/extensions.dart` | Dart extension methods |
| `core/helpers/shared_pref_helper.dart` | Local storage wrapper |
| `core/network/api_constants.dart` | Base URLs, shared endpoints |
| `core/network/dio_client.dart` | Dio instance with timeouts |
| `core/network/api_error_handler.dart` | DioException → ApiErrorModel |
| `core/network/api_error_model.dart` | @JsonSerializable error envelope |
| `core/di/dependency_injection.dart` | GetIt registrations |
| `core/routing/app_router.dart` | Centralised GoRouter setup |
| `core/themes/app_colors.dart` | Colour palette |
| `core/themes/app_text_styles.dart` | Typography constants |
| `core/themes/app_theme.dart` | ThemeData (light/dark) |
| `core/widgets/app_text_form_field.dart` | Standard form field |
| `core/widgets/app_text_button.dart` | Standard button |
| `assets/langs/en.json` | English strings |
| `assets/langs/ar.json` | Arabic strings |
