# TASK_BACKLOG — Mi Caserita Online

> Tareas **pendientes** con prioridad. Marcar `[x]` al completar y mover el detalle a `DECISIONS_LOG.md` si la decision tiene rationale.
> Estado general → `CURRENT_STATUS.md`.

**Ultima actualizacion:** Junio 2026

---

## Prioridad media

- [ ] **Notificaciones push FCM**
  Firebase Cloud Messaging. Requiere proyecto Firebase externo + `google-services.json`.
  *Nota:* WhatsApp ya cubre la confirmacion de pedido, por eso no es alta.

- [ ] **HTTPS / SSL con dominio propio**
  Let's Encrypt via Nginx Proxy Manager. Requiere registrar un dominio.
  Desbloquea: quitar `usesCleartextTraffic` y avanzar hacia Play Store.

- [ ] **Tests unitarios backend (pytest)**
  Cubrir routers criticos: `auth`, `pedidos`, `productos`.

---

## Prioridad baja

- [ ] **Google Play Store**
  Keystore + firma + `build.gradle` + politicas de Google (datos personales). Depende de HTTPS.

- [ ] **Offline support**
  `sqflite` / `drift` para cachear catalogo sin internet. Relevante por cobertura variable en Puno.

- [ ] **Login con Google**
  Backend OAuth2 + `google_sign_in`. El boton ya existe en el login como UI placeholder.

- [ ] **Recuperacion de contrasena**
  Endpoint + envio por SMS o correo. El link "¿Olvidaste tu contrasena?" ya existe como placeholder.

---

## Deuda tecnica (registrada, sin urgencia)

- [ ] Evaluar migracion **SQLite → Postgres** si el trafico crece (escrituras concurrentes / activar polling de catalogo).
- [ ] Acotar `ALLOWED_ORIGINS` cuando exista un frontend web (hoy `*`).
- [ ] Considerar `flutter_image_compress` si `image_picker` (1080px) no basta para algunos dispositivos.

---

## Ideas / mejoras futuras (sin compromiso)

- [ ] Comparativos porcentuales en KPIs del dashboard (requiere que el backend exponga datos historicos).
- [ ] Microanimaciones adicionales en transiciones de pantalla.
- [ ] Modo oscuro (theme dark).
