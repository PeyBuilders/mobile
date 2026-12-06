# pey_app — Panel del dueño

App Flutter para el dueño de la máquina expendedora que cobra con CoDi. Muestra las ventas del día, el estado de la máquina, las alertas y el inventario por carril. Se actualiza sola cada 5 segundos.

Diseño: `docs/superpowers/specs/2026-12-05-panel-dueno-design.md`.
Reglas de arquitectura: `AGENTS.md`.

## Requisitos

- Flutter 3.50 o más nuevo (Dart ^3.14.2).

## Correr con datos falsos

No necesita backend. Un simulador vende solo, baja existencias y genera alertas. Puedes entrar con cualquier correo válido.

```bash
flutter run
```

## Correr contra el API

```bash
flutter run --dart-define=USE_FAKE_DATA=false --dart-define=API_URL=https://<host-del-api>/api
```

`API_URL` incluye el prefijo `/api`.

## Demo web para el jurado

```bash
flutter build web --dart-define=USE_FAKE_DATA=false --dart-define=API_URL=https://<host-del-api>/api
```

El contenido de `build/web` se puede publicar en cualquier hosting estático. El jurado entra con el usuario de prueba que cree el equipo.

## Lo que la app necesita del backend (`api_pey`)

Endpoints, todos con sesión y relativos a `/api`:

| Método | Ruta | Uso |
|---|---|---|
| GET | `/dashboard/today` | Resumen de hoy, estado de la máquina y alertas |
| GET | `/sales?date=YYYY-MM-DD` | Ventas del día |
| GET | `/sales/{id}` | Detalle de una venta |
| POST | `/sales/{id}/resolve` | Marcar como atendido un pago sin entregar |
| GET | `/lanes` | Carriles con existencias |
| PATCH | `/lanes/{id}/stock` | Recargar: `{ "stock": 10 }` |
| PATCH | `/lanes/{id}` | Editar: `{ "productName": "Gomitas", "price": 15.0 }` |

Los formatos exactos están en el documento de diseño.

Para la versión web publicada en otro dominio:

- Agregar el origen de la web a `CORS_ORIGINS`.
- `COOKIE_SAME_SITE=None` y `COOKIE_SECURE=true`.
- Publicar el API con HTTPS.

## Pruebas

```bash
flutter analyze
flutter test
```
