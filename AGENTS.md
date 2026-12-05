# pey_app — Architecture & Conventions

This document defines the rules, patterns, and structure for this project.
Any AI assistant (Claude, Codex, OpenCode, Copilot, etc.) must follow these rules strictly.

---

## Stack

- **Framework**: Flutter
- **Language**: Dart
- **State management**: Provider (`ChangeNotifier`)
- **Dependency injection**: GetIt (`get_it`)
- **HTTP client**: Dio (single instance via `registerLazySingleton`)
- **UI preview**: DevicePreview (enabled in debug/profile, disabled in release)

---

## Architecture: Clean Architecture + MVVM

### Layer structure per feature

```
features/<feature>/
  data/
    datasources/        # abstract + impl (separate files)
    dtos/               # request and response DTOs
    repositories/       # repository implementations
  di/
    <feature>_injection.dart
  domain/
    entities/           # pure Dart classes, no dependencies
    repositories/       # abstract interfaces
    usecases/           # one use case per file
  presentation/
    components/         # StatefulWidget form/UI pieces
    pages/              # StatelessWidget, one per route
    viewmodels/         # ChangeNotifier + status enum
```

### Dependency rule (strictly enforced)

Dependencies only point **inward**. Outer layers know about inner layers, never the reverse.

```
presentation  →  domain  ←  data
                   ↑
                  core
```

- `domain` has zero external imports (no Flutter, no Dio, no packages)
- `data` imports from `domain` only
- `presentation` imports from `domain` only — never from `data`
- `di` is the composition root — it is the only place allowed to import all layers

---

## SOLID

| Principle | Application |
|---|---|
| **S** — SRP | One responsibility per class. Validators in `core/utils/`. Abstract and impl in separate files. |
| **O** — OCP | Datasources and repositories are abstract. Extend via new impl, never modifying the interface. |
| **L** — LSP | Every impl (`AuthRepositoryImpl`, `AuthRemoteDatasourceImpl`) is fully substitutable for its interface. |
| **I** — ISP | Interfaces are small and feature-specific. Never merge unrelated operations in one abstract class. |
| **D** — DIP | ViewModels depend on use cases (abstractions). Use cases depend on repository interfaces. GetIt wires concrete implementations. |

---

## One class per file

**Strictly one public class per file** across all layers.

The only accepted exception:

> `StatefulWidget` and its `_State` class may coexist in the same file **only in `presentation/components/`**.
> The `_State` is private, inseparable from its widget, and has no independent existence.
> This is a Flutter framework constraint, not a design choice.
> All other layers (domain, data, viewmodels, pages) must have exactly one class per file — no exceptions.

---

## Naming conventions

| Type | Convention | Example |
|---|---|---|
| Entity | `<Name>Entity` | `UserEntity` |
| DTO request | `<Action>RequestDto` | `LoginRequestDto` |
| DTO response | `<Name>ResponseDto` | `UserResponseDto` |
| Datasource abstract | `<Name>RemoteDatasource` | `AuthRemoteDatasource` |
| Datasource impl | `<Name>RemoteDatasourceImpl` | `AuthRemoteDatasourceImpl` |
| Repository abstract | `<Name>Repository` | `AuthRepository` |
| Repository impl | `<Name>RepositoryImpl` | `AuthRepositoryImpl` |
| Use case | `<Action>UseCase` | `LoginUseCase` |
| ViewModel | `<Name>ViewModel` | `AuthViewModel` |
| Status enum | `<Name>Status` | `AuthStatus` |
| Page | `<Name>Page` | `LoginPage` |
| Component | `<Name>Form` / `<Name>Card` | `LoginForm` |
| Shared widget | `App<Name>` | `AppButton`, `AppTextField` |
| DI file | `<feature>_injection.dart` | `auth_injection.dart` |

---

## DTO pattern

DTOs live in `data/dtos/` and never extend domain entities.

```dart
// response DTO → converts to entity via toEntity()
class UserResponseDto {
  factory UserResponseDto.fromJson(Map<String, dynamic> json) => ...
  UserEntity toEntity() => UserEntity(...)
}

// request DTO → serializes to JSON via toJson()
class LoginRequestDto {
  Map<String, dynamic> toJson() => ...
}
```

The repository impl calls `dto.toEntity()` to cross from data to domain.
Domain entities never know about JSON.

---

## Dependency injection

Each feature owns its DI registration in `features/<feature>/di/<feature>_injection.dart`.
The main container (`core/di/injection_container.dart`) only registers core infrastructure and delegates to each feature.

