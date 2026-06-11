# PROJECT_CONTEXT — Mi Caserita Online

> Referencia tecnica **estable**. Aqui va lo que casi nunca cambia: arquitectura, design system, endpoints, estructura, flujos y convenciones.
> Estado dinamico → `CURRENT_STATUS.md` · Decisiones → `DECISIONS_LOG.md` · Pendientes → `TASK_BACKLOG.md`.

---

## 1. Stack tecnologico

| Capa | Tecnologia |
|---|---|
| Frontend movil | Flutter 3.x (Dart, null safety) — Android + iOS |
| Estado | Riverpod 2.x + Flutter Hooks |
| Navegacion | Go Router 14.x (`routerProvider` con redirect centralizado) |
| HTTP Client | Dio 5.x (singleton + interceptor JWT + mutex refresh) |
| Almacenamiento seguro | Flutter Secure Storage |
| Backend API | FastAPI 0.115 (Python 3.11) |
| Base de datos | SQLite via SQLAlchemy 2.x |
| Migraciones | Alembic 1.14 |
| Autenticacion | JWT (python-jose) + bcrypt (passlib) |
| Tipografia | Google Fonts — Inter |
| Servidor produccion | Gunicorn + UvicornWorker (2 workers) |
| Contenedor | Docker + Docker Compose |
| Proxy inverso | Nginx Proxy Manager |

---

## 2. Design system

### Paleta (AppColors)

| Token | Valor |
|---|---|
| `primary` | `#16A34A` |
| `primaryDark` | `#15803D` |
| `primaryDeep` | `#0B3D24` |
| `primaryMid` | `#BBF7D0` |
| `secondary` | `#22C55E` |
| `primaryLight` | `#DCFCE7` |
| `surfaceVariant` | `#F1F5F9` |
| `background` | `#F8FAFC` |
| `surface` | `#FFFFFF` |
| `textPrimary` | `#0F172A` |
| `textSecondary` | `#64748B` |
| `warning` / `warningLight` | `#F59E0B` / `#FEF3C7` |
| `error` / `errorLight` | `#EF4444` / `#FEE2E2` |

Estados de pedido: `statusPending` ambar, `statusPreparing` celeste, `statusOnWay` violeta, `statusDelivered` verde, `statusCancelled` rojo.

**Regla:** paleta unificada en verde de marca en todas las pantallas (login, roles, dashboard, perfiles). No usar azul/ambar como color primario de un rol.

### Radios (AppRadius)

| Token | Valor | Uso |
|---|---|---|
| `card` | 20px | Tarjetas, contenedores |
| `button` | 16px | Botones |
| `input` | 16px | Campos de texto |
| `bottomSheet` | 32px | Bottom sheets |

### Tipografia

Google Fonts **Inter**. Jerarquia: H1 32 / H2 24 / H3 20 / Body 16 / Caption 14 / Button 16 SemiBold.

### Componentes

Material 3. Botones altura **56px**. `NavigationBar` con pill indicator verde animado. Inspiracion: Rappi, Uber Eats, PedidosYa.

---

## 3. Backend — `mi_caserita_api/`

### Estructura de carpetas

```
mi_caserita_api/
├── Dockerfile                    # Imagen Python 3.11 slim
├── docker-compose.yml            # Build local + puerto 8002
├── docker-compose.server.yml     # Pull Docker Hub + servidor produccion
├── .env / .env.example           # Variables (SECRET_KEY obligatoria)
├── scripts/start.sh              # Entrypoint: init BD + gunicorn
├── deploy/                       # nginx.conf + setup.sh
├── app/
│   ├── core/
│   │   ├── config.py             # Settings — SECRET_KEY obligatoria sin default
│   │   ├── security.py           # hash_password, verify_password, create_token
│   │   └── dependencies.py       # Dependencias JWT por rol
│   ├── models/                   # 10 modelos SQLAlchemy
│   ├── schemas/                  # Pydantic schemas
│   ├── routers/                  # 8 routers FastAPI
│   └── database.py               # Engine SQLite + SessionLocal
├── main.py                       # App + CORS + slowapi + StaticFiles
├── seed.py                       # Datos iniciales
└── requirements.txt
```

### Modelo de datos (10 tablas SQLite)

`vendedoras`, `compradores`, `admins`, `productos`, `pedidos`, `detalle_pedido`, `categorias`, `notificaciones`, `calificaciones`, `direcciones_comprador`.

### Endpoints (44 rutas)

#### Auth — `/auth`
| Metodo | Ruta | Descripcion |
|---|---|---|
| POST | `/auth/registro/vendedora` | Registro vendedora (valida celular `^9\d{8}$`) |
| POST | `/auth/registro/comprador` | Registro comprador |
| POST | `/auth/login` | Login 3 roles con rate limiting |
| POST | `/auth/refresh-token` | Renovar access token |
| POST | `/auth/cambiar-password` | Cambiar contrasena (requiere JWT) |

