# pey_app — Panel del dueño

App Flutter para el dueño de la máquina expendedora que cobra con CoDi, con vista de solo lectura para el jurado. Muestra ventas del día, detalle de ventas y existencias por carril, y permite administrar máquinas, productos, carriles, recargas, devoluciones, avisos y la cuenta. "Hoy", "Ventas" e "Inventario" se actualizan cada 10 segundos.

Reglas de arquitectura: `AGENTS.md`. El diseño en `docs/superpowers/` es el inicial; el contrato vigente es el de `api_pey` (su `README.md` y `docs/MOBILE.md`).

## Requisitos

- Flutter 3.50 o más nuevo (Dart ^3.14.2).

## Correr con datos falsos

No necesita backend: `lib/core/fake/fake_api_adapter.dart` responde con los mismos JSON que el API y va generando ventas. Puedes entrar con cualquier correo válido.

```bash
flutter run
```

## Correr contra el API

```bash
flutter run --dart-define=USE_FAKE_DATA=false --dart-define=API_URL=https://<host-del-api>/api
```

`API_URL` incluye el prefijo `/api`. Desde el emulador de Android, el backend local es `http://10.0.2.2:8080/api`. Para probar por `http` usa una compilación de depuración; en release el API debe ir por HTTPS.

## Demo web para el jurado

```bash
flutter build web --dart-define=USE_FAKE_DATA=false --dart-define=API_URL=https://<host-del-api>/api
```

El contenido de `build/web` se puede publicar en cualquier hosting estático. El jurado entra con el usuario de prueba que cree el equipo.

## Mapa

"Hoy" muestra las máquinas en un mapa a pantalla completa (OpenStreetMap teñido de oscuro, sin claves; respeta su política de uso), con el resumen del día en un panel que se desliza. El dueño las ubica en Más → Máquinas → Ubicar en el mapa; `api_pey` guarda las coordenadas.

## Modo jurado

El dueño le da acceso de lectura con `POST /api/machines/{machineId}/viewers` y `{ "email": "..." }` (la app todavía no tiene pantalla para esto). El jurado ve ventas, detalle y existencias, sin botones de edición.

## Pendiente

- Recomendaciones con IA: el backend aún no tiene endpoint.
- URL pública del backend y usuario de prueba.

## Web

Para la versión web publicada en otro dominio:

- Agregar el origen de la web a `CORS_ORIGINS`.
- `COOKIE_SAME_SITE=None` y `COOKIE_SECURE=true`.
- Publicar el API con HTTPS.

## Pruebas

```bash
flutter analyze
flutter test
```
