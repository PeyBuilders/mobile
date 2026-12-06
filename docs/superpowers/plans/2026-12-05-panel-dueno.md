# Panel del dueño — Plan de implementación

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** App Flutter del dueño de la máquina expendedora CoDi: pantallas Hoy, Ventas e Inventario con alertas, actualizadas cada 5 s, contra el API real o contra datos falsos.

**Architecture:** Tres funciones nuevas (`sales`, `inventory`, `dashboard`) con Clean Architecture + MVVM de `AGENTS.md`. Cada una tiene un datasource remoto y uno falso con la misma interfaz; `AppConfig.useFakeData` decide en el DI. La sesión usa cookies (gestor persistente en móvil, navegador en web) y un interceptor que renueva el token ante un 401.

**Tech Stack:** Flutter/Dart 3.14, Provider, GetIt, Dio 5, `dio_cookie_manager` + `cookie_jar` + `path_provider`, `intl`, `fake_async` (dev).

**Spec:** `docs/superpowers/specs/2026-12-05-panel-dueno-design.md`

## Global Constraints

- Todas las reglas de `AGENTS.md`: una clase pública por archivo (excepción: `StatefulWidget` + `_State` en `presentation/components/`), nombres `XEntity`/`XResponseDto`/`XRemoteDatasource(Impl)`/`XRepository(Impl)`/`XUseCase`/`XViewModel`/`XStatus`/`XPage`/`XCard`, `presentation` nunca importa `data`, validadores en `core/utils/validators.dart`.
- Import de UI: `package:material_ui/material_ui.dart` (como el código existente).
- GetIt: infraestructura, datasources, repos y casos de uso `registerLazySingleton`; ViewModels `registerFactory`.
- Pruebas: nunca `App()`, nunca GetIt, nunca Dio real contra red; repos falsos `_FakeXRepository`, `ChangeNotifierProvider.value`.
- Rutas relativas a la base `<API_URL>` que ya termina en `/api`: `/dashboard/today`, `/sales?date=YYYY-MM-DD`, `/sales/{id}`, `POST /sales/{id}/resolve`, `/lanes`, `PATCH /lanes/{id}/stock` `{ "stock": n }`, `PATCH /lanes/{id}` `{ "productName", "price" }`, `/auth/refresh`, `/auth/me`.
- Montos `double` en pesos; fechas ISO-8601 con zona → `DateTime` local.
- Consulta cada **5 s** solo con la pantalla visible; un fallo conserva los últimos datos.
- La app nunca deduce estados ni alertas: muestra lo que manda el backend.
- Textos de UI en español (México); moneda `es_MX` (`$345.00`).
- CI debe pasar: `flutter analyze`, `flutter test`, `flutter build apk --release`; además `flutter build web`.
- Commits en la rama `feature/panel-dueno`. Trailer de coautor: según la regla del equipo (pendiente de confirmar; sin trailer hasta entonces).

## Review Focus

1. El token vence a los 15 min con la app abierta: la consulta renueva y reintenta sin que el usuario lo note; si la renovación falla, va al login (no se congela). → Tarea 2.
2. Sin red durante la consulta: la pantalla conserva los datos y muestra "Sin conexión, mostrando datos de hh:mm". → Tarea 8.
3. Una petición tarda más de 5 s: no se lanza otra encima. → Tarea 7.
4. El backend manda un `status` o `type` de alerta que la app no conoce: no truena, se muestra como "Desconocido". → Tareas 4 y 6.
5. Recargar con texto, negativo o mayor a la capacidad, o precio con coma (`12,50`): se rechaza con mensaje o se acepta la coma. → Tarea 10.

---

### Task 1: Configuración y DTO de usuario

**Files:**
- Create: `lib/core/config/app_config.dart`
- Modify: `lib/core/network/dio_client.dart`, `lib/features/auth/data/dtos/user_response_dto.dart`
- Test: `test/core/config/app_config_test.dart`, `test/features/auth/data/dtos/user_response_dto_test.dart`

