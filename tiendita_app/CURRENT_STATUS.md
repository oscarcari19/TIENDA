# CURRENT_STATUS — Mi Caserita Online

> Estado **dinamico** del proyecto. Actualizar este archivo en cada release o cambio de fase.
> Referencia tecnica estable → `PROJECT_CONTEXT.md`.

**Ultima actualizacion:** Junio 2026

---

## 1. Resumen de estado

| Area | Estado |
|---|---|
| Backend FastAPI | ✅ 44 rutas, 10 tablas, auth 3 roles |
| Frontend Flutter | ✅ Todas las pantallas, `flutter analyze` = 0 issues |
| Sesion persistente | ✅ AuthStatus tri-estado + mutex refresh |
| Sincronizacion catalogo | ✅ RefreshIndicator + invalidacion por tab |
| Imagenes optimizadas | ✅ 1080px cliente + chunks/validacion backend |
| Seguridad | ✅ SECRET_KEY obligatoria + validacion uploads |
| UX/UI | ✅ Paleta verde unificada + Material 3 |
| Deploy | ✅ Docker Hub + VPS `161.132.52.91:8002` |

---

## 2. Fases completadas

```
Fase 1 — Configuracion base            [COMPLETADO]
Fase 2 — Modulo vendedora              [COMPLETADO]
Fase 3 — Modulo comprador              [COMPLETADO]
Fase 4 — Seguridad y robustez          [COMPLETADO]
Fase 5 — Deploy                        [COMPLETADO]
Fase 6 — Estabilidad y rendimiento     [COMPLETADO]  (B1 sesion, B2 sync, B3 imagenes)
Fase 7 — UX/UI profesional             [COMPLETADO]  (B5 rediseno)
Fase 8 — Backlog                       [PENDIENTE]   (ver TASK_BACKLOG.md)
```

Detalle del *por que* de cada bloque B1–B5 en `DECISIONS_LOG.md`.

---

## 3. Datos del servidor (produccion)

| Campo | Valor |
|---|---|
| IP publica | `161.132.52.91` |
| OS | Ubuntu 24.04 LTS |
| Puerto API | `8002` (contenedor expone 8000) |
| Docker Hub | `oscar19ct/micaserita-api:latest` |
| Proxy | Nginx Proxy Manager (puerto 81 GUI) |
| Ruta en servidor | `/opt/micaserita` |
| Volumenes | `./data` (BD) + `./uploads` (imagenes) |

APK de produccion apunta a `http://161.132.52.91:8002`.
La BD SQLite y las imagenes viven en volumenes — recrear el contenedor no las borra.

---

## 4. Credenciales seed (prueba)

| Rol | Usuario | Contrasena |
|---|---|---|
| Admin | `admin@micaserita.pe` | `admin123` |
| Vendedora 1 | `951234567` | `123456` — Maria Quispe / Verduras Maria |
| Vendedora 2 | `952345678` | `123456` — Rosa Mamani / La Huerta Fresca |
| Comprador | `953456789` | `123456` — Carlos Huanca |

---

## 5. Runbook de deploy

### Paso 0 — Verificar SECRET_KEY (OBLIGATORIO antes de tocar Docker)

```bash
ssh usuario@161.132.52.91
grep SECRET_KEY /opt/micaserita/.env
# Debe mostrar la clave. Si NO aparece, agregarla antes de actualizar
# (usar la MISMA clave para no invalidar sesiones activas).
```

### Backend (Docker)

```powershell
# --- PC local (PowerShell) ---
cd E:\TIENDITA\mi_caserita_api
docker build -t oscar19ct/micaserita-api:latest .
docker login
docker push oscar19ct/micaserita-api:latest
```

```bash
# --- Servidor (SSH) ---
cd /opt/micaserita
docker pull oscar19ct/micaserita-api:latest
docker compose -f docker-compose.server.yml up -d
docker logs -f micaserita-api            # verificar que NO hay ValidationError
curl http://161.132.52.91:8002/          # {"status":"ok"}
```

### Frontend (APK)

```powershell
cd E:\TIENDITA\tiendita_app
C:\src\flutter\bin\flutter.bat build apk --release --dart-define=API_URL=http://161.132.52.91:8002
# APK en: build\app\outputs\flutter-apk\app-release.apk
```

> El APK viejo sigue funcionando con el backend nuevo (es retrocompatible). B1/B2/B5 requieren rebuild de APK; B3/B4 requieren rebuild de Docker.

---

## 6. Desarrollo local

### IP de red (celular fisico)

| Entorno | URL |
|---|---|
| Desarrollo local | `http://TU_IP:8000` (adaptador Wi-Fi, revisar con `ipconfig`) |
| Produccion | `http://161.132.52.91:8002` |

```powershell
# Backend local
cd E:\TIENDITA\mi_caserita_api
.\venv\Scripts\activate
uvicorn main:app --host 0.0.0.0 --reload
# Reset BD: Remove-Item mi_caserita.db; python seed.py

# Flutter contra IP local
C:\src\flutter\bin\flutter.bat run --dart-define=API_URL=http://TU_IP:8000

# Analizar (debe dar 0 issues)
C:\src\flutter\bin\flutter.bat analyze lib/
```

---

## 7. Flags de configuracion activos

| Flag | Archivo | Valor actual |
|---|---|---|
| `_kEnableHomePolling` | `buyer_home_page.dart` | `false` (polling de catalogo desactivado) |
| `_kPollInterval` | `buyer_home_page.dart` | `60s` (si se activa el polling) |
| `API_URL` default | `api_client.dart` | `http://161.132.52.91:8002` |