#### Vendedoras — `/vendedoras`
| Metodo | Ruta | Descripcion |
|---|---|---|
| GET | `/vendedoras/perfil` | Obtener perfil propio |
| PUT | `/vendedoras/perfil` | Actualizar perfil y datos de tienda |
| POST | `/vendedoras/perfil/foto` | Subir foto (chunks 256KB, max 5MB) |
| GET | `/vendedoras/reportes` | KPIs del dia |
| GET | `/vendedoras/cercanas?lat=&lng=&radio=` | Tiendas cercanas (Haversine) |

#### Compradores — `/compradores`
| Metodo | Ruta | Descripcion |
|---|---|---|
| GET | `/compradores/perfil` | Obtener perfil |
| PUT | `/compradores/perfil` | Actualizar perfil |
| POST | `/compradores/perfil/foto` | Subir foto (chunks 256KB, max 5MB) |
| GET | `/compradores/direcciones` | Listar direcciones |
| POST | `/compradores/direcciones` | Agregar direccion |
| DELETE | `/compradores/direcciones/{id}` | Eliminar direccion |

#### Productos — `/productos`
| Metodo | Ruta | Descripcion |
|---|---|---|
| GET | `/productos` | Listar (filtros: vendedora_id, categoria_id, buscar, solo_activos) |
| POST | `/productos` | Crear producto |
| PUT | `/productos/{id}` | Editar producto |
| DELETE | `/productos/{id}` | Desactivar (soft delete) |
| POST | `/productos/{id}/foto` | Subir foto (valida content-type + extension + tamano) |

#### Pedidos — `/pedidos`
| Metodo | Ruta | Descripcion |
|---|---|---|
| POST | `/pedidos` | Crear pedido con items |
| GET | `/pedidos/vendedora` | Listar pedidos recibidos |
| GET | `/pedidos/comprador` | Listar mis pedidos |
| GET | `/pedidos/{id}` | Detalle |
| PUT | `/pedidos/{id}/estado` | Cambiar estado |
| PUT | `/pedidos/{id}/delivery` | Programar fecha/hora/repartidor |
| POST | `/pedidos/{id}/calificar` | Calificar (1-5 estrellas) |

#### Otros
| Metodo | Ruta | Descripcion |
|---|---|---|
| GET/POST | `/categorias` | Listar / Crear |
| GET/PUT | `/notificaciones` | Listar / Marcar leidas |
| GET/PUT | `/admin/*` | KPIs globales, vendedoras, compradores, pedidos |

### Variables de entorno (.env)

```env
APP_NAME=Mi Caserita Online API
VERSION=1.0.0
DEBUG=False
DATABASE_URL=sqlite:///./mi_caserita.db
SECRET_KEY=CLAVE_LARGA_Y_ALEATORIA   # OBLIGATORIA — sin default, falla al arrancar si falta
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=1440
REFRESH_TOKEN_EXPIRE_DAYS=30
UPLOAD_DIR=uploads
MAX_FILE_SIZE=5242880                 # 5 MB — validado en cada endpoint de foto
ALLOWED_ORIGINS=*
```

---

## 4. Frontend — `tiendita_app/`

### Estructura de carpetas

```
lib/
├── main.dart                          # ConsumerWidget — usa routerProvider
├── core/
│   ├── theme/                         # app_colors, app_radius, app_spacing,
│   │                                  # app_typography, app_theme
│   ├── router/app_router.dart         # routerProvider (Provider<GoRouter>)
│   │                                  # redirect centralizado por AuthStatus
│   ├── providers/
│   │   ├── auth_provider.dart         # AuthNotifier + AuthStatus enum
│   │   └── cart_provider.dart         # CartNotifier (carrito global)
│   └── utils/location_utils.dart      # getPunoLocation()
├── data/
│   ├── models/                        # VendedoraModel, ProductoModel, etc.
│   └── remote/api_client.dart         # Dio + mutex refresh + postUpload()
│                                      # + parseApiError() + onSessionExpired
├── shared/widgets/                    # app_button(56px), app_text_field,
│                                      # app_card(r20), app_loading(shimmers),
│                                      # bottom_navigation(NavigationBar M3),
│                                      # section_title, empty_state
└── features/
    ├── auth/presentation/pages/       # Splash(visual), Welcome(2 roles), Login(wave), Registro
    ├── vendedora/presentation/pages/  # Dashboard, Productos, Pedidos, Delivery, Reportes, Perfil
    ├── comprador/presentation/pages/  # Home, Busqueda, Tiendas, Carrito, Pedidos, Perfil, Direcciones
    ├── shared/presentation/pages/     # Notifications, ChangePassword
    └── admin/presentation/pages/      # AdminDashboard
```

### Pantallas

**Auth:** `splash_page` (solo visual, GoRouter navega) · `welcome_page` (2 roles — admin oculto) · `login_page` (wave header + logo + boton gradiente + Google UI) · `register_vendedora_page` · `register_comprador_page`.