**Interfaces:**
- Produces: `AppConfig.apiUrl` (`String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080/api')`), `AppConfig.useFakeData` (`bool.fromEnvironment('USE_FAKE_DATA', defaultValue: true)`), `AppConfig.pollInterval = Duration(seconds: 5)`.

- [ ] **Step 1: Pruebas que fallan**

```dart
test('fromJson acepta id numérico', () {
  final dto = UserResponseDto.fromJson({'id': 7, 'email': 'a@b.mx', 'name': 'Ana', 'createdAt': '2026-12-05T10:00:00'});
  expect(dto.toEntity().id, '7');
});
test('pollInterval es 5 s', () => expect(AppConfig.pollInterval, const Duration(seconds: 5)));
```
- [ ] **Step 2:** `flutter test test/core test/features/auth/data` → FAIL (`type 'int' is not a subtype of 'String'`, `AppConfig` no existe).
- [ ] **Step 3:** Crear `AppConfig` (constantes estáticas) y en `UserResponseDto.fromJson` usar `json['id'].toString()`. `DioClient` usa `AppConfig.apiUrl` como `baseUrl`.
- [ ] **Step 4:** Mismas pruebas → PASS; `flutter analyze` sin problemas.
- [ ] **Step 5:** Commit `feat: configuración por dart-define y id numérico de usuario`.

### Task 2: Sesión por cookies y renovación del token

**Files:**
- Create: `lib/core/network/session_cookies.dart` (export condicional), `lib/core/network/session_cookies_io.dart`, `lib/core/network/session_cookies_web.dart`, `lib/core/network/auth_refresh_interceptor.dart`, `lib/core/router/navigation_service.dart`
- Modify: `lib/core/network/dio_client.dart`, `lib/core/di/injection_container.dart`, `lib/main.dart`, `pubspec.yaml`
- Test: `test/core/network/auth_refresh_interceptor_test.dart`

**Interfaces:**
- Produces: `Future<void> configureSessionCookies(Dio dio)` (io: `PersistCookieJar` en `getApplicationSupportDirectory()/cookies` + `CookieManager`; web: `dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true)`), elegido con `export 'session_cookies_io.dart' if (dart.library.js_interop) 'session_cookies_web.dart';`.
- Produces: `AuthRefreshInterceptor(Dio dio, {required void Function() onSessionExpired})`.
- Produces: `NavigationService.navigatorKey` (`GlobalKey<NavigatorState>`) y `NavigationService.goToLogin()`.
- `setupDependencies()` pasa a `Future<void>`; `main` la espera antes de `runApp`.

- [ ] **Step 1: Pruebas que fallan** (Dio con un `HttpClientAdapter` falso que responde según la ruta)

```dart
test('401 → refresh → reintenta y devuelve 200', ...);          // /lanes 401, /auth/refresh 200, /lanes 200 → respuesta 200, refresh llamado 1 vez
test('refresh falla → onSessionExpired y propaga el error', ...); // /auth/refresh 401 → callback llamado 1 vez, DioException
test('401 en /auth/login no intenta refresh', ...);              // refresh llamado 0 veces
test('dos 401 simultáneos hacen un solo refresh', ...);           // refresh llamado 1 vez
```
- [ ] **Step 2:** `flutter test test/core/network` → FAIL.
- [ ] **Step 3:** Implementar el interceptor (`QueuedInterceptor`, `onError`): ignora rutas que empiezan con `/auth/`; marca la petición reintentada en `extra['retried']` para no repetir. Agregar `dio_cookie_manager`, `cookie_jar`, `path_provider` a `pubspec.yaml`.
- [ ] **Step 4:** Pruebas → PASS; `flutter build web` compila (verifica el export condicional).
- [ ] **Step 5:** Commit `feat: sesión con cookies y renovación automática del token`.

### Task 3: Validar sesión al abrir y navegar a Hoy

