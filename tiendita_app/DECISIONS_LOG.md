# DECISIONS_LOG — Mi Caserita Online

> Registro **append-only** de decisiones tecnicas con causa raiz y rationale.
> No se borran entradas; se agregan nuevas arriba. Formato: cada decision documenta *problema → causa raiz → decision → por que*.

---

## 2026-06 · B5 — Rediseno UX/UI (paleta verde unificada)

**Problema:** la UI mezclaba colores por rol (azul comprador, ambar admin), se veia inconsistente y poco profesional.

**Decision:** unificar todo en el verde de marca; rediseno completo de sistema de diseno, widgets y pantallas de auth/dashboard/perfil. Sin tocar logica, APIs, Riverpod ni GoRouter.

**Cambios clave:**
- Radios modernos: `card=20`, `button=16`, `input=16`.
- `NavigationBar` Material 3 con pill indicator verde animado (antes `BottomNavigationBar`).
- Botones altura 56px (accesibilidad tactil 48x48+).
- Login con wave header (ClipPath) + logo circular + boton gradiente + Google (UI placeholder).
- Welcome: admin **oculto** de la UI (accesible solo via `/login?rol=admin`).
- Dashboard y perfiles: KPIs y headers en paleta verde (eliminado azul/violeta).

**Por que:** consistencia visual = percepcion de calidad comercial (Rappi/Uber Eats). El verde refuerza el branding de "mercado fresco". Mantener logica intacta evita regresiones.

---

## 2026-06 · B4 — SECRET_KEY obligatoria

**Problema:** `config.py` tenia `SECRET_KEY` con un default hardcodeado y publico en el repo. Si el `.env` no cargaba en produccion, el servidor arrancaba con esa clave → tokens JWT falsificables.

**Decision:** `SECRET_KEY: str` sin default. El servidor lanza `ValidationError` al arrancar si no esta en `.env`.

**Por que:** fallar ruidosamente es mas seguro que arrancar con una clave conocida. Riesgo de seguridad alto, costo de fix bajo. Requiere verificar el `.env` del servidor antes de desplegar (ver runbook).

---

## 2026-06 · B3 — Optimizacion de subida de imagenes

**Problema:** las imagenes tardaban mucho o fallaban en redes moviles de Puno.

**Causa raiz:** el cliente no redimensionaba (fotos de 4000x3000 ~2-3MB aunque el README decia maxWidth:600 — el codigo real no lo tenia). `receiveTimeout` de 15s cortaba uploads lentos. Backend leia el archivo entero a memoria y no validaba tamano.

**Decision:**
- Cliente: `maxWidth:1080, maxHeight:1080, imageQuality:70` en todos los `pickImage()`. Reduce peso ~80-90%.
- `api.postUpload()` con `sendTimeout:30s` / `receiveTimeout:60s` solo para upload (no afecta timeouts globales).
- Backend: validacion content-type + extension, escritura por chunks 256KB, limite `MAX_FILE_SIZE` (5MB) con limpieza de archivo parcial.

**Por que:** redimensionar en cliente es el mayor impacto con cero dependencias nuevas (`flutter_image_compress` quedo descartado por ahora). Nginx no se toco porque el APK va directo a `:8002` (gunicorn), no pasa por el proxy.

---

## 2026-06 · B2 — Sincronizacion de catalogo

**Problema:** productos y tiendas nuevas no aparecian para el comprador sin reiniciar sesion.

**Causa raiz:** los `FutureProvider.family` de la home **no tenian `.autoDispose`** → cacheaban para toda la vida del app. Ademas `IndexedStack` no reconstruye las paginas al cambiar de tab. No habia pull-to-refresh ni invalidacion.

**Decision (en capas):**
1. Pull-to-refresh (`RefreshIndicator`) que invalida los 3 providers.
2. Invalidacion automatica al volver al tab Home (`useRef` + `useEffect` en `BuyerMainPage`).
3. `.autoDispose` en los providers de catalogo.
4. Polling opcional detras de `_kEnableHomePolling` (**desactivado**).

**Por que NO polling activo:** con SQLite + 2 workers gunicorn, N compradores haciendo 3 requests cada 60s genera carga constante y riesgo de `database is locked`. Pull-to-refresh + invalidacion por tab cubren el 95% de los casos como en Rappi/Uber Eats. Se deja el interruptor listo por si se migra a Postgres.

---

## 2026-06 · B1 — Sesion persistente

**Problema:** la sesion se perdia (intermitente) al volver desde WhatsApp o minimizar.

**Causa raiz:** `AuthNotifier._init()` era fire-and-forget y el Splash navegaba con un `Future.delayed(2s)` fijo leyendo un snapshot. Si las 4 lecturas secuenciales de `FlutterSecureStorage` (lentas en cold start por el Keystore) no terminaban en 2s, `isAuthenticated` seguia false → expulsaba a `/bienvenida` aunque los tokens existian. Ademas el interceptor lanzaba un refresh por cada 401 concurrente.

**Decision:**
- `AuthStatus` enum tri-estado (`unknown`/`authenticated`/`unauthenticated`) — elimina la ambiguedad "no se todavia" vs "no autenticado".
- Restauracion atomica: `Future.wait` (lecturas paralelas) + timeout 5s + minimo 1.5s de splash.
- Splash puramente visual; `routerProvider` con `redirect` centralizado decide la navegacion observando `AuthStatus` (elimina el race por diseno).
- Mutex de refresh con `Completer<bool>`: N×401 paralelos comparten un solo `POST /refresh-token`.
- Callback `onSessionExpired` conecta el interceptor al provider sin import circular.

**Por que:** mover el gating al `redirect` de GoRouter es el patron estandar y robusto. El tri-estado evita expulsar al usuario por timing. El mutex evita refresh redundantes y tokens inconsistentes.

---

## Decisiones de fondo (previas, vigentes)

- **SQLite en produccion:** simple y suficiente para la escala actual. Trade-off conocido: no escala a escrituras concurrentes altas. Migrar a Postgres es el camino si crece el trafico.
- **WhatsApp como canal de confirmacion:** elimina la necesidad de FCM/push en el flujo critico de venta.
- **HTTP sin SSL (cleartext en Android):** aceptable ahora; bloquea Play Store. Requiere dominio para HTTPS.
- **`String.fromEnvironment('API_URL')`:** permite builds dev/prod sin cambiar codigo.
- **`ALLOWED_ORIGINS=*`:** aceptable para API movil sin frontend web; registrar como deuda.
