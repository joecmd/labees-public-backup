<!--
SYNC IMPACT REPORT
==================
Version change: 1.13.0 → 2.0.0 (MAJOR — redefined Principle IV Testing Standards: testing is now OPTIONAL, no MUST-level test requirements remain)

Modified sections (this amendment, 2026-06-25):
  - Principle IV (Testing Standards): All MUST-level requirements (unit/widget/integration test
    coverage, ≥80% target, per-screen widget test, bloc_test per Cubit transition) REMOVED.
    Testing is now OPTIONAL; absence of tests MUST NOT block merge, fail a Constitution Check,
    or be recorded as a deviation. Manual verification (quickstart + flutter analyze) is permitted
    in lieu of automated tests. Conventions retained as SHOULD/MAY for when tests are written.
  - Governance: Version → 2.0.0; Last Amended → 2026-06-25.

Templates to review for IV alignment:
  - .specify/templates/checklist-template.md — remove/soften any mandatory testing checklist items
  - .specify/templates/plan-template.md      — Constitution Check no longer needs a testing gate

Rationale: Maintainer decision — the project (admin/vendor dashboard, incl. brownfield fix batches)
does not require automated tests; correctness is verified manually. This is a deliberate MAJOR
governance change, not a per-feature exception.

------------------------------------------------------------------------------
Prior report (Version change: 1.11.0 → 1.12.0 — MINOR — synced with app_constitution.md v1.6.0; added Principle VIII for UI state feedback patterns; renumbered principles)

Modified sections:
  - Principle III §User Experience Consistency: Added "Scrollable Layouts & App Bars" bullet (CustomScrollView + LabeesAppBar rule)
  - Principle VIII (NEW): Loading, Error & Success State UI Standards — complete insertion with patterns A-D, 6 code examples, 2 decision matrices
  - Principle IX (was VII): Cubit & State Conventions — renumbered (no content changes; internal "See Principle VII" updated to "See Principle IX")
  - Principle X (was VIII): Core Infrastructure Reuse — renumbered (no content changes)
  - Bootstrap §1: Added `app_dialogs.dart` to directory skeleton
  - Bootstrap §2: Added "Domain Layer Decision Rule" table to Feature Folder Structure
  - Governance: Updated last amendment date to 2026-04-17, version to 1.12.0

Added sections:
  - Principle VIII (A–D subsections, 6 code examples, 2 decision matrices)
  - Domain Layer Decision Rule table
  - `app_dialogs.dart` to directory skeleton
  - Scrollable Layouts & App Bars rule to Principle III

Removed sections: N/A

Templates reviewed:
  - .specify/templates/plan-template.md      ✅ no principle-specific gates — no change
  - .specify/templates/spec-template.md      ✅ no principle-specific gates — no change
  - .specify/templates/checklist-template.md ✅ verify principles list updated if needed
  - .specify/templates/constitution-template.md ✅ no changes needed

Kept from constitution.md (more comprehensive than app_constitution.md):
  - Vendor rule: UserRole.brandOwner as single vendor identity (missing in app_constitution.md)
  - Detailed enum guidance: @JsonValue, no manual value field, no fromString factory, enum attributes as final fields
  - Simple UI state rule: Password toggle, checkbox, accordion → setState, NOT Cubit (missing in app_constitution.md)
  - Screen-level widget decomposition: 5 detailed rules with examples (more comprehensive)
  - AutoRouteWrapper pattern for Cubit provisioning (more modern than GoRouter pageBuilder)

Follow-up TODOs:
  - Verify existing features (Cart, Notifications, Orders) comply with new Principle VIII Pattern 1 & 2 definitions.
  - Update any screens currently using `SizedBox.shrink()` to hide errors to use Principle VIII Pattern 1 (ErrorRetryWidget).
  - Audit success state handling across all features; add Principle VIII Pattern 2 dialogs where appropriate.
  - Sync app_constitution.md with improvements from constitution.md (vendor rule, enum guidance, simple UI state rule).
-->

# Labees Constitution

## Core Principles

### I. Clean Architecture (NON-NEGOTIABLE)

Every feature MUST be organised into three layers with strict dependency rules:

- **Presentation** (`presentation/`): Cubits + screens + widgets. MUST NOT import directly
  from remote data sources. Depends only on domain abstractions.
- **Domain** (`domain/`): Entities, repository interfaces, use cases. MUST be pure Dart —
  zero Flutter or third-party framework imports. All business logic lives here.
- **Data** (`data/`): Repository implementations, remote API services (Retrofit), local
  storage adapters, and JSON-serializable models. MUST implement domain contract interfaces.

Dependency direction: `presentation → domain ← data`.
Cross-feature imports are forbidden; shared code MUST live in `lib/core/`.
Use cases MUST encapsulate a single business operation and return `Either<ApiErrorHandler, T>`
  via `dartz`. The left side MUST be an `ApiErrorHandler` instance produced by `ApiErrorHandler.handle(e)`;
  wrapping errors in a separate `Failure` class is forbidden.
Repository interfaces (in `domain/repos/`) and their concrete implementations (in
  `data/repos/`) MUST also return `Either<ApiErrorHandler, T>` directly. Data-layer
  implementations MUST catch exceptions inside their methods, call
  `ApiErrorHandler.handle(e)` to obtain an `ApiErrorHandler`, and return `Left(result)`.
  Separate `Failure` wrapper classes are forbidden at every layer.

**Optional domain layer**: The `domain/` sub-folder (use case + repo interface) MUST
  be omitted when ALL of the following are true:

  1. The operation has no business logic — the use case would do nothing but call
     `repository.method(params)` and forward the result unchanged.
  2. There is no need to swap the data source behind an interface (single, stable
     backend with no test-double requirement for the repo).
  3. The feature is not shared across multiple screens or Cubits.

  A use case file that contains nothing but `return _repo.method(params)` MUST NOT
  exist; it provides no value and clutters the architecture. When these conditions
  are met the domain layer MUST be omitted and the Cubit MUST inject the concrete
  repository class directly via `get_it`. The `data/repos/` implementation returns
  `Either<ApiErrorHandler, T>` directly (no interface to implement). This decision
  MUST be documented with a comment in the Cubit file:
  `// Domain layer omitted: pure pass-through — no business logic required.`
  If any business logic is later needed, a domain layer MUST be introduced before
  adding that logic.

### II. SOLID Principles

All Dart/Flutter code MUST comply with the five SOLID principles:

- **Single Responsibility**: Each class (Cubit, use case, repository, widget) owns exactly
  one clearly named responsibility. God classes are forbidden.
- **Open/Closed**: New behaviour MUST be added by extending or composing, never by
  modifying stable abstractions. Use abstract classes and Freezed sealed unions to
  express extension points.
- **Liskov Substitution**: Every concrete repository or service MUST be a transparent
  drop-in for its abstract interface; callers MUST not need to know the implementation.
- **Interface Segregation**: Repository interfaces MUST expose only the operations required
  by their consumers. Do not bundle unrelated data-access methods into one interface.
- **Dependency Inversion**: All cross-layer wiring MUST go through `get_it`. No
  `new ConcreteClass()` calls outside of DI registration modules in `lib/core/di/`.

### III. User Experience Consistency

The UI layer MUST deliver a predictable, accessible, and visually coherent experience:

- **Responsive layout**: All dimensions MUST use `flutter_screenutil` (`sp`, `w`, `h`,
  `r`). Hard-coded pixel values are forbidden in widget files.
- **RTL support**: All layouts MUST pass bidirectional testing. Arabic (`ar`) and English
  (`en`) MUST render correctly; use `Directionality`-aware widgets and
  `easy_localization` keys for every user-facing string.