**Files:**
- Create: `lib/features/auth/domain/usecases/get_current_user_usecase.dart`, `lib/features/auth/presentation/pages/session_gate_page.dart`
- Modify: `auth_repository.dart`, `auth_repository_impl.dart`, `auth_remote_datasource.dart(_impl).dart` (`GET /auth/me`), `auth_status.dart` (+`unauthenticated`), `auth_view_model.dart`, `auth_injection.dart`, `login_form.dart`, `core/router/app_router.dart`, `app.dart`, `test/widget_test.dart` (fake implementa `getCurrentUser`)
- Test: `test/features/auth/presentation/viewmodels/auth_view_model_test.dart`

**Interfaces:**
- Produces: `AuthRepository.getCurrentUser() → Future<UserEntity?>` (null si 401), `GetCurrentUserUseCase`, `AuthViewModel.checkSession() → Future<void>`, `AuthViewModel.logout()` ahora llama a `/auth/logout`.
- Produces rutas: `AppRouter.gate = '/'` (inicial), `AppRouter.home = '/home'` (la página llega en la Tarea 11; hasta entonces un `Placeholder`).

- [ ] **Step 1: Pruebas que fallan**

```dart
test('checkSession con usuario → authenticated', ...);
test('checkSession sin usuario → unauthenticated', ...);
test('checkSession con error de red → unauthenticated', ...);
```
- [ ] **Step 2:** `flutter test test/features/auth` → FAIL.
- [ ] **Step 3:** Implementar. `SessionGatePage` llama `checkSession` una vez y hace `pushReplacementNamed` a `home` o `login`. `LoginForm` navega a `home` con `pushNamedAndRemoveUntil` al quedar `authenticated`. `MaterialApp` usa `NavigationService.navigatorKey`. En modo falso el datasource de auth también es falso (`AuthFakeDatasourceImpl`, acepta cualquier correo válido) para que la app arranque sin backend.
- [ ] **Step 4:** `flutter test` completo → PASS.
- [ ] **Step 5:** Commit `feat: validar sesión al abrir la app`.

### Task 4: Simulador de la máquina (datos falsos)

**Files:**
- Create: `lib/core/fake/fake_machine_store.dart`
- Test: `test/core/fake/fake_machine_store_test.dart`

**Interfaces:**
- Produces: `FakeMachineStore({Random? random, DateTime Function()? now})` con estado en memoria y métodos que devuelven **JSON** (`Map<String, dynamic>` / `List`) en el formato exacto del contrato, para que los datasources falsos pasen por los mismos DTOs:
  `Map<String, dynamic> todaySummary()`, `List<Map<String, dynamic>> sales(DateTime date)`, `Map<String, dynamic> sale(int id)`, `Map<String, dynamic> resolveSale(int id)`, `List<Map<String, dynamic>> lanes()`, `Map<String, dynamic> restock(int laneId, int stock)`, `Map<String, dynamic> updateLane(int laneId, String productName, double price)`, `void tick()`.
- Estado inicial: 3 carriles (Gomitas $15 6/10, Papas $20 2/10, Galletas $18 9/10, umbral 2), ~15 ventas de hoy y ~12 de ayer, una venta `FAILED` sin resolver.
- `tick()` (lo llaman `todaySummary`, `sales` y `lanes`): con probabilidad 0.3 agrega una venta `DELIVERED` de un carril con existencias y baja su stock.
- Alertas calculadas por el store (es el "backend" falso): `LOW_STOCK` si `0 < stock <= umbral`, `OUT_OF_STOCK` si 0, `PAID_NOT_DELIVERED` por cada `FAILED` sin `resolvedAt`.

- [ ] **Step 1: Pruebas que fallan** (con `Random(1)` y `now` fijo)