**Vendedora (4 tabs):** dashboard (KPIs verdes + shimmer) · products (CRUD) · add_product (image_picker 1080px) · orders (tabs + pull-to-refresh) · order_detail (stepper) · delivery · reports · profile (verde) · edit_profile.

**Comprador (4 tabs):** home (RefreshIndicator + autoDispose + polling opcional) · search · all_stores (RefreshIndicator) · store_detail (RefreshIndicator) · cart (WhatsApp) · orders · order_detail (calificacion) · profile (verde, era azul) · edit_profile · addresses (CRUD).

**Compartidas/Admin:** notifications · change_password · admin_dashboard.

### Rutas GoRouter

| Ruta | Pagina |
|---|---|
| `/` | SplashPage (visual mientras se restaura sesion) |
| `/bienvenida` | WelcomePage (2 roles publicos) |
| `/login?rol=X` | LoginPage (vendedora/comprador/admin) |
| `/registro?rol=X` | RegisterPage |
| `/vendedora` `/comprador` `/admin` | Main pages (shells de 4 tabs) |
| `/notificaciones` | NotificationsPage |

El `redirect` evalua `AuthStatus`: `unknown`→`/`, `unauthenticated`→`/bienvenida`, `authenticated`→ruta del rol.

### Providers Riverpod clave

- `authProvider` → `AuthState` con `AuthStatus { unknown, authenticated, unauthenticated }`. Metodos: login, logout, changePassword, registrarVendedora/Comprador.
- `routerProvider` → `Provider<GoRouter>` con redirect + `_AuthListenable`.
- `cartProvider` / `cartCountProvider` → carrito global + badge.
- `sellerTabProvider` → tab activo SellerMainPage.
- `buyerCategoriasProvider` / `buyerTiendasProvider` / `buyerProductosProvider` → catalogo comprador (publicos, `.autoDispose`).

### Dependencias

```yaml
flutter_riverpod: ^2.6.1   hooks_riverpod: ^2.6.1   flutter_hooks: ^0.21.1
go_router: ^14.8.1         google_fonts: ^6.2.1     cached_network_image: ^3.4.1
shimmer: ^3.0.0            dio: ^5.8.0+1            flutter_secure_storage: ^9.2.4
shared_preferences: ^2.3.5 url_launcher: ^6.3.1     image_picker: ^1.1.2
intl: ^0.20.2             geolocator: ^13.0.4
```

---

## 5. Flujos clave

### Autenticacion

```
App inicia → SplashPage (animacion 1.2s)
  AuthNotifier._init() en paralelo:
    Future.wait([getToken, getRol, getNombre, getUsuarioId])  # 4 lecturas paralelas
    timeout 5s de seguridad · espera minimo 1.5s para la animacion
    estado: unknown → authenticated | unauthenticated
  _AuthListenable dispara GoRouter.redirect():
    unknown → / · authenticated → ruta del rol · unauthenticated → /bienvenida

Token expirado durante uso:
  Interceptor 401 → mutex Completer<bool> (un solo refresh aunque N llamadas fallen)
  → POST /auth/refresh-token → reintenta request
  → si falla: clearTokens() + onSessionExpired() → unauthenticated → /bienvenida

Logout: clearCart() + clearTokens() + confirm dialog → /bienvenida
```

### Pedido (comprador)

```
BuyerHomePage (pull-to-refresh / volver al tab → catalogo fresco)
  → tap tienda → StoreDetail → agregar al carrito (CartItem con whatsappNumero)
  → CartPage → direccion + metodo pago → Confirmar:
      1. POST /pedidos
      2. cartNotifier.clearCart()
      3. WhatsApp: wa.me/51{numero}?text={resumen}
      4. SnackBar honesto (verde si abrio, naranja si fallo)
```

### Imagenes

```
Subida: ImagePicker(quality:70, maxWidth:1080, maxHeight:1080)
  → MultipartFile → api.postUpload() (sendTimeout:30s)
  → Backend valida content-type + extension + MAX_FILE_SIZE (5MB)
  → escritura por chunks 256KB → foto_url = "/uploads/{uuid}.jpg"
Visualizacion: CachedNetworkImage('$baseUrl${fotoUrl}') → StaticFiles
```

---

## 6. Convenciones obligatorias

- Null safety siempre. Sin comentarios innecesarios.
- Usar `AppColors` / `AppSpacing` / `AppRadius` — nunca valores hardcodeados.
- Riverpod para estado, nunca `setState` en features.
- GoRouter para rutas principales, `Navigator.push` para sub-pantallas.
- `parseApiError(e)` en todos los catch. `CachedNetworkImage` con placeholder + errorWidget siempre.
- Separadores en callbacks: `(_, _)` no `(_, __)` (Dart 3 wildcards).
- Funciones locales sin underscore: `pickImage` no `_pickImage`.
- Subida de imagenes: usar `api.postUpload()` (no `api.post`) para timeouts correctos.
- Al hacer logout: `clearCart()` + `clearTokens()` + confirm dialog.
- `flutter analyze` debe dar **0 issues** antes de entregar.