- **Loading & error states**: Every network-backed screen MUST display a shimmer/skeleton
  loading state or a circular progress indicator (using the current app theme colours, e.g., `AppColors.mainDarkBlueColor` for generic indicators) and a meaningful error state with a retry action. Silent failures are
  forbidden. All screen-level error/retry states MUST reuse the shared `ErrorRetryWidget` from `core/widgets/` rather than inline rebuilds.
- **Scrollable Layouts & App Bars**: Screens with scrollable structures (using `CustomScrollView`) MUST NOT wrap the scroll view in a static `Column` alongside a fixed `LabeesAppBar` (unless a permanently pinned header is explicitly mandated). Instead, the `LabeesAppBar` MUST be placed inside a `SliverToBoxAdapter` within the `CustomScrollView` so it naturally scrolls out of view.
- **Navigation consistency**: Routes MUST be declared centrally using `go_router` or
  another Navigator 2.0-compatible approach. Deep links and back-stack behaviour
  MUST be explicitly defined. Prefer `go_router` for declarative, testable routing;
  avoid ad-hoc `Navigator.push` usage except for small, localized transitions that do
  not affect the global back stack.
- **Route path constants**: Every routable screen class MUST declare a
  `static const String routePath = '/path/here';` constant. Route registrations in
  `app_router.dart` MUST reference `ScreenClass.routePath` rather than duplicating
  the path string. Hard-coded path literals anywhere other than the screen's own
  `routePath` declaration are forbidden. Navigation call sites MUST also use
  `context.go(ScreenClass.routePath)` or `context.push(ScreenClass.routePath)`.
- **Theme compliance**: Colours, typography (Cairo/Changa/Tajawal fonts), and spacing
  MUST be sourced from the centralised theme in `lib/core/themes/`. One-off inline
  styles are forbidden.
  - **Color approximation**: When a design specifies a color that is visually
    indistinguishable from an existing `AppColors` constant (e.g., a near-black
    that differs only by a shade not perceptible at normal viewing distance), the
    existing constant MUST be used. Do not create a near-duplicate constant.
  - **Adding new values**: When a design requires a color or text style that
    genuinely does not exist in `AppColors` / `AppTextStyles`, it MUST be added
    to `app_colors.dart` or `app_text_styles.dart` first and then referenced.
    Inlining hex literals or `TextStyle(...)` objects directly in widget files
    is forbidden.
- **Feedback & animation**: User actions MUST always receive immediate visual feedback
  (progress indicators, success/failure Lottie animations, `material_dialogs` confirmations).

### IV. Testing Standards

Automated testing is **OPTIONAL** for this project. No principle in this constitution
requires unit, widget, or integration tests. The absence of tests MUST NOT block a merge,
fail a Constitution Check, or be recorded as a deviation. Feature correctness MAY be
verified manually (e.g., via a quickstart checklist and `flutter analyze`) in lieu of
automated tests.

When tests ARE written — encouraged for complex business logic and critical flows — they
SHOULD follow these conventions for consistency:

- Test files SHOULD mirror the `lib/` path under `test/` (e.g.,
  `lib/features/login/domain/usecases/login_usecase.dart` →
  `test/features/login/domain/usecases/login_usecase_test.dart`).
- Cubit logic MAY be verified with `bloc_test` or explicit `emit` assertions.
- Mock objects SHOULD use `mockito` (or hand-written fakes) and MUST NOT call real
  network or storage services in unit/widget tests.

### V. Code Quality

- **Immutability**: Cubit states MUST be declared with `@freezed` (immutable, sealed
  unions). Data/response models in the data layer MUST use `@JsonSerializable` for
  JSON mapping. Mutable state outside Cubits is forbidden. See Principle IX for the
  complete Cubit/state authoring conventions.
- **Null safety**: The codebase MUST maintain full Dart sound null safety. Nullable
  types MUST be justified inline; force-unwrap (`!`) without a guard is forbidden.
- **Linting**: All code MUST pass `flutter_lints` with zero warnings before merge.
  Custom lint rules in `analysis_options.yaml` MUST not be disabled without a
  documented rationale.
- **Code generation**: Generated files (`*.g.dart`, `*.freezed.dart`, `*.gr.dart`)
  MUST never be manually edited and MUST always be up-to-date (`build_runner build`
  passes cleanly).
- **Dead code**: Commented-out code blocks, unused imports, and unreachable branches
  MUST be removed before merge. TODOs MUST reference a tracked issue.
  **Exception (UI deferral)**: A UI field, widget call site, or Cubit method stub
  that has no current API equivalent MAY be commented out in-place with a
  `// TODO(#<issue>):` comment explaining the deferral and citing the tracking issue
  number. The `// TODO(#<issue>):` comment MUST appear on its own line directly above
  the commented-out block. Both single-line stubs and entire multi-line widget blocks
  MAY be commented out in-place — the full code MUST remain visible in comments so it
  can be reviewed and reactivated when the API becomes available. This exception is
  strictly limited to UI elements deferred pending API availability; commented-out
  logic, test code, or feature code does not qualify.
- **Naming**: Classes use `UpperCamelCase`; files, variables, and methods use
  `lowerCamelCase`; constants use `lowerCamelCase` with `const`. Feature folders use
  `snake_case`.
- **Maximum file length**: No Dart file SHOULD exceed 300 lines. Refactor beyond this
  threshold before adding new logic.
- **Enums**: ALL application enums — whether shared across features or scoped to a
  single feature — MUST be declared in `core/helpers/constants.dart` alongside the
  app-wide constants. Dedicated `app_enums.dart` files and feature-scoped
  `[feature]_enums.dart` files are forbidden; `constants.dart` is the single source
  of truth for every enum. Inline enum declarations inside class bodies, widget
  files, or `presentation/` files are equally forbidden.
  Every enum variant MUST be annotated with `@JsonValue('...')` (from
  `package:json_annotation`), regardless of whether the enum is currently used in a
  `@JsonSerializable` model. The `@JsonValue` annotation is the single source of truth
  for the serialised string/int representation of each variant. Consequently:
  - A manual `value` field that echoes the JSON string MUST NOT be added.
  - A manual `fromString` factory or static parser method MUST NOT be added. JSON
    decoding MUST use `$enumDecode` / `$enumDecodeNullable` (generated by
    `json_serializable`). Non-JSON string-to-enum mapping MUST use
    `$enumDecode(_$XxxEnumMap, value)` or an explicit `switch` over variants.
  - Additional non-serialisation attributes (e.g., a `percentage` progress step, a
    `displayName` label, a `color` constant) MUST be declared as `final` fields on
    the enum alongside `@JsonValue`; they are permitted and do not conflict with
    JSON serialisation.
- **Vendor / brand owner alias**: `UserRole.brandOwner` is the vendor identity in the
  Labees platform. The terms *vendor*, *brand owner*, and *seller* are used
  interchangeably in design documents, specs, and product discussions; they all map to
  `UserRole.brandOwner` in code. A separate `UserRole.vendor` variant MUST NOT be
  created. Any spec, plan, or implementation that mentions "vendor" MUST resolve to
  `UserRole.brandOwner`.