```dart
test('estado inicial tiene alerta LOW_STOCK del carril 2 y una PAID_NOT_DELIVERED', ...);
test('resolveSale quita la alerta PAID_NOT_DELIVERED', ...);
test('restock fuera de 0..capacity lanza ArgumentError', ...);
test('tick nunca vende de un carril vacío', ...); // 200 ticks con carril en 0
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat: simulador de la máquina para datos falsos`.

### Task 5: Ventas — dominio y datos

**Files (en `lib/features/sales/`):**
- `domain/entities/sale_entity.dart`, `domain/entities/sale_status.dart` (enum: `created, qrShown, paid, delivered, expired, failed, unknown`), `domain/repositories/sales_repository.dart`, `domain/usecases/get_sales_usecase.dart`, `get_sale_usecase.dart`, `resolve_sale_usecase.dart`
- `data/dtos/sale_response_dto.dart`, `data/datasources/sales_remote_datasource.dart`, `sales_remote_datasource_impl.dart`, `sales_fake_datasource_impl.dart`, `data/repositories/sales_repository_impl.dart`
- `di/sales_injection.dart`
- Test: `test/features/sales/data/dtos/sale_response_dto_test.dart`, `test/features/sales/data/repositories/sales_repository_impl_test.dart`

**Interfaces:**
- Produces: `SaleEntity({required int id, required int laneId, required String productName, required double amount, required SaleStatus status, required DateTime createdAt, DateTime? paidAt, DateTime? deliveredAt, DateTime? resolvedAt, String? codiReference})` con getter `bool get needsAttention => status == SaleStatus.failed && resolvedAt == null`.
- Produces: `SalesRepository.getSales(DateTime date) → Future<List<SaleEntity>>`, `getSale(int id) → Future<SaleEntity>`, `resolveSale(int id) → Future<SaleEntity>`; los casos de uso tienen `call` con los mismos parámetros.
- Produces: `SaleResponseDto.fromJson(Map<String, dynamic>)` (también lo usa `dashboard`), `toEntity()`.
- `date` se envía como `yyyy-MM-dd` (`DateFormat('yyyy-MM-dd')`, agregar `intl`).
- `void setupSalesDependencies(GetIt sl)` registra remoto o falso según `AppConfig.useFakeData` (el falso recibe `sl<FakeMachineStore>()`, registrado en `injection_container`).
- Errores: el remoto convierte `DioException` en `ServerFailure(mensaje del backend o 'No se pudo cargar las ventas')`.

- [ ] **Step 1: Pruebas que fallan**

```dart
test('status "PAID" → SaleStatus.paid; "ALGO_NUEVO" → SaleStatus.unknown', ...);
test('fechas con zona se convierten a local y deliveredAt null se respeta', ...);
test('amount entero 20 se lee como 20.0', ...);
test('repositorio mapea DTOs a entidades', ...); // con datasource falso en el test
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat(sales): dominio y datos de ventas`.

### Task 6: Inventario y resumen — dominio y datos

**Files:**
- `lib/features/inventory/`: `domain/entities/lane_entity.dart`, `domain/repositories/inventory_repository.dart`, `domain/usecases/get_lanes_usecase.dart`, `restock_lane_usecase.dart`, `update_lane_usecase.dart`, `data/dtos/lane_response_dto.dart`, `restock_request_dto.dart`, `update_lane_request_dto.dart`, datasource remoto/abstracto/falso, `data/repositories/inventory_repository_impl.dart`, `di/inventory_injection.dart`
- `lib/features/dashboard/`: `domain/entities/dashboard_summary_entity.dart`, `machine_status_entity.dart`, `alert_entity.dart`, `alert_type.dart` (enum `lowStock, outOfStock, machineOffline, paidNotDelivered, unknown`), `domain/repositories/dashboard_repository.dart`, `domain/usecases/get_today_summary_usecase.dart`, `data/dtos/dashboard_summary_response_dto.dart`, `machine_status_response_dto.dart`, `alert_response_dto.dart`, datasource remoto/abstracto/falso, `data/repositories/dashboard_repository_impl.dart`, `di/dashboard_injection.dart`
- Test: pruebas de DTO y repositorio en `test/features/inventory/...` y `test/features/dashboard/...`

