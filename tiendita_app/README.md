# Mi Caserita Online

Plataforma movil para digitalizar la venta de productos frescos de mercado en Puno, Peru.
Conecta vendedoras de mercado con compradores locales mediante pedidos con delivery programado e integracion directa por WhatsApp.

---

## Estructura del repositorio

```
E:\TIENDITA\
├── tiendita_app\          # Aplicacion movil Flutter (Android + iOS)
└── mi_caserita_api\       # Backend REST API (FastAPI + SQLite)
```

---

## Mapa de documentacion

Esta documentacion esta dividida para optimizar la lectura. Consulta el archivo segun lo que necesites:

| Archivo | Para que sirve | Cuando leerlo |
|---|---|---|
| **README.md** | Puerta de entrada — descripcion y quick start | Siempre (es corto) |
| **[PROJECT_CONTEXT.md](PROJECT_CONTEXT.md)** | Referencia tecnica estable: arquitectura, design system, endpoints, estructura, flujos, convenciones | Para entender **como funciona** el proyecto |
| **[CURRENT_STATUS.md](CURRENT_STATUS.md)** | Estado actual: fase, datos del servidor, credenciales, runbook de deploy | Para saber **en que punto esta** y como desplegarlo |
| **[DECISIONS_LOG.md](DECISIONS_LOG.md)** | Registro de decisiones tecnicas con causa raiz y porque | Para entender **por que se hizo asi** |
| **[TASK_BACKLOG.md](TASK_BACKLOG.md)** | Tareas pendientes con prioridad | Para planear **que sigue** |

> **Para una conversacion nueva con un asistente IA:** carga solo los archivos que apliquen a tu tarea. Para implementar algo nuevo basta `PROJECT_CONTEXT.md` + `TASK_BACKLOG.md`. Para retomar el estado, `CURRENT_STATUS.md`.

---

## Stack resumido

| Capa | Tecnologia |
|---|---|
| Frontend movil | Flutter 3.x — Riverpod 2.x + Hooks + GoRouter 14.x + Dio 5.x |
| Backend API | FastAPI 0.115 (Python 3.11) + SQLAlchemy 2.x + SQLite |
| Autenticacion | JWT (python-jose) + bcrypt (passlib) |
| Deploy | Docker + Gunicorn + Nginx Proxy Manager — VPS `161.132.52.91:8002` |

Detalle completo en [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md).

---

## Quick start

### Backend
```powershell
cd E:\TIENDITA\mi_caserita_api
.\venv\Scripts\activate
uvicorn main:app --host 0.0.0.0 --reload
# API en http://localhost:8000  ·  Swagger en /docs (solo DEBUG=True)
```

### Frontend
```powershell
cd E:\TIENDITA\tiendita_app
C:\src\flutter\bin\flutter.bat pub get
C:\src\flutter\bin\flutter.bat run
# Apunta por defecto al servidor de produccion (ver CURRENT_STATUS.md para IP local)
```

Comandos completos de build y deploy en [CURRENT_STATUS.md](CURRENT_STATUS.md).

---

*Proyecto: Mi Caserita Online — Puno, Peru*
*Ultima actualizacion: Junio 2026*
