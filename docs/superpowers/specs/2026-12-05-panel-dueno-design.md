# Panel del dueño (app móvil) — Diseño

Fecha: 2026-12-05 · Rama: `feature/panel-dueno` · Hackatón México 2026 (entrega 2026-12-12)

## Intención

La máquina expendedora cobra solo con CoDi a través de la API de Pey. El dueño no está junto a la máquina; la app le dice, desde el celular:

1. cuánto vendió hoy,
2. si la máquina está funcionando,
3. cuándo tiene que ir a recargarla.

En el video de la demo, el momento clave es: alguien paga con CoDi → la venta aparece en la app en pocos segundos.

Criterios del jurado a los que apunta: impacto (25 %), experiencia y diseño (15 %), y apoya el uso de CoDi y la API (30 %) al mostrar el resultado del cobro.

## Objetivos

- Pantalla **Hoy**: ingresos y número de ventas del día, comparados con ayer; estado de conexión de la máquina; alertas activas; últimas ventas.
- Pantalla **Ventas**: lista de ventas del día con producto, monto, hora y estado; detalle con referencia CoDi.
- Pantalla **Inventario**: por carril, producto, precio y existencias (actual / capacidad); acciones **Recargar** (fijar existencias) y **Editar** (producto y precio).
- **Alertas** (dentro de la app): carril por agotarse, carril vacío, máquina desconectada, pago cobrado sin producto entregado.
- Actualización automática cada 5 s mientras una pantalla de datos esté visible.
- La app compila también para web, para que el jurado pueda abrirla con un usuario de prueba.

## Fuera de alcance

Notificaciones push, varias máquinas por dueño, reportes históricos y gráficas de semanas o meses, modo oscuro, reembolsos desde la app, edición de la cuenta del usuario.

## Lo que haría que fracase aunque funcione

- Que la app muestre "entregada" o ingresos que el backend no confirmó: la app solo refleja los estados del backend, nunca los infiere.
- Que una alerta de "pago sin entregar" pase desapercibida: es dinero cobrado sin producto.
- Que las credenciales de Pey aparezcan en la app: la app nunca habla con Pey, solo con `api_pey`.

## Restricciones

- Reglas de `AGENTS.md` sin excepción: Clean Architecture + MVVM por función, una clase pública por archivo, Provider + GetIt + Dio (`DioClient.instance`), validadores en `core/utils/validators.dart`, pruebas sin `App()` ni GetIt, con repositorios falsos.
- CI: `flutter analyze`, `flutter test` y `flutter build apk --release` deben pasar.
- El backend (`api_pey`, Spring Boot) todavía no tiene ventas, carriles ni estado de máquina; lo construye otro integrante.
- La sesión del API usa cookies (`CookieBearerTokenResolver`).
- Tiempo: funcional el martes 8; congelado el miércoles 9.

## Enfoques considerados

| Enfoque | Ventaja | Costo | Decisión |
|---|---|---|---|
| **Contrato primero + datasource falso** | La app avanza sin esperar al backend; el cambio a datos reales es una línea en el DI | Hay que acordar el contrato hoy | **Elegido** |
| Esperar a que el backend tenga endpoints | Sin trabajo doble | La app queda parada hasta el martes | Descartado |
| La app lee directo de una base (Firebase/Supabase) | Tiempo real gratis | Rompe la arquitectura del equipo y duplica la fuente de datos | Descartado |

Actualización: **consulta cada 5 s** (elegido) frente a WebSocket/SSE o push (días de trabajo en ambos lados).

Sesión: **gestor de cookies en Dio** (elegido; no cambia el API) frente a pedir un header `Authorization`.

## Diseño

### Funciones (carpetas en `lib/features/`)

- `auth` (existe): se le agrega persistencia de cookies y la navegación a Hoy tras iniciar sesión.
- `dashboard`: pantalla Hoy (resumen + estado de máquina + alertas).
- `sales`: lista y detalle de ventas.
- `inventory`: carriles, recargar y editar.

Las alertas las calcula el **backend** y llegan en el resumen; la app no las deduce (ver anti-objetivos). Un `HomePage` con `NavigationBar` de 3 pestañas (Hoy, Ventas, Inventario) contiene las pantallas.

### Contrato propuesto para `api_pey`

Todas requieren sesión. Montos en pesos como número decimal; fechas ISO-8601 con zona.

`GET /dashboard/today`
```json
{
  "date": "2026-12-08",
  "revenue": 345.0,
  "salesCount": 23,
  "yesterdayRevenue": 270.0,
  "yesterdaySalesCount": 18,
  "machine": { "online": true, "lastSeenAt": "2026-12-08T13:04:55-06:00" },
  "alerts": [
    { "type": "LOW_STOCK", "laneId": 2, "message": "Carril 2: quedan 2" },
    { "type": "PAID_NOT_DELIVERED", "saleId": 81, "message": "Pago de $20 sin entregar" }
  ],
  "recentSales": [ /* hasta 5 ventas, mismo formato que /sales */ ]
}
```
Tipos de alerta: `LOW_STOCK`, `OUT_OF_STOCK`, `MACHINE_OFFLINE`, `PAID_NOT_DELIVERED`.