**Interfaces:**
- Produces: `LaneEntity({required int id, required int number, required String productName, required double price, required int stock, required int capacity, required int lowStockThreshold})` con `bool get isLow => stock > 0 && stock <= lowStockThreshold` y `bool get isEmpty => stock == 0`.
- Produces: `InventoryRepository.getLanes() → Future<List<LaneEntity>>`, `restock(int laneId, int stock) → Future<LaneEntity>`, `updateLane(int laneId, {required String productName, required double price}) → Future<LaneEntity>`.
- Produces: `DashboardSummaryEntity({required DateTime date, required double revenue, required int salesCount, required double yesterdayRevenue, required int yesterdaySalesCount, required MachineStatusEntity machine, required List<AlertEntity> alerts, required List<SaleEntity> recentSales})`; `MachineStatusEntity({required bool online, DateTime? lastSeenAt})`; `AlertEntity({required AlertType type, required String message, int? laneId, int? saleId})`.
- Produces: `DashboardRepository.getTodaySummary() → Future<DashboardSummaryEntity>`. `recentSales` se parsea con `SaleResponseDto` de la Tarea 5.

- [ ] **Step 1: Pruebas que fallan**

```dart
test('alerta con type desconocido → AlertType.unknown', ...);
test('summary sin alerts ni recentSales → listas vacías', ...);
test('LaneEntity.isLow con stock 2 y umbral 2 es true; con 0 es false e isEmpty true', ...);
test('RestockRequestDto.toJson == {"stock": 10}', ...);
test('UpdateLaneRequestDto.toJson == {"productName": "Gomitas", "price": 15.0}', ...);
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat: dominio y datos de inventario y resumen`.

### Task 7: Consulta periódica y formato

**Files:**
- Create: `lib/core/utils/poller.dart`, `lib/core/utils/formatters.dart`
- Modify: `pubspec.yaml` (dev: `fake_async`), `lib/main.dart` (`initializeDateFormatting('es_MX')`)
- Test: `test/core/utils/poller_test.dart`, `test/core/utils/formatters_test.dart`

**Interfaces:**
- Produces: `Poller({required Duration interval, required Future<void> Function() action})` con `void start()` (ejecuta de inmediato y luego cada `interval`), `void stop()`, `bool get isRunning`. Si la acción anterior sigue en curso, el tick se salta.
- Produces: `Formatters.money(double) → String` (`'$345.00'`), `Formatters.time(DateTime) → String` (`'13:01'`), `Formatters.dayMonth(DateTime) → String` (`'8 dic'`).

- [ ] **Step 1: Pruebas que fallan** (con `fakeAsync`)

```dart
test('start ejecuta de inmediato y luego cada 5 s', ...);     // 0 s → 1, 10 s → 3
test('no encima ejecuciones si la acción tarda 12 s', ...);    // a los 15 s solo 1 en curso, 2 llamadas en total
test('stop detiene las ejecuciones', ...);
test('money(345) == "\$345.00", money(1234.5) == "\$1,234.50"', ...);
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar con `Timer.periodic`. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat: consulta periódica y formato de moneda y hora`.

### Task 8: Pantalla Hoy

Antes de escribir UI cargar las skills de diseño (`ui-ux-pro-max`, `design-taste-frontend`, `refero-design`) y definir en `lib/core/theme/app_theme.dart` la paleta, tipografía y colores semánticos (éxito, advertencia, peligro) que usarán las Tareas 8–11.

**Files (en `lib/features/dashboard/presentation/`):**
- `viewmodels/dashboard_view_model.dart`, `viewmodels/dashboard_status.dart` (`initial, loading, loaded, error`)
- `pages/dashboard_page.dart`
- `components/dashboard_poll_scope.dart` (StatefulWidget: arranca/detiene el poller con `initState`/`dispose` y `AppLifecycleListener`), `revenue_card.dart`, `machine_status_card.dart`, `alert_card.dart`, `recent_sales_card.dart`
- Modify: `lib/core/theme/app_theme.dart`
- Test: `test/features/dashboard/presentation/dashboard_view_model_test.dart`, `dashboard_page_test.dart`

