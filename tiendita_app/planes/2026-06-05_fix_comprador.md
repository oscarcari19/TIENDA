# Plan congelado — Correcciones vista Comprador

> **Estado:** CONGELADO (decisiones cerradas) · **Fecha:** 2026-06-05 · **Fase:** 8 (Backlog)
> **Modo:** planificado en Opus. Implementar en Sonnet o bajo orden explícita "implementa".
> Referencia técnica → `PROJECT_CONTEXT.md` · Estado → `CURRENT_STATUS.md`.

Cubre 4 incidencias reportadas en la vista del comprador. Causas raíz verificadas leyendo el
código real (no asumidas).

---

## Decisiones cerradas

| Decisión | Valor |
|---|---|
| P3 — Timeout en segundo plano | **300s (5 min)** → constante `_kSessionTimeout` |
| P3 — Carrito al auto-logout | **Conservar** (no vaciar) |
| P4 — Barra a corregir | **Home** (`_SearchBar`) |

---

## P1 — "Ver todas" solo carga 2 tiendas

**Causa raíz:** `GET /vendedoras/cercanas` filtra `Vendedora.latitud.isnot(None)` **y** `dist <= radio`.
El registro de vendedora no captura lat/lng → toda tienda nueva tiene `latitud = NULL` y queda
excluida de home, "Ver todas" y búsqueda. Solo aparecen las 2 del seed (con coordenadas). Subir
el radio no ayuda. Las 3 pantallas usan el mismo endpoint `/cercanas`.

**Solución:** nuevo endpoint `GET /vendedoras/todas?lat=&lng=` (lat/lng opcionales) que devuelve
**todas** las vendedoras activas; calcula `distancia_km` solo si la tienda tiene coords y se pasan
lat/lng; orden: con-distancia primero (asc), luego sin-distancia por nombre. **No** se toca
`/cercanas` (home sigue geolocalizado). Los providers de "Ver todas" y búsqueda apuntan a `/todas`.

**Archivos:**
- `mi_caserita_api/app/routers/vendedoras.py` — nuevo endpoint `/todas`
- `lib/features/comprador/presentation/pages/buyer_all_stores_page.dart` — `_allStoresProvider` → `/todas`
- `lib/features/comprador/presentation/pages/buyer_search_page.dart` — `_searchTiendasProvider` → `/todas`

---

## P2 — El "+" del producto lleva a la tienda en vez de agregar

**Causa raíz:** en `_ProductCard` el círculo "+" es decorativo; el `onTap` es de toda la card →
navega a `BuyerStoreDetailPage`. Recién ahí el "+" agrega al carrito.
**Bloqueante:** `CartItem` exige `whatsappNumero`, pero ni `ProductoModel` ni `ProductoOut` lo
traen. Sin ese dato no se puede armar el `CartItem` desde la card.

**Solución (2 capas):**
1. Backend: añadir `whatsapp_numero` (y `esta_activa` de la tienda) a `ProductoOut` + `_enrich`
   (1 línea c/u; `_enrich` ya accede a `p.vendedora`). Campos opcionales → retrocompatible.
2. Frontend: `ProductoModel` suma `whatsappNumero` / `estaActivaTienda`.
3. Centralizar la lógica "agregar / cambiar tienda" (hoy en `_addToCart` de store_detail) en un
   helper reutilizable en `cart_provider` (evita duplicación / DRY).
4. El "+" de `_ProductCard` pasa a `GestureDetector` propio → arma `CartItem` + helper + SnackBar
   verde. El tap en el resto de la card sigue entrando a la tienda.

**Archivos:**
- `mi_caserita_api/app/schemas/producto.py` — +`whatsapp_numero`, +`esta_activa` en `ProductoOut`
- `mi_caserita_api/app/routers/productos.py` — `_enrich` rellena los 2 campos nuevos
- `lib/data/models/producto_model.dart` — + `whatsappNumero` (+ `estaActivaTienda`)
- `lib/core/providers/cart_provider.dart` — helper "agregar/cambiar tienda" reutilizable
- `lib/features/comprador/presentation/pages/buyer_home_page.dart` — wiring del "+" en `_ProductCard`