`GET /sales?date=YYYY-MM-DD`
```json
[
  { "id": 81, "laneId": 2, "productName": "Papas", "amount": 20.0,
    "status": "PAID", "createdAt": "2026-12-08T13:01:10-06:00",
    "paidAt": "2026-12-08T13:01:40-06:00", "deliveredAt": null,
    "codiReference": "ABC123" }
]
```
Estados: `CREATED`, `QR_SHOWN`, `PAID`, `DELIVERED`, `EXPIRED`, `FAILED` (pagada pero el sensor no confirmó la entrega).

`GET /sales/{id}` → una venta.

`GET /lanes`
```json
[ { "id": 1, "number": 1, "productName": "Gomitas", "price": 15.0,
    "stock": 6, "capacity": 10, "lowStockThreshold": 2 } ]
```

`PATCH /lanes/{id}/stock` cuerpo `{ "stock": 10 }` → carril actualizado.

`PATCH /lanes/{id}` cuerpo `{ "productName": "Gomitas", "price": 15.0 }` → carril actualizado.

### Comportamiento

- **Actualización:** cada ViewModel de datos expone `startPolling()` / `stopPolling()`; la página lo arranca al mostrarse y lo detiene al salir o al pasar la app a segundo plano. Un fallo de red mantiene los últimos datos y muestra un aviso discreto; no vacía la pantalla.
- **Estados por pantalla:** cargando (primera vez), datos, vacío ("Aún no hay ventas hoy"), error con reintentar.
- **Recargar:** diálogo con el número de piezas (0 ≤ n ≤ capacidad, validador en `Validators`). Al guardar, la tarjeta se actualiza con la respuesta del backend.
- **Editar:** nombre (obligatorio) y precio (> 0, dos decimales).
- **Pago sin entregar:** alerta roja arriba en Hoy; al tocarla abre el detalle de la venta.

### Sesión (decisión del constructor tras la revisión)

- El API emite `access_token` de 15 min y renueva con `POST /api/auth/refresh` (cookie `refresh_token`). Un interceptor en `core/network` atrapa el 401, llama a refresh una sola vez, reintenta la petición y, si falla, cierra sesión y manda al login. Así la consulta cada 5 s no se congela a los 15 min.
- Al abrir la app se valida la sesión con `GET /api/auth/me`; si es válida va directo a Hoy.
- `UserResponseDto` hoy lee `id` como `String`, pero el backend manda `Long`: se corrige (`id` numérico convertido a `String` en la entidad, o la entidad pasa a `int`).

### Rutas

`DioClient` ya apunta a `<host>/api`; las rutas del contrato son relativas a esa base (`/dashboard/today` = `<host>/api/dashboard/today`), igual que `/auth/login`. El contrato es una **propuesta** que hay que acordar con el backend; los DTOs toleran campos extra y nulos opcionales, y hay una tarea de conciliación cuando existan los endpoints reales.

### Alerta de pago sin entregar (decisión del constructor)

El dueño la marca como atendida: `POST /sales/{id}/resolve` → la venta queda con `resolvedAt` y el backend deja de mandar la alerta `PAID_NOT_DELIVERED` para ella. En la app, botón "Marcar como atendida" en el detalle de la venta.

### Datos falsos

Cada función tiene `<X>FakeDatasourceImpl` que implementa la misma interfaz que el remoto y simula el paso del tiempo (cada consulta puede agregar una venta y bajar existencias) para que la demo con datos falsos se vea viva. Un flag en `core` (`AppConfig.useFakeData`) decide en el DI cuál registrar.

### Demo web del jurado: datos reales (decidido por Joaquín, 2026-12-05)

La versión web publicada usa el API real con un usuario de prueba real; `useFakeData` queda solo como respaldo si el backend cae.

- Móvil (Android/iOS): sesión con gestor de cookies persistente en Dio.
- Web: el navegador maneja las cookies; Dio usa el adaptador del navegador con `withCredentials: true`. Se elige la estrategia por plataforma en `core/network`.
- Pedidos al backend (a acordar con Fernando): agregar el origen de la app web a `CORS_ORIGINS`, `COOKIE_SAME_SITE=None` + `COOKIE_SECURE=true`, y publicar con HTTPS. Con HTTPS tampoco hay que abrir tráfico `http` en el APK de release.

### Configuración

`DioClient` toma la URL base de `--dart-define=API_URL=...` (valor por defecto: el falso no la necesita).

## Lo que queda al constructor

Diseño visual (paleta, tipografía, componentes) siguiendo las skills de diseño; formato de moneda y fechas (`es_MX`); estructura exacta de archivos dentro de cada función según `AGENTS.md`; elección del paquete de cookies.