```dart
// injection_container.dart
void setupDependencies() {
  sl.registerLazySingleton<Dio>(() => DioClient.instance); // core
  setupAuthDependencies(sl);   // feature
  setupPaymentsDependencies(sl); // next feature
}
```

Registration rules:
- Infrastructure (Dio, HTTP client): `registerLazySingleton` — one instance forever
- Repositories, datasources, use cases: `registerLazySingleton`
- ViewModels: `registerFactory` — new instance per request

---

## HTTP client

`DioClient` has a private constructor (`DioClient._()`) — it cannot be instantiated directly.
Access only via `DioClient.instance`. GetIt ensures a single instance via `registerLazySingleton`.

```dart
class DioClient {
  DioClient._(); // prevents external instantiation
  static Dio get instance { ... }
}
```

---

## State management (MVVM)

- **Model**: entities and DTOs
- **ViewModel**: `ChangeNotifier` in `presentation/viewmodels/` — manages UI state, calls use cases
- **View**: pages and components — observes ViewModel, never contains business logic

ViewModel never imports from `data/`. Pages and components never import from `data/` or `domain/` directly — only from `viewmodels/`.

---

## Validators

All form validation logic lives in `core/utils/validators.dart` as static methods.
Never inline validators inside widget files.

```dart
validator: Validators.email,
validator: Validators.password,
```

---

## Shared widgets

Reusable widgets that cross feature boundaries live in `core/shared/widgets/`.
Prefixed with `App` — `AppButton`, `AppTextField`, etc.
Feature-specific components stay inside the feature's `presentation/components/`.

---

## Tests

### Rules

- **Never test through `App()`** — it requires GetIt initialized and DevicePreview, making tests fragile and slow.
- **Test the specific widget** with its dependencies injected directly as fakes.
- **Never use real Dio or real repositories** in widget tests — always use fake implementations.
- **GetIt must not be called in tests** — bypass it entirely by injecting dependencies via `ChangeNotifierProvider.value`.

### Pattern for widget tests

1. Create a `_Fake<Name>Repository` in the test file implementing the domain repository interface.
2. Build the ViewModel directly with real use cases + fake repository.
3. Wrap the widget under test with `ChangeNotifierProvider.value` + `MaterialApp`.

```dart
class _FakeAuthRepository implements AuthRepository {
  @override
  Future<UserEntity> login({required String email, required String password}) async {
    return const UserEntity(id: '1', email: 'test@test.com', name: 'Test');
  }
  // ...
}

AuthViewModel _buildViewModel() {
  final repo = _FakeAuthRepository();
  return AuthViewModel(
    loginUseCase: LoginUseCase(repo),
    registerUseCase: RegisterUseCase(repo),
  );
}

Widget _buildTestApp(Widget child, AuthViewModel vm) {
  return ChangeNotifierProvider.value(
    value: vm,
    child: MaterialApp(home: child),
  );
}

testWidgets('LoginPage renders fields', (tester) async {
  await tester.pumpWidget(_buildTestApp(const LoginPage(), _buildViewModel()));
  expect(find.text('Correo'), findsOneWidget);
});
```

### What to test per layer

| Layer | What to test |
|---|---|
| `domain/usecases` | Unit test: correct output given fake repository responses |
| `data/dtos` | Unit test: `fromJson` / `toJson` / `toEntity()` |
| `data/repositories` | Unit test: delegates to datasource and maps DTO to entity |
| `presentation/viewmodels` | Unit test: status transitions (idle → loading → authenticated/error) |
| `presentation/pages` | Widget test: renders correctly, shows validation errors |

---

## Adding a new feature checklist

1. Create `lib/features/<feature>/` with `data/`, `domain/`, `presentation/`, `di/`
2. Define entity in `domain/entities/`
3. Define repository interface in `domain/repositories/`
4. Define use cases in `domain/usecases/` — one file each
5. Create request/response DTOs in `data/dtos/`
6. Implement datasource abstract + impl in `data/datasources/` — separate files
7. Implement repository in `data/repositories/`
8. Create ViewModel in `presentation/viewmodels/`
9. Create status enum in its own file `presentation/viewmodels/<feature>_status.dart`
10. Create pages (`StatelessWidget`) in `presentation/pages/`
11. Create form/UI components (`StatefulWidget` allowed) in `presentation/components/`
12. Register all dependencies in `features/<feature>/di/<feature>_injection.dart`
13. Call `setup<Feature>Dependencies(sl)` from `core/di/injection_container.dart`
14. Add route in `core/router/app_router.dart`