**Interfaces:**
- Consumes: `GetTodaySummaryUseCase`, `Poller`, `Formatters`.
- Produces: `DashboardViewModel({required GetTodaySummaryUseCase getTodaySummary, Duration interval})` con `status`, `summary`, `errorMessage`, `DateTime? lastUpdated`, `bool get isStale`, `Future<void> refresh()`, `void startPolling()`, `void stopPolling()`.
- Reglas: la primera carga pone `loading`; las siguientes no. Error con datos previos → se queda `loaded`, `isStale = true`; error sin datos → `error`.
- Al tocar una alerta `paidNotDelivered` navega a `AppRouter.saleDetail` con `saleId`; `lowStock`/`outOfStock` cambian a la pestaña Inventario (callback `onOpenInventory`).
- Las alertas `paidNotDelivered` van primero y en color de peligro.

- [ ] **Step 1: Pruebas que fallan**

```dart
test('primera carga: initial → loading → loaded', ...);
test('error con datos previos mantiene summary y marca isStale', ...);
test('error sin datos → error con mensaje', ...);
testWidgets('muestra "\$345.00", "23 ventas" y el aviso de pago sin entregar primero', ...);
testWidgets('con isStale muestra "Sin conexión, mostrando datos de 13:04"', ...);
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat(dashboard): pantalla Hoy`.

### Task 9: Ventas y detalle

**Files (en `lib/features/sales/presentation/`):**
- `viewmodels/sales_view_model.dart`, `sales_status.dart`, `sale_detail_view_model.dart`, `sale_detail_status.dart`
- `pages/sales_page.dart`, `pages/sale_detail_page.dart`
- `components/sale_card.dart`, `sale_status_chip.dart`, `sales_poll_scope.dart`
- Test: VM y widget en `test/features/sales/presentation/`

**Interfaces:**
- Produces: `SalesViewModel({required GetSalesUseCase getSales, DateTime Function()? today})` con el mismo patrón de estado/`isStale`/polling que `DashboardViewModel`; lista ordenada de la más reciente a la más antigua.
- Produces: `SaleDetailViewModel({required GetSaleUseCase getSale, required ResolveSaleUseCase resolveSale})` con `load(int id)`, `resolve()`; `resolve` deshabilita el botón mientras corre.
- `SaleStatusChip`: Entregada (éxito), Pagada (neutro), Pagada sin entregar (`failed`, peligro), Vencida (gris), Creada/QR mostrado ("En proceso"), Desconocido.
- Vacío: "Aún no hay ventas hoy".
- Detalle: producto, carril, monto, horas de creada/pagada/entregada, referencia CoDi; botón "Marcar como atendida" solo si `needsAttention`.

- [ ] **Step 1: Pruebas que fallan**

```dart
test('ventas se ordenan por createdAt descendente', ...);
test('resolve actualiza la venta y needsAttention pasa a false', ...);
testWidgets('lista vacía muestra "Aún no hay ventas hoy"', ...);
testWidgets('botón "Marcar como atendida" solo con venta failed sin resolver', ...);
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat(sales): lista y detalle de ventas`.

### Task 10: Inventario

**Files (en `lib/features/inventory/presentation/`):**
- `viewmodels/inventory_view_model.dart`, `inventory_status.dart`
- `pages/inventory_page.dart`
- `components/lane_card.dart`, `restock_dialog.dart`, `edit_lane_dialog.dart`, `inventory_poll_scope.dart`
- Modify: `lib/core/utils/validators.dart`
- Test: `test/core/utils/validators_test.dart`, VM y widget en `test/features/inventory/presentation/`