---

## P3 — La sesión nunca se cierra al salir

**Causa raíz:** no existe ningún `WidgetsBindingObserver` ni manejo de `AppLifecycleState`.
`main.dart` es un `ConsumerWidget` simple; `auth_provider` solo reacciona a 401. Antes había un
logout agresivo en `paused` (cerraba al minimizar 1s); se quitó y ahora la sesión persiste indefinidamente.

**Solución (capa nueva, NO toca JWT/refresh):** `MiCaseritaApp` → `StatefulWidget` con
`WidgetsBindingObserver`. En `paused`/`inactive` guarda timestamp; en `resumed`, si
`elapsed >= _kSessionTimeout (300s)` y `status == authenticated` → `authProvider.logout()`.

**Nota:** `authProvider.logout()` NO vacía el carrito por sí mismo (el `clearCart()` del logout
manual vive en el botón de perfil). Por tanto el auto-logout conserva el carrito **sin código extra**
→ cumple la decisión "Conservar".

**Archivos:**
- `lib/main.dart` — `WidgetsBindingObserver` + `_kSessionTimeout = Duration(seconds: 300)`

---

## P4 — Barra de búsqueda del Home desalineada

**Causa raíz:** `_SearchBar` del home (Container 48px + Row Icon/Text) no normaliza la alineación
igual que el patrón de búsqueda. Corregir solo la del Home.

**Archivos:**
- `lib/features/comprador/presentation/pages/buyer_home_page.dart` — widget `_SearchBar`

---

## Impacto y rebuild

- **Retrocompatible:** P1 agrega endpoint (no cambia `/cercanas`); P2 agrega campos opcionales.
- **Rebuild:** P1/P2 → Docker **y** APK · P3/P4 → solo APK.
- **Sin tocar seguridad existente** (JWT, refresh, rate limiting intactos). P3 solo añade una capa.

## Riesgos

1. P3 + carrito conservado: si en los 5 min entra **otra** cuenta vería el carrito anterior.
   Aceptable (1 usuario por teléfono). Mejora futura: vaciar solo si el nuevo login es de otro `usuarioId`.
2. P2: no duplicar el diálogo "cambiar tienda" → centralizar en `cart_provider`.

## Backlog derivado (NO entra en esta tanda)

- Capturar lat/lng al registrar/editar tienda, para que las tiendas nuevas aparezcan en "Tiendas
  cercanas" con distancia real.

---

## Orden de implementación

1. **Backend** P1 (`/vendedoras/todas`) + P2 (campos en `ProductoOut` / `_enrich`)
2. **Frontend** P2 (modelo + helper carrito + "+" en home)
3. **Frontend** P1 (providers → `/todas`)
4. **Frontend** P3 (observer 5 min) + P4 (barra home)

## Validación

- `flutter analyze lib/` = **0 issues** (regla dura).
- Backend: `/vendedoras/todas` devuelve N tiendas (crear una sin coords y verificar que aparece);
  Swagger sin `ValidationError`.
- Manual: "+" en home agrega al carrito y respeta el diálogo de cambio de tienda; auto-logout
  dispara a los 5 min y **no** al volver de WhatsApp; barra del home alineada.

## Archivos involucrados (resumen)

| # | Archivo | Capa |
|---|---|---|
| P1 | `mi_caserita_api/app/routers/vendedoras.py` | backend |
| P1 | `lib/features/comprador/presentation/pages/buyer_all_stores_page.dart` | frontend |
| P1 | `lib/features/comprador/presentation/pages/buyer_search_page.dart` | frontend |
| P2 | `mi_caserita_api/app/schemas/producto.py` | backend |
| P2 | `mi_caserita_api/app/routers/productos.py` | backend |
| P2 | `lib/data/models/producto_model.dart` | frontend |
| P2 | `lib/core/providers/cart_provider.dart` | frontend |
| P2 | `lib/features/comprador/presentation/pages/buyer_home_page.dart` | frontend |
| P3 | `lib/main.dart` | frontend |
| P4 | `lib/features/comprador/presentation/pages/buyer_home_page.dart` | frontend |