- **Model field typing**: Fields in `@JsonSerializable` data models MUST use the most
  specific Dart type available:
  - A field whose API response can only hold a finite set of string/int values MUST
    be typed as an `enum`. The enum MUST be declared per the Enums rule above (which
    already mandates `@JsonValue` on every variant). Enums MAY carry named attributes
    (e.g., `displayName`, `color`, `icon`) as `final` fields alongside `@JsonValue`.
  - A field carrying an ISO-8601 or Unix-timestamp date/time value MUST be typed as
    `DateTime` (use `@JsonKey(fromJson: ...)` converter if the API format differs
    from Dart's default ISO-8601 parser).
  - Boolean flags MUST be `bool`, not `int` (0/1) or `String` ('true'/'false'),
    unless the API literally returns a non-boolean type, in which case a
    `fromJson` converter MUST normalise it to `bool`.
  Using `String` or `int` as a proxy for a semantically richer type when a proper Dart type exists is forbidden.

### VI. Performance Requirements

- **Frame budget**: UI MUST maintain 60 fps on the target device tier. Expensive
  operations (JSON parsing, image decoding) MUST run off the main isolate.
- **API timeouts**: All Dio requests MUST declare `connectTimeout` ≤ 10 s and
  `receiveTimeout` ≤ 15 s. Hanging requests are forbidden.
- **Image loading**: All remote images MUST be loaded through `cached_network_image`
  with placeholder and error-fallback widgets. Direct `Image.network` is forbidden.
- **Pagination**: All list screens displaying unbounded data MUST use
  `infinite_scroll_pagination`. Full-collection fetches are forbidden for lists.
- **Build-time constants**: Flavour-specific configuration (`development` vs
  `production`) MUST be resolved at build time via named entry points
  (`main_development.dart` / `main_production.dart`) and environment constants.
  Runtime environment switching is forbidden.
- **Startup**: Cold-start to interactive screen MUST complete in ≤ 3 s on a mid-range
  device. The native splash screen MUST not be removed prematurely.
- **Memory**: Cubits and repositories MUST be closed/disposed when their scope ends.
  `GetIt` registrations that own streams MUST use `@lazySingleton` + `dispose` hooks.

### VII. Static-to-Dynamic UI Wiring (NON-NEGOTIABLE)

When connecting a previously-designed static or placeholder UI to real API data,
the existing widget tree is the design source of truth. Only data values change;
the structure does not.

#### Rules

1. **Preserve the widget tree**: The existing widget hierarchy, layout structure,
   component types, and visual patterns MUST remain intact. Restructuring a layout
   (e.g., collapsing a breadcrumb `RichText` + `Row` into a plain `Row`, replacing
   a structured `_InsightRow` with a differently-shaped `_ActivityRow`) while
   simultaneously making it dynamic is forbidden. Wire first; refactor separately
   only if explicitly approved by the maintainer.

2. **Replace values, not structures**: Only hardcoded string/int/color literals are
   replaced with their dynamic equivalents from the model or Cubit state. The
   surrounding widget — its type, constructor parameters, and position in the tree —
   MUST NOT change.

3. **Same component pattern, new data**: If the static UI uses a specific widget
   pattern to display one data item (e.g., `_InsightRow`, `VendorDetailStatCard`),
   that same pattern MUST be used when displaying additional items sourced from the
   model. Substituting a structurally different widget that renders similar content
   is forbidden.

4. **Comment out when no model backing exists**: Any static UI component that has
   no corresponding field in any API response model MUST be commented out in-place —
   preserving the full code in comments — with a `// TODO(#<issue>):` line directly
   above it explaining what API field or endpoint is missing. Silently deleting UI
   components is forbidden. See Principle V dead-code exception for comment format.

5. **Preserve secondary features**: Edit modes, confirmation dialogs, danger zones,
   breadcrumb navigation, action buttons, and any other secondary UI feature present
   in the static design MUST be preserved. If the backing API action does not exist
   yet, stub the handler method with a `// TODO(#<issue>):` comment but keep the
   full UI wired to the stub.

6. **No implicit redesigns**: Making static UI dynamic is NOT a refactoring
   opportunity. Visual changes, layout improvements, or component substitutions
   require a separate explicit task approved by the maintainer.

### VIII. Loading, Error & Success State UI Standards

This principle ensures consistent, predictable user feedback across all screens.
Every network operation MUST explicitly handle loading, error, and success states
using the patterns defined here.

#### A. Loading State Consistency

**Rule: All loading states MUST display a consistent indicator styled with `AppColors.mainDarkBlueColor`.**

Loading indicators MUST use `CircularProgressIndicator(color: AppColors.mainDarkBlueColor)`.
The container and layout depend on the scroll context:

**1. CustomScrollView (Sliver context):**
```dart
BlocBuilder<YourCubit, YourState>(
  buildWhen: (previous, current) =>
      current is YourLoading ||
      current is YourSuccess ||
      current is YourError,
  builder: (context, state) {
    return state.maybeWhen(
      loading: () => SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: CircularProgressIndicator(
            color: AppColors.mainDarkBlueColor,
          ),
        ),
      ),
      success: (data) { /* render data */ },
      error: (message) { /* error handling */ },
      orElse: () => SliverFillRemaining(child: SizedBox.shrink()),
    );
  },
)
```

**2. Regular scrollable list/column (non-Sliver):**
```dart
BlocBuilder<YourCubit, YourState>(
  buildWhen: (previous, current) =>
      current is YourLoading ||
      current is YourSuccess ||
      current is YourError,
  builder: (context, state) {
    return state.maybeWhen(
      loading: () => Center(
        child: CircularProgressIndicator(
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      success: (data) { /* render data */ },
      error: (message) { /* error handling */ },
      orElse: () => SizedBox.shrink(),
    );
  },
)
```

**3. Inline button/item loading (sized indicator):**
```dart
BlocBuilder<YourCubit, YourState>(
  buildWhen: (previous, current) =>
      current is ItemLoading ||
      current is ItemSuccess ||
      current is ItemError,
  builder: (context, state) {
    return state.maybeWhen(
      itemLoading: () => SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      itemSuccess: (data) { /* show success icon/state */ },
      itemError: (message) { /* show error */ },
      orElse: () => Icon(Icons.add), // or your default widget
    );
  },
)
```

---

#### B. Error State Handling — Two Patterns

**Rule: All error states MUST use ONE of two patterns. Never use `SizedBox.shrink()` to hide errors,
inline custom error UI outside these patterns, or silently ignore failures.**

**Choose Pattern based on:**
- **Pattern 1 (Screen-Level Retry)**: Main screen content fails to load → user needs to retry the entire operation
- **Pattern 2 (Dialog Feedback)**: Item-level operation fails → keep UI in place, just notify user

##### Pattern 1: Screen-Level Error with Retry Button

**When to use:**
- Main content load fails (cart, orders, products, notifications)
- Full screen refresh is appropriate
- User is blocked and must retry

**Implementation:**
```dart
BlocBuilder<YourCubit, YourState>(
  buildWhen: (previous, current) =>
      current is YourLoading ||
      current is YourSuccess ||
      current is YourError,
  builder: (context, state) {
    return state.maybeWhen(
      loading: () => Center(
        child: CircularProgressIndicator(
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      success: (data) {
        // Render your content here
        return ListView(...);
      },
      error: (message) => ErrorRetryWidget(
        message: message,
        onRetry: () {
          context.read<YourCubit>().loadData();
        },
      ),
      orElse: () => SizedBox.shrink(),
    );
  },
)
```

**Features:**
- Displays error message in red, Cairo14 bold
- Shows localized "Retry" button
- User taps to immediately retry
- Single source: `ErrorRetryWidget` from `core/widgets/`

**Real examples in codebase:**
- `cart_screen.dart`: `CartError` → `ErrorRetryWidget`
- `notifications_screen.dart`: `NotificationsError` → `ErrorRetryWidget`

---

##### Pattern 2: Dialog-Based Error (Non-Blocking)

**When to use:**
- Item-level operation fails (update cart item, follow brand, add to favorites)
- Main UI should stay in place
- Error is secondary/optional
- No immediate retry needed in dialog

**Implementation — using BlocListener:**
```dart
@RoutePage()
class YourScreen extends StatelessWidget implements AutoRouteWrapper {
  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<YourCubit>(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<YourCubit, YourState>(
      listenWhen: (previous, current) =>
          current is ItemAddError ||
          current is ItemUpdateError ||
          current is ItemRemoveError,
      listener: (context, state) {
        state.maybeWhen(
          itemAddError: (message) {
            AppDialogs.showDialogError(
              context,
              message,
              onPressed: () {
                // Optional: retry callback or additional logic
              },
            );
          },
          itemUpdateError: (itemId, message) {
            AppDialogs.showDialogError(
              context,
              message,
              onPressed: () {
                // Optional: context.read<YourCubit>().retryUpdate(itemId);
              },
            );
          },
          itemRemoveError: (itemId, message) {
            AppDialogs.showDialogError(
              context,
              message,
            );
          },
          orElse: () {},
        );
      },
      child: Scaffold(
        body: Column(
          children: [
            // Your main content here
          ],
        ),
      ),
    );
  }
}
```

**Features:**
- Modal dialog with error icon (Lottie failed animation)
- Error message centered, proper Cairo styling
- Red "OK" button to dismiss
- UI remains unchanged; user stays in same context after dismissal
- Single source: `AppDialogs.showDialogError()` from `core/helpers/app_dialogs.dart`

**Real examples in codebase:**
- Product favorite toggle error
- Brand follow/unfollow error
- Cart item update error

---

##### Error Pattern Decision Matrix

| Scenario | Pattern | Why |
|----------|---------|-----|
| Screen data load fails (cart, orders) | Pattern 1: ErrorRetryWidget | User blocked; must retry loading entire content |
| Product list fails to load | Pattern 1: ErrorRetryWidget | Primary content is inaccessible |
| Add to cart fails for single item | Pattern 2: Dialog | Other items visible; error is secondary |
| Follow brand fails | Pattern 2: Dialog | User stays on brand page; error is notification |
| Update cart item quantity fails | Pattern 2: Dialog | Cart list remains visible; just notify failure |
| Checkout fails | Pattern 1: ErrorRetryWidget | Critical operation; full retry needed |

---

#### C. Success State Handling — Two Patterns

**Rule: All success states MUST provide user feedback. Choose based on whether UI content changes.**

**Choose Pattern based on:**
- **Pattern 1 (State-Driven UI)**: Success changes what's displayed (loaded data, updated form, etc.)
- **Pattern 2 (Dialog Confirmation)**: Success doesn't visually change UI; just confirm operation completed

##### Pattern 1: State-Driven UI Update

**When to use:**
- Success loads new data that must display (products, orders, profile)
- Success updates form/list content
- UI rebuild is necessary

**Implementation:**
```dart
BlocBuilder<YourCubit, YourState>(
  buildWhen: (previous, current) =>
      current is ProductsLoading ||
      current is ProductsSuccess ||
      current is ProductsError,
  builder: (context, state) {
    return state.maybeWhen(
      loading: () => Center(
        child: CircularProgressIndicator(
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      success: (products) {
        if (products.isEmpty) {
          return Center(
            child: Text(
              context.tr(LocaleKeys.products_noProductsFound),
              style: TextStyles.cairo16BlackMedium,
            ),
          );
        }
        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            return ProductCard(product: products[index]);
          },
        );
      },
      error: (message) => ErrorRetryWidget(
        message: message,
        onRetry: () {
          context.read<YourCubit>().loadProducts();
        },
      ),
      orElse: () => SizedBox.shrink(),
    );
  },
)
```

**Features:**
- UI rebuilds automatically
- No dialog needed
- Data flows through state naturally

**Real examples:**
- Home screen: load banners → `HomeBannersSuccess`
- Cart screen: load cart → `CartLoaded`
- Orders screen: load orders → `OrdersSuccess`

---

##### Pattern 2: Dialog-Based Success Confirmation

**When to use:**
- Operation succeeds but doesn't change current UI
- You want to confirm completion without disrupting current view
- Background/auxiliary operations (follow brand, add to favorites silently, etc.)

**Implementation — using BlocListener:**
```dart
@RoutePage()
class ProductScreen extends StatelessWidget implements AutoRouteWrapper {
  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ProductCubit>(),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductCubit, ProductState>(
      listenWhen: (previous, current) =>
          current is ProductAddToCartSuccess ||
          current is ProductFavoriteSuccess ||
          current is ProductSubmitSuccess,
      listener: (context, state) {
        state.maybeWhen(
          addToCartSuccess: (message) {
            AppDialogs.showDialogSuccess(
              context,
              message,
              onPressed: () {
                // Optional: navigate or refresh cart
              },
            );
          },
          favoriteSuccess: (isFavorite) {
            AppDialogs.showDialogSuccess(
              context,
              isFavorite
                ? 'Added to favorites'
                : 'Removed from favorites',
              onPressed: () {
                // Optional: additional logic
              },
            );
          },
          submitSuccess: (review) {
            AppDialogs.showDialogSuccess(
              context,
              'Review submitted successfully!',
              onPressed: () {
                // Optional: refresh reviews list
              },
            );
          },
          orElse: () {},
        );
      },
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Your main product content here
              // UI does not refresh when success dialog appears
            ],
          ),
        ),
      ),
    );
  }
}
```

**Features:**
- Modal dialog with success icon (Lottie success animation)
- Success message centered, proper Cairo styling
- Blue "OK" button to dismiss
- UI remains unchanged after dismissal
- Primary source: `AppDialogs.showDialogSuccess()` from `core/helpers/app_dialogs.dart`
- **Alternative (toast)**: `AppNotifications.showSuccess()` from `core/widgets/app_notifications.dart`
  is also permitted when a modal dialog would be disruptive and the operation result is
  already visible in the UI state (e.g., settings saved and form reflects new values,
  profile updated and form re-populated). Use `AppNotifications` for non-blocking
  confirmations; use `AppDialogs` when user acknowledgment before proceeding is required.

**Real examples:**
- Product added to cart (without re-rendering entire cart)
- Review submitted (without full page refresh)
- Brand followed (without brand page rebuild)

---

##### Success Pattern Decision Matrix

| Scenario | Pattern | Why |
|----------|---------|-----|
| Load products from API | Pattern 1: UI Update | New data must display on screen |
| Update user profile | Pattern 1: UI Update | Form refills with new values |
| Add item to cart | Pattern 2: Dialog | Cart updates via background; just confirm action |
| Submit product review | Pattern 2: Dialog | Review added; no immediate UI refresh needed |
| Follow/unfollow brand | Pattern 2: Dialog | Follow status updates; confirm action |
| Change password | Pattern 2: Dialog | No UI change; just confirm completion |
| Mark notification as read | Pattern 2: Dialog | Silent operation; optional confirmation |

---

#### D. Empty State Handling

**Rule: All loaded-but-empty lists MUST display a meaningful message. Never show blank screens or `SizedBox.shrink()`.**

**Implementation:**
```dart
BlocBuilder<YourCubit, YourState>(
  buildWhen: (previous, current) =>
      current is OrdersLoading ||
      current is OrdersSuccess ||
      current is OrdersError,
  builder: (context, state) {
    return state.maybeWhen(
      loading: () => Center(
        child: CircularProgressIndicator(
          color: AppColors.mainDarkBlueColor,
        ),
      ),
      success: (orders) {
        final orderList = orders.data?.orders ?? [];

        // Empty state check
        if (orderList.isEmpty) {
          return Center(
            child: Text(
              context.tr(LocaleKeys.orders_noOrdersFound),
              style: TextStyles.cairo16BlackMedium,
            ),
          );
        }

        // Render list
        return ListView.builder(
          itemCount: orderList.length,
          itemBuilder: (context, index) {
            return OrderCard(order: orderList[index]);
          },
        );
      },
      error: (message) => ErrorRetryWidget(
        message: message,
        onRetry: () {
          context.read<YourCubit>().loadOrders();
        },
      ),
      orElse: () => SizedBox.shrink(),
    );
  },
)
```

**Localization Keys Pattern:**
- `common_empty` — Generic fallback
- `cart_empty` — "Your cart is empty"
- `orders_noOrdersFound` — "No orders yet"
- `notifications_empty` — "No notifications"
- `search_noResults` — "No results found"
- `favorites_empty` — "No favorites yet"

**Requirements:**
- Message MUST be user-facing, not developer error text
- MUST be localized (use `context.tr(LocaleKeys.*)`)
- MUST use consistent typography: `TextStyles.cairo16BlackMedium` minimum
- MUST be centered for prominence

---

#### Summary: Unified Feedback Flow

Every feature screen MUST implement this feedback hierarchy:

```
┌─ Operation Starts
│
├─ Emit [action]Loading()
│  └─ Show CircularProgressIndicator (wait for result)
│
└─ Operation Completes
   │
   ├─ Emit [action]Success(data)
   │  ├─ Data changes UI? → Pattern 1: State-driven rebuild
   │  └─ Data doesn't change UI? → Pattern 2: BlocListener + Dialog
   │
   └─ Emit [action]Error(message)
      ├─ Main content failed? → Pattern 1: ErrorRetryWidget
      └─ Item operation failed? → Pattern 2: BlocListener + Dialog
```

**Non-negotiable enforcement:**
- ❌ No `SizedBox.shrink()` hiding errors
- ❌ No inline custom error UI outside patterns
- ❌ No dialogs created outside `AppDialogs` class
- ❌ No silent failures (empty data without message)
- ✅ All operations follow loading → (success or error) → feedback flow

### IX. Cubit & State Conventions

This principle documents the exact patterns used throughout Labees for defining,
emitting, and consuming Cubit states. All new feature code MUST follow these
conventions without deviation.

**One Cubit per feature (NON-NEGOTIABLE)**: Each feature MUST have exactly one
Cubit. Declaring more than one Cubit inside a single feature folder is forbidden.
When a screen or flow requires multiple async operations, they MUST be expressed
as separate concern groups within the single feature Cubit (see §VII-2). The only
permitted exception is a Cubit that is intentionally shared across multiple
features (e.g., a cart or profile Cubit surfaced through a shell route); such a
Cubit lives in the owning feature folder and is consumed by other features via
the shared `BlocProvider` in the route tree — it does not represent a second
Cubit *within* a feature.

#### 1. State File Structure

Every feature state MUST be a `@freezed` sealed union declared in
`[feature]_state.dart`. The file MUST follow this scaffold:

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part '[feature]_state.freezed.dart';

@freezed
class [Feature]State with _$[Feature]State {
  const factory [Feature]State.initial() = _Initial;

  // [Concern] states
  const factory [Feature]State.[action]Loading() = [Feature][Action]Loading;
  const factory [Feature]State.[action]Success(T data) = [Feature][Action]Success;
  const factory [Feature]State.[action]Error({required String message})
      = [Feature][Action]Error;
}
```

Rules:
- Every state class MUST declare an `initial()` factory as the first variant.
- Each async operation (network call, local DB query, etc.) MUST have exactly three
  companion variants: `[action]Loading`, `[action]Success`, `[action]Error`.
- Error variants MUST carry a human-readable `message` field (required named param).
- Success variants MUST carry the result payload as a positional or named param.
- Loading variants MAY carry an item identifier (e.g., `itemId`) when the operation
  targets a specific list item (e.g., `CartState.itemUpdating(String itemId)`).
- Generated concrete class names MUST follow `[Feature][Action][Phase]`
  (e.g., `CartItemUpdating`, `HomeBannersLoaded`).

#### 2. Multi-Concern Cubits

A single Cubit MAY manage multiple independent sub-concerns of one screen
(e.g., `HomeCubit` handles banners, search, categories, brands, and paginated
products). When doing so:

- Group state variants by concern with a comment header:
  ```dart
  // Banners states
  const factory HomeState.bannersLoading() = HomeBannersLoading;
  ...
  // Search states
  const factory HomeState.searchLoading() = HomeSearchLoading;
  ...
  ```
- Each concern group MUST contain its own loading/success/error triad.
- Use `buildWhen` / `listenWhen` in the UI to react only to the relevant concern
  variants, preventing unrelated state changes from triggering unnecessary rebuilds.

#### 3. Cubit Class Conventions

```dart
class [Feature]Cubit extends Cubit<[Feature]State> {
  final [UseCase] _useCase;

  [Feature]Cubit(this._useCase) : super(const [Feature]State.initial());

  @override
  Future<void> close() {
    // Dispose all owned controllers here
    return super.close();
  }

  Future<void> [action]() async {
    emit(const [Feature]State.[action]Loading());
    final result = await _useCase.call(/* params */);
    result.fold(
      (error) => emit([Feature]State.[action]Error(
        message: error.errorMessage ?? 'Unknown error',
      )),
      (data) => emit([Feature]State.[action]Success(data)),
    );
  }
}
```

Rules:
- The Cubit MUST be injected with use cases through its constructor.
  When the domain layer has been intentionally omitted (see Principle I), the Cubit
  MAY inject the concrete repository class directly via `get_it` and MUST include the
  comment `// Domain layer omitted: pure pass-through — no business logic required.`
  Direct repository access without this documented justification is forbidden.
- The Cubit MUST call `super([Feature]State.initial())` in its initializer.
- The Cubit MUST override `close()` and dispose every `TextEditingController`,
  `PageController`, `FocusNode`, `PagingController`, and any other owned
  resource before calling `super.close()`.
- `TextEditingController` and `FocusNode` MAY live on the Cubit when they serve
  async Cubit operations (e.g., reading user input before calling a repo method)
  and MUST be disposed in `close()`.
- `GlobalKey<FormState>` MAY live on the Cubit when it serves a form that is
  exclusively owned by that Cubit's screen. Regardless of where the key lives,
  form validation (`formKey.currentState!.validate()`) MUST be called inside the
  widget before invoking any Cubit method. The Cubit MUST assume input is already
  validated and MUST NOT call `validate()` internally.
- Shared controllers that outlive a single screen MUST be declared `static`
  (e.g., `HomeCubit.searchController`) and disposed explicitly.
- **Simple local UI state rule**: Trivial UI-only state that does not cross widget
  boundaries and has no effect on business logic or other screens MUST be managed
  with `StatefulWidget`/`setState`. Examples that MUST use `setState` and MUST NOT
  use the Cubit:
  - Password field show/hide toggle.
  - Checkbox or radio selection within a single form.
  - Accordion/expansion tile open-state.
  - Local tab index on a widget that does not affect navigation.
  The deciding criterion: if removing the state from the Cubit would require zero
  changes to any test, route, or sibling screen, it belongs in `setState`. Emitting
  a Cubit state (e.g., `PasswordVisibilityChanged`) for any such interaction is
  forbidden.
- Emit order MUST be: loading → success OR error. Never emit success and error
  from the same code path.
- Use `result.fold((error) → emit error, (data) → emit success)` from `dartz`
  consistently. Direct `try/catch` blocks around use-case calls are forbidden.
- Error values on the left side of `Either` MUST be `ApiErrorHandler` instances
  produced by `ApiErrorHandler.handle(e)`. The `apiErrorModel` field on
  `ApiErrorHandler` exposes the deserialized `ApiErrorModel` (including
  `errorMessage`) to the Cubit. Access the message in the fold via
  `error.apiErrorModel.errorMessage`. Wrapping errors in a separate `Failure`
  class before returning is forbidden.

#### 4. Providing Cubits to the Widget Tree

Cubits MUST be provided at the screen level using route wrappers or the router's
page/shell builders (for example: `GoRoute`'s `pageBuilder` or a `ShellRoute` with
`BlocProvider`). Example route-level provisioning with `go_router`:

```dart
final GoRouter router = GoRouter(
  routes: [
    GoRoute(
      path: '/feature',
      pageBuilder: (context, state) => MaterialPage(
        child: BlocProvider(
          create: (_) => getIt<[Feature]Cubit>(),
          child: FeatureScreen(),
        ),
      ),
    ),
  ],
);
```

Rules:
- `BlocProvider` MUST use `getIt<[Feature]Cubit>()` — never `[Feature]Cubit()`
  directly, to ensure DI wiring is respected.
- Cubits shared across multiple screens (e.g., `ProfileCubit`, `CartCubit`) MUST
  be provided at the nearest common ancestor in the route tree (a shell route or
  a parent widget). The providing
  `BlocProvider` is placed in the parent screen or in the root router widget,
  not re-created per child screen.
- `MultiBlocProvider` MUST be used when a screen requires more than one Cubit.

#### 5. Consuming State in Widgets

Three patterns are permitted, each with a specific purpose:

| Pattern | When to use |
|---|---|
| `BlocListener` | Side-effects only: navigation, dialogs, snackbars, Lottie feedback. MUST NOT rebuild UI. |
| `BlocBuilder` | Pure UI rebuilds based on state. MUST NOT trigger side-effects. |
| `BlocConsumer` | When a single widget needs both a listener and a builder. Use sparingly; prefer separating concerns. |

`context.read<Cubit>()` MUST be used for one-time imperative reads (calling
methods, accessing form controllers, reading sync fields). It MUST NOT be used
inside `build()` to observe state — that is the role of `BlocBuilder`.

`context.watch<Cubit>()` is FORBIDDEN; use `BlocBuilder` instead.

**Granular rebuild rule**: `BlocBuilder` and `BlocListener` MUST wrap only the
specific widget subtree that depends on the relevant states. Wrapping an entire
screen inside a single `BlocBuilder` is forbidden unless every pixel of that
screen changes with every state transition.

**Mandatory pattern-match method in builders**: Every `BlocBuilder` builder
function MUST use `state.maybeWhen(orElse: () => const SizedBox.shrink(), ...)`
to handle only the states relevant to that widget. Bare `if (state is X)`
dispatchers in the `builder` body are forbidden.

**Mandatory pattern-match method in listeners**: Every `BlocListener` listener
callback MUST use `state.whenOrNull(...)`. Bare `if (state is X)` chains in
the `listener` body are forbidden.

**Annotated example** — a brands section inside a larger screen:

```dart
// ✅ CORRECT: wraps only the brands sub-section; rebuilds only on brand states
BlocBuilder<BrandsCubit, BrandsState>(
  buildWhen: (previous, current) =>
      current is BrandsLoading ||
      current is BrandsSuccess ||
      current is BrandsError,
  builder: (context, state) {
    return state.maybeWhen(
      brandsLoading: () => SizedBox(
        height: 120.h,
        child: const Center(child: CircularProgressIndicator()),
      ),
      brandsSuccess: (brands) => BrandsListWidget(brands: brands),
      brandsError: (message) => ErrorRetryWidget(message: message),
      orElse: () => const SizedBox.shrink(),
    );
  },
)

// ✅ CORRECT: listener reacts only to specific states
BlocListener<OrderCubit, OrderState>(
  listenWhen: (previous, current) =>
      current is OrderPlacedSuccess || current is OrderPlacedError,
  listener: (context, state) {
    state.whenOrNull(
      orderPlacedSuccess: (_) => showSuccessDialog(context),
      orderPlacedError: (msg) => showErrorSnackbar(context, msg),
    );
  },
  child: OrderFormWidget(),
)
```

#### 6. `listenWhen` and `buildWhen` Filters

Every `BlocListener`, `BlocBuilder`, and `BlocConsumer` that is embedded in a
multi-concern Cubit's widget tree MUST declare explicit `listenWhen` / `buildWhen`
guards:

```dart
BlocBuilder<HomeCubit, HomeState>(
  buildWhen: (previous, current) =>
      current is HomeBannersLoading ||
      current is HomeBannersLoaded ||
      current is HomeBannersError,
  builder: (context, state) { /* ... */ },
)
```

Omitting these guards on a multi-concern Cubit is forbidden, as it causes every
state change (including unrelated concerns) to trigger rebuilds or listener calls.

#### 7. Pattern-Match Helpers

Use the Freezed-generated pattern-match methods as follows. The first two are
**mandatory**; the others are contextual.

- `state.maybeWhen(orElse: () => ..., ...)` — **MUST** be used inside every
  `BlocBuilder` `builder` function to dispatch UI based on state. The `orElse`
  clause MUST return a no-op widget (e.g., `const SizedBox.shrink()`) when none
  of the handled variants match. Bare `if (state is X)` chains in `builder` are
  forbidden.
- `state.whenOrNull(...)` — **MUST** be used inside every `BlocListener`
  `listener` callback to trigger side-effects for specific states. Bare
  `if (state is X)` chains in `listener` are forbidden.
- `state is [ConcreteState]` — permitted **only** in `buildWhen` / `listenWhen`
  predicates and for boolean derivations outside the builder body (e.g.,
  `final isLoading = state is CartLoading;`). MUST NOT be used as the primary
  dispatch mechanism inside `builder` or `listener` bodies.
- `state.when(...)` (exhaustive) — use only when ALL variants of a sealed union
  must render a distinct widget and leaving any variant unhandled would be a
  logic error. Rarely needed; prefer `maybeWhen` to avoid breaking builds when
  new state variants are added.
- Do NOT use raw `runtimeType` comparisons. Freezed concrete-class checks (`is`)
  are the only permitted type-check approach.

### X. Core Infrastructure Reuse

The `lib/core/` directory is the single source of truth for shared infrastructure.
All feature code MUST consume existing core files rather than re-implementing the
same capability inline or in a feature folder.

- **Asset paths**: Image, Lottie, and font asset path strings MUST be referenced
  via the constants declared in `core/helpers/constants.dart` (or a dedicated
  `AppImages` / `AppAssets` class within that file). Hard-coded string literals like
  `'assets/images/logo.png'` directly in widget files are forbidden.
- **Validation patterns**: All form validation and string-matching logic MUST use
  the `RegExp` patterns from `core/helpers/app_regex.dart`. Declaring a new inline
  `RegExp` in a feature file when an equivalent pattern already exists in
  `app_regex.dart` is forbidden.
- **Local storage**: All `SharedPreferences` reads and writes MUST go through
  `core/helpers/shared_pref_helper.dart`. Direct `SharedPreferences.getInstance()`
  calls outside that helper are forbidden.
- **HTTP client**: All network calls MUST use the `Dio` instance provided by
  `core/network/dio_client.dart`. Constructing a new `Dio` instance anywhere outside
  `DioClient` is forbidden.
  - `DioClient` is a **static singleton** with a private constructor. It MUST NOT be
    converted to an instance class or registered in `get_it`.
  - `DioClient.getDio()` takes no parameters. The 401 redirect resolves the router via
    `GetIt.instance<GoRouter>()` inside the interceptor at fire time.
  - `setupGetIt()` MUST capture the shared `Dio` instance once at the top:
    `Dio dio = DioClient.getDio();` and pass `dio` to every service registration.
- **Retrofit services**: Every `@RestApi` service MUST declare its base URL in the
  annotation: `@RestApi(baseUrl: ApiConstants.baseUrl)`. The `{String baseUrl}`
  factory parameter is kept only to allow per-call overrides (e.g. a separate upload
  host); it MUST NOT be passed in `setupGetIt()` registrations.
  ```dart
  // ✅ correct
  @RestApi(baseUrl: ApiConstants.baseUrl)
  abstract class FeatureApiService {
    factory FeatureApiService(Dio dio, {String baseUrl}) = _FeatureApiService;
  }
  // in setupGetIt():
  getIt.registerLazySingleton<FeatureApiService>(() => FeatureApiService(dio));
  ```
- **Core widget components**: The shared widgets in `core/widgets/` MUST be used
  as the first choice for UI composition across all feature screens:
  - `AppTextFormField` (`core/widgets/app_text_form_field.dart`) MUST be used for
    every text form field. Feature-specific text field wrappers that reproduce its
    styling or behaviour are forbidden. If a required parameter is absent (e.g.,
    `keyboardType`, `label`, `textInputAction`) it MUST be added to
    `AppTextFormField`; a parallel feature widget MUST NOT be created instead.
  - `AppTextButton` (`core/widgets/app_text_button.dart`) MUST be used for all
    primary CTA and text buttons. Feature-specific button widgets that duplicate
    its layout or animation are forbidden. Missing capabilities (e.g., loading
    spinner state, icon prefix) MUST be added to `AppTextButton`.
  The same upgrade-not-duplicate policy applies to any other widget in
  `core/widgets/`: extend the existing class rather than creating a parallel
  feature-scoped copy.
- **Screen-level widget decomposition**: When decomposing a screen into smaller
  widgets, apply these rules in order:
  1. **Inline (do not extract)**: Simple text, single-style labels, `TextButton`
     links with one style, and direct usages of `AppTextButton` /
     `AppTextFormField` MUST remain inline in the screen’s `build` method.
     No extraction is needed when an element has no state, no logic, and no
     mixed rendering.
  2. **Extract as a form widget**: Two or more related input fields that share a
     form key, a set of `TextEditingController`s, or cross-field validation logic
     MUST be grouped into a named feature widget (e.g. `LoginFormFields`).
     Controllers and validators are passed as constructor parameters; the form
     key is owned by the Cubit (or the screen when domain layer is present).
  3. **Extract as a text composition widget**: An element that requires
     `RichText` / `TextSpan`, multiple concurrent text styles, or a mix of
     static and interactive (tappable) text segments MUST be extracted into a
     named feature widget (e.g. `CreateAccountText`). Rendering complexity of
     this kind harms readability when inlined in the parent `build` method.
  4. **Public naming, correct location**: Every extracted feature widget MUST be
     a public named class (e.g. `LoginFormFields`, `CreateAccountText`) placed
     in `lib/features/<feature>/presentation/widgets/`. Private `_` helper
     classes appended to the screen file are **forbidden** for this purpose;
     the `widgets/` sub-folder is the canonical location.
  5. **Core widgets are never wrapped**: `AppTextButton` and `AppTextFormField`
     MUST always be used directly via constructor parameters. Creating a wrapper
     or sub-class that delegates to a core widget (e.g. `AuthTextField`,
     `LoginButton`) is forbidden; missing parameters MUST be added to the core
     widget instead (see “Core widget components” above).
- **Promote reusable widgets to core**: Any widget initially created in a feature
  folder (`features/[feature]/presentation/widgets/`) that is subsequently needed
  by a second feature or screen MUST be moved to `core/widgets/` before the second
  usage is added. A widget that is reusable by design (e.g., a generic labelled
  field, a standard dialog, a shared card layout) MUST be placed in `core/widgets/`
  from the outset rather than in a feature folder. Feature widgets that satisfy
  the screen-decomposition criteria above MUST reside in
  `lib/features/<feature>/presentation/widgets/` until they are needed elsewhere,
  at which point they MUST be promoted to `core/widgets/`.
- **Ask before alternatives**: If a task requires behaviour that overlaps with an
  existing core file but the existing implementation does not fully satisfy the need,
  the developer or agent MUST raise the question with the project maintainer
  **before** creating an alternative implementation. Silent duplication is forbidden.

## Technology Stack & Tooling

| Concern            | Chosen Solution                              |
|--------------------|----------------------------------------------|
| Language           | Dart 3 (sound null safety, `sdk: ^3.8.1`)    |
| Framework          | Flutter (iOS, Android, Web targets)          |
| State management   | `flutter_bloc` — Cubits only (no full Blocs) |
| Dependency injection | `get_it` — all wiring in `lib/core/di/`    |
| Navigation         | `go_router` — declarative, Navigator 2.0-based routing; prefer centralised route
                      definitions and shell routes where appropriate |
| Networking         | `retrofit` + `dio` + `pretty_dio_logger`     |
| Serialisation      | `freezed` (Cubit states) + `json_serializable` (data models) |
| Localisation       | `easy_localization` (ar, en)                 |
| Responsive UI      | `flutter_screenutil`                         |
| Local storage      | `shared_preferences` (non-sensitive), `flutter_secure_storage` (tokens/credentials) |
| Error handling     | `dartz` `Either<ApiErrorHandler, T>` — left side is `ApiErrorHandler` instance produced by `ApiErrorHandler.handle(e)` |
| Code generation    | `build_runner` (single source of truth)      |
| Linting            | `flutter_lints` + `analysis_options.yaml`    |
| Testing            | `flutter_test`, `bloc_test`, `mockito`       |

## Project Bootstrap (Foundation Gate)

No feature code MAY be written until every item in this gate is complete and
committed. This section is the mandatory starting point for any new project
that adopts this constitution.

### 1. Mandatory Directory Skeleton

Create this structure before writing any feature. Every listed file MUST exist
(at minimum as a valid stub) so that Dart analysis and code generation resolve
without errors.

```
lib/
│
├── core/
│   │
│   ├── di/
│   │   └── dependency_injection.dart         # GetIt sl + configureDependencies()
│   │
│   ├── helpers/
│   │   ├── constants.dart         # app-wide constants, AppImages/AppAssets paths, AND all enums
│   │   ├── shared_pref_helper.dart
│   │   ├── extensions.dart
│   │   ├── app_regex.dart
│   │   ├── app_dialogs.dart
│   │   ├── app_dialogs.dart
│   │
│   ├── localization/
│   │   ├── app_languages.dart
│   │
│   ├── network/
│   │   ├── api_constants.dart     # baseUrl per flavour, shared endpoints
│   │   ├── dio_client.dart        # Dio instance with timeouts + interceptors
│   │   ├── api_error_handler.dart # ApiErrorHandler class — maps DioException to ApiErrorModel
│   │   ├── api_error_model.dart   # @JsonSerializable error envelope
│   │
│   ├── themes/
│   │   ├── app_colors.dart        # brand colour palette as const values
│   │   ├── font_helper.dart
│   │   └── app_text_styles.dart   # Cairo/Changa/Tajawal TextStyle constants
│   │
│   ├── routing/
│   │
│   ├── screens/                   # shared full-screen widgets (e.g. error page)
│   └── widgets/                   # shared reusable UI components
│
assets/
├── fonts/
│   ├── Cairo/
│   ├── Changa/
│   └── Tajawal/
├── images/
├── langs/
│   ├── ar.json                    # Arabic strings (minimum: {})
│   └── en.json                    # English strings (minimum: {})
└── lottie/
    ├── success.json
    └── failed.json

test/                              # mirrors lib/ — one test file per source file
```

### 2. Feature Folder Structure

Every feature MUST follow this three-layer layout exactly. Replace
`[feature]` and `[use_case]` with snake_case names.

**Domain layer decision rule** (enforced at code review):

| Condition | Domain layer |
|---|---|
| Feature has business logic, validation, or data transformation | REQUIRED |
| Use case is a pure pass-through (repo result forwarded unchanged) | MUST omit |
| Feature repo is shared by multiple Cubits or screens | REQUIRED |
| Feature requires a test-double (mock repo) in unit tests | REQUIRED |

**Domain layer decision rule** (enforced at code review):

| Condition | Domain layer |
|---|---|
| Feature has business logic, validation, or data transformation | REQUIRED |
| Use case is a pure pass-through (repo result forwarded unchanged) | MUST omit |
| Feature repo is shared by multiple Cubits or screens | REQUIRED |
| Feature requires a test-double (mock repo) in unit tests | REQUIRED |

```
lib/features/[feature]/
│
├── data/
│   ├── apis/
│   │   ├── [feature]_api.dart           # endpoint path constants (base path, route segments)
│   │   ├── [feature]_api_service.dart   # @RestApi(baseUrl: ApiConstants.baseUrl) Retrofit abstract service class
│   │   └── [feature]_api_service.g.dart # generated — never edit
│   ├── models/
│   │   ├── [feature]_model.dart         # @JsonSerializable response model; fields MUST use
│   │   │                                #   proper types (enum, DateTime, bool — see Principle V)
│   │   └── [feature]_model.g.dart       # generated — never edit
│   └── repos/
│       └── [feature]_repo_impl.dart     # implements domain repo interface
│                                        # (or standalone repo when domain layer is omitted)
│
├── domain/                              # OPTIONAL — omit only when all conditions in
│   │                                    # "Domain layer decision rule" above are met
│   ├── repos/
│   │   └── [feature]_repo.dart          # abstract repo interface; all methods return Either<ApiErrorHandler, T>
│   └── usecases/
│       └── [use_case]_usecase.dart      # single-operation; returns Either<ApiErrorHandler, T>
│
└── presentation/
    ├── cubits/
    │   ├── [feature]_cubit.dart         # Cubit logic
    │   ├── [feature]_state.dart         # @freezed state definition
    │   ├── [feature]_state.freezed.dart # generated — never edit
    ├── screens/
    │   └── [feature]_screen.dart        # top-level routable screen widget
    └── widgets/
        └── [feature]_widget.dart        # screen-specific sub-widgets
```

**Dependency rule (enforced at code review):**
`presentation` imports only `domain` (or the concrete repo when domain layer is omitted).
`data` imports only `domain` (implements its interfaces) or stands alone when domain is omitted.
`domain` imports nothing outside `core/helpers/`.

### 3. Core Infrastructure Files — Minimum Viable Content

Each file below MUST be implemented (not just stubbed) before feature work starts:

| File | Minimum Content |
|------|-----------------|
| `core/helpers/constants.dart` | App-wide `const` values (timeouts, pagination sizes, asset path strings via `AppImages`/`AppAssets` class) AND all application enums (shared and feature-scoped). No separate `app_enums.dart` file. |
| `core/helpers/shared_pref_helper.dart` | `SharedPreferences` read/write helpers |
| `core/helpers/extensions.dart` | Dart extension methods used across the app |
| `core/helpers/app_regex.dart` | Common `RegExp` patterns (email, phone, password, etc.) |
| `core/localization/app_languages.dart` | `AppLanguages` constants (`en`, `ar`) and locale helpers |
| `core/network/api_constants.dart` | `devBaseUrl`, `prodBaseUrl`, shared endpoint path strings |
| `core/network/dio_client.dart` | `Dio` with `BaseOptions` (≤ 10 s connect, ≤ 15 s receive), `PrettyDioLogger`, auth interceptor placeholder |
| `core/network/api_error_handler.dart` | `ApiErrorHandler` class — catches `DioException` and exposes an `ApiErrorModel` via `apiErrorModel` field |
| `core/network/api_error_model.dart` | `@JsonSerializable` class wrapping server error envelope fields |
| `core/di/dependency_injection.dart` | `GetIt sl = GetIt.instance;` + `Future<void> configureDependencies()` registering Dio at minimum |
| `core/routing/app_router.dart` | Central `GoRouter` setup (e.g., `app_router.dart`) created during bootstrap; provide a centralised routes registry or per-feature extension points (supports shell routes, redirection, and deep links). |
| `core/themes/app_colors.dart` | Brand colour palette as `const` values |
| `core/themes/app_text_styles.dart` | Cairo/Changa/Tajawal `TextStyle` constants |
| `core/themes/app_theme.dart` | `ThemeData light()` consuming `app_colors` + `app_text_styles` |
| `assets/langs/ar.json` | At minimum `{}` — populated per-feature |
| `assets/langs/en.json` | At minimum `{}` — populated per-feature |

### 4. Code Generation Commands

Run generators in this order. All MUST complete without errors before feature
work begins, and MUST be re-run whenever annotated source files change.

#### Retrofit Service Convention

- **Always** annotate with `@RestApi(baseUrl: ApiConstants.baseUrl)` — the base URL is set in the annotation, not passed at the call site.
- Keep `{String baseUrl}` in the factory constructor only when the service needs a non-standard base URL (e.g., a separate upload endpoint).
- **Never** pass `baseUrl:` when registering services in `setupGetIt()` — just `ServiceClass(dio)`.

```dart
// ✅ correct
@RestApi(baseUrl: ApiConstants.baseUrl)
abstract class FeatureApiService {
  factory FeatureApiService(Dio dio, {String baseUrl}) = _FeatureApiService;
}

// in DI:
getIt.registerLazySingleton<FeatureApiService>(() => FeatureApiService(dio));
```

#### Retrofit · Freezed · json_serializable · go_router

Generates `*.g.dart`, `*.freezed.dart`, and routing-related artifacts (if using
router codegen). If you adopt `go_router` codegen plugins, include those outputs in
the generation step; otherwise the step still produces the serializer and freezed
artifacts.

```sh
dart run build_runner build -d
```

> The `-d` flag deletes conflicting outputs automatically.
> Run after every change to `@RestApi`, `@freezed`, `@JsonSerializable`,
> or router configuration annotations (e.g., go_router codegen) annotated files.

#### Easy Localization — string keys

Generates `locale_keys.g.dart` (typed key constants used throughout the app).

```sh
dart run easy_localization:generate \
  -f keys \
  -o locale_keys.g.dart \
  -S ./assets/langs \
  -O ./lib/core/localization
```

#### Easy Localization — asset loader

Generates `codegen_loader.g.dart` (compile-time asset loader).

```sh
dart run easy_localization:generate \
  -S ./assets/langs \
  -O ./lib/core/localization
```

> Re-run both Easy Localization commands whenever `ar.json` or `en.json` are
> modified. Commit all generated files alongside their source changes.

### 5. Bootstrap Validation

Run these commands in order after completing steps 1–4. All MUST pass before
feature work begins:

```sh
# Resolve packages
flutter pub get

# Generate all code artifacts
dart run build_runner build -d
dart run easy_localization:generate -f keys -o locale_keys.g.dart -S ./assets/langs -O ./lib/core/localization
dart run easy_localization:generate -S ./assets/langs -O ./lib/core/localization

# Verify no analysis errors
flutter analyze

# Verify tests compile and pass on an empty suite
flutter test
```

A bootstrap is considered **complete** when all commands exit with code 0.

---

## Development Workflow

- Every feature branch MUST be created from the main branch and named
  `feature-name` (e.g., `cart-coupon`).
- A feature MUST have a spec (`spec.md`), a plan (`plan.md`), and tasks (`tasks.md`)
  in `.specify/specs/###-feature-name/` before implementation begins.
- The Constitution Check gate in `plan.md` MUST be signed off before Phase 1 design.
- **All seven constitution principles MUST be verified in every code-review checklist.
- `build_runner` MUST be run and generated files committed alongside hand-written
  changes in the same PR.
- Breaking changes to a public `core/` API MUST be documented in `CHANGELOG.md` and
  increment the app version according to semantic versioning.

## Governance

This constitution supersedes all other coding conventions and informal agreements
for the Labees project.

- **Amendments**: Any principle change MUST be proposed as a PR against this file,
  reviewed by at least one additional contributor, and accompanied by a migration
  plan for existing code.
- **Versioning policy**: `MAJOR` — removes or redefines a principle; `MINOR` — adds a
  principle or materially expands guidance; `PATCH` — clarification or wording fix.
- **Compliance review**: Principle adherence MUST be checked at every PR review using
  the checklist in `.specify/templates/checklist-template.md`.
- **Exceptions**: Any intentional deviation from a principle MUST be documented with
  an inline comment citing the reason and a follow-up issue reference.

**Version**: 2.0.0 | **Ratified**: 2026-02-28 | **Last Amended**: 2026-06-25