**Interfaces:**
- Produces: `InventoryViewModel` (mismo patrón de polling) con `Future<bool> restock(int laneId, int stock)` y `Future<bool> updateLane(int laneId, {required String productName, required double price})`; al terminar reemplaza el carril con la respuesta del backend; `false` + `errorMessage` si falla.
- Produces: `Validators.stock(String? value, int capacity)`, `Validators.price(String? value)`, `Validators.productName(String? value)`, `Validators.parsePrice(String value) → double` (acepta `.` o `,`).
- `LaneCard`: número, producto, precio, barra `stock/capacity`, aviso si `isLow` o `isEmpty` ("Vacío: la venta está bloqueada").
- `RestockDialog` propone `capacity` como valor inicial.

- [ ] **Step 1: Pruebas que fallan**

```dart
test('stock: "" → "Ingresa la cantidad"; "abc" → "Solo números enteros"; "-1" y "11" con capacidad 10 → "Entre 0 y 10"; "10" → null', ...);
test('price: "0" → "El precio debe ser mayor a 0"; "12,50" → null y parsePrice == 12.5; "12.555" → "Máximo dos decimales"', ...);
test('productName: "  " → "Ingresa el nombre"', ...);
test('restock exitoso reemplaza el carril con la respuesta', ...);
testWidgets('carril vacío muestra "Vacío: la venta está bloqueada"', ...);
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat(inventory): carriles, recargar y editar`.

### Task 11: Navegación principal y armado

**Files:**
- Create: `lib/features/home/presentation/pages/home_page.dart`, `lib/features/home/presentation/components/home_shell.dart` (StatefulWidget con `NavigationBar`: Hoy, Ventas, Inventario; `IndexedStack`; menú con "Cerrar sesión")
- Modify: `lib/core/router/app_router.dart` (`home`, `saleDetail` con `int` en `arguments`), `lib/core/di/injection_container.dart` (registra `FakeMachineStore` y llama `setupSalesDependencies`, `setupInventoryDependencies`, `setupDashboardDependencies`), `lib/app.dart` (título "Panel de la máquina")
- Test: `test/features/home/home_shell_test.dart`

**Interfaces:**
- Solo la pestaña visible consulta: `HomeShell` pasa `isActive` a cada `*PollScope`, que arranca/detiene su poller al cambiar.

- [ ] **Step 1: Prueba que falla**

```dart
testWidgets('cambiar a Ventas detiene el polling de Hoy y arranca el de Ventas', ...); // ViewModels con repos falsos que cuentan llamadas
```
- [ ] **Step 2:** FAIL. **Step 3:** Implementar. **Step 4:** PASS.
- [ ] **Step 5:** Commit `feat: navegación principal del panel`.

### Task 12: Verificación y documentación

**Files:**
- Modify: `README.md` (cómo correr con datos falsos y con el API; `--dart-define=API_URL=https://<api>/api --dart-define=USE_FAKE_DATA=false`; qué necesita el backend: origen web en `CORS_ORIGINS`, `COOKIE_SAME_SITE=None`, `COOKIE_SECURE=true`, HTTPS; usuario de prueba para el jurado)

- [ ] **Step 1:** `flutter analyze` → "No issues found!".
- [ ] **Step 2:** `flutter test` → todas pasan.
- [ ] **Step 3:** `flutter build apk --release` y `flutter build web --dart-define=USE_FAKE_DATA=true` → compilan.
- [ ] **Step 4:** Correr la web con datos falsos y recorrer: login → Hoy (ventas suben solas) → tocar alerta roja → marcar atendida → desaparece → Inventario → recargar Papas a 10 → alerta de Papas desaparece. Capturas en móvil (375 px).
- [ ] **Step 5:** Auditorías `ui-design-auditor`, `accessibility-auditor`, `code-quality-auditor`; corregir Críticas y Altas.
- [ ] **Step 6:** Commit `docs: cómo correr el panel y requisitos del backend`.
