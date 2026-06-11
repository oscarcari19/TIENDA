# Brief de diseño — Mi Caserita Online (para Stitch)

> Documento de referencia para generar pantallas en Stitch (u otra herramienta de diseño).
> Describe **negocio, roles y todos los campos de cada pantalla**. No es documentación técnica:
> es la fuente para el diseño visual. Estado funcional → `CURRENT_STATUS.md`.

---

## 1. Contexto del negocio

**Mi Caserita Online** es una app móvil de **delivery de productos frescos de mercado** (verduras,
frutas, abarrotes) en **Puno, Perú**. Conecta a **caseras/vendedoras** de mercado con
**compradores** de su zona.

- El comprador explora tiendas cercanas y productos, arma un carrito y **confirma el pedido**.
- Al confirmar, el pedido se registra **y se abre WhatsApp** con el resumen hacia la vendedora
  (el cierre de la venta y la coordinación final ocurren por WhatsApp).
- La vendedora gestiona sus productos, recibe pedidos, cambia su estado y programa el delivery.
- Estética objetivo: moderna tipo **Rappi / Uber Eats / PedidosYa**, **Material 3**, paleta **verde**.

**Idioma:** español (es-PE). **Moneda:** Soles (S/). **Ciudad por defecto:** Puno.

---

## 2. Roles y módulos

### 🛒 Comprador (4 tabs)
| Módulo | Qué puede hacer |
|---|---|
| **Inicio** | Ver saludo, buscar, categorías, banner promo, tiendas cercanas, productos destacados, agregar al carrito con "+" |
| **Buscar** | Buscar productos y tiendas por texto |
| **Tiendas** | Listado de todas las tiendas + buscador, entrar a una tienda |
| **Carrito** | Ver ítems, ajustar cantidades, ingresar dirección/referencia, elegir método de pago, confirmar pedido (abre WhatsApp) |
| Pedidos | Ver historial de pedidos, detalle, **calificar** pedido entregado |
| Perfil | Ver perfil, editar, gestionar direcciones, notificaciones, cambiar contraseña, cerrar sesión |

### 🏪 Vendedora (4 tabs)
| Módulo | Qué puede hacer |
|---|---|
| **Dashboard** | KPIs del día (ventas, pedidos, pendientes, productos activos, calificación) |
| **Productos** | Listar, crear, editar, desactivar productos, subir foto |
| **Pedidos** | Ver pedidos recibidos por estado, ver detalle, cambiar estado |
| **Perfil** | Ver/editar datos de tienda, notificaciones, cambiar contraseña, cerrar sesión |
| Delivery | Programar fecha, hora y repartidor de un pedido |
| Reportes | KPIs del día y top de productos |

### 🛡️ Admin (oculto en bienvenida)
| Módulo | Qué puede hacer |
|---|---|
| Dashboard | KPIs globales, listados de vendedoras / compradores / pedidos |

---

## 3. Design system (para mantener coherencia visual)

### Paleta
| Token | Hex | Uso |
|---|---|---|
| primary | `#16A34A` | Color de marca, botones, acentos |
| primaryDark | `#15803D` | Hover/estados |
| primaryDeep | `#0B3D24` | Fondos oscuros |
| secondary | `#22C55E` | Gradientes |
| primaryLight | `#DCFCE7` | Fondos suaves, chips |
| background | `#F8FAFC` | Fondo de pantallas |
| surface | `#FFFFFF` | Tarjetas |
| textPrimary | `#0F172A` | Texto principal |
| textSecondary | `#64748B` | Texto secundario / hints |
| warning | `#F59E0B` | Estrellas, alertas suaves |
| error | `#EF4444` | Errores, eliminar |

**Estados de pedido (colores):** pendiente=ámbar · preparando=celeste · en_camino=violeta ·
entregado=verde · cancelado=rojo.

### Tipografía
Google Fonts **Inter**. H1 32 · H2 24 · H3 20 · Body 16 · Caption 14 · Botón 16 SemiBold.

### Componentes / formas
- Botones: alto **56px**, radio **16px**, verde sólido o gradiente.
- Tarjetas: radio **20px**, borde sutil `#E2E8F0`.
- Inputs: radio **16px**, fondo gris claro, ícono prefijo.
- Bottom sheets: radio superior **32px**.
- Chips de categoría/pago: pill redondeado, verde cuando activo.
- NavigationBar Material 3 con indicador pill verde animado.

---

## 4. Campos por pantalla

> Convenciones: `*` = obligatorio · "select" = opciones fijas · "chips" = selección horizontal.

### 4.1 Autenticación

**Splash** — solo visual (logo animado, sin campos).

**Bienvenida** — selección de rol: 2 botones grandes → **Comprador** / **Vendedora** (admin oculto).

**Login** (`?rol=comprador|vendedora|admin`)
| Campo | Tipo | Notas |
|---|---|---|
| Celular * | teléfono | 9 dígitos |
| Contraseña * | password | oculto |
| (acción) | botón | "Iniciar sesión" + link a registro + botón Google (solo UI) |

**Registro Vendedora**
| Campo | Tipo | Validación |
|---|---|---|
| Nombre completo * | texto | requerido |
| Número de celular * | teléfono | 9 dígitos (`9XXXXXXXX`) |
| Correo electrónico * | email | debe contener @ |
| WhatsApp * | teléfono | 9 dígitos |
| Nombre de tu tienda | texto | opcional |
| Contraseña * | password | mín. 6 caracteres |

**Registro Comprador**
| Campo | Tipo | Validación |
|---|---|---|
| Nombre completo * | texto | requerido |
| Número de celular * | teléfono | 9 dígitos |
| Correo | email | opcional |
| Contraseña * | password | mín. 6 caracteres |

---

### 4.2 Comprador

**Inicio (Home)**
- Cabecera: ubicación "Puno, Perú", saludo dinámico ("Buenos días, {nombre}"), avatar con inicial.
- Barra de búsqueda (campo tipo botón → abre Buscar).
- Chips de **categorías** (emoji + nombre, "Todos" primero).
- Banner promocional ("Delivery GRATIS — Productos frescos directos del mercado").
- Sección "Tiendas cercanas" (carrusel horizontal) + "Ver todas".
- Sección "Productos destacados" (grid 2 columnas).
- **Card de producto:** foto, nombre, nombre tienda, precio (S/), unidad, botón **"+"** (agrega al carrito).
- **Card de tienda:** ícono, nombre tienda, calificación (★), distancia (km), estado Abierto/Cerrado.

**Buscar**
- Campo de búsqueda (autofocus, con botón limpiar).
- Resultados en 2 secciones: **Tiendas** (con contador) y **Productos** (con contador).
- Estado vacío ("Escribe para buscar") y sin resultados.

**Todas las tiendas**
- Buscador "Buscar tienda...".
- Lista de tiendas: ícono, nombre, descripción, calificación, distancia, estado Abierto/Cerrado.

**Detalle de tienda**
- Cabecera con gradiente + nombre de tienda.
- Info: calificación ★, estado, dirección, horario (apertura–cierre), descripción.
- Lista de productos: foto, nombre, descripción, precio/unidad, control **+/−** con cantidad.
- Barra inferior: "Ver carrito (N) · S/ total" cuando hay ítems.
- Diálogo "¿Cambiar tienda?" si el carrito tiene productos de otra tienda.

**Carrito**
| Campo | Tipo | Notas |
|---|---|---|
| (lista de ítems) | — | nombre, precio × unidad, control +/− cantidad |
| Dirección de entrega * | texto | requerido para confirmar |
| Referencia | texto | opcional |
| Método de pago | chips select | **efectivo · yape · plin · tarjeta** |
| Total | display | S/ destacado |
| (acción) | botón | "Confirmar pedido" → registra + abre WhatsApp |

**Mis pedidos** — lista con: número de pedido, tienda, estado (chip de color), total, fecha.

**Detalle de pedido (comprador)**
- Datos: número, estado, tienda, fecha, método de pago, dirección/referencia.
- Lista de productos (nombre, cantidad, precio unitario, subtotal), total.
- Datos de delivery si existen (fecha, horario, repartidor).
- **Calificar** (si entregado):
| Campo | Tipo | Notas |
|---|---|---|
| Puntaje * | estrellas 1–5 | requerido |
| Comentario | texto largo | opcional |

**Perfil (comprador)** — avatar/foto, nombre, celular, total de pedidos; accesos a: editar perfil,
direcciones, notificaciones, cambiar contraseña, cerrar sesión.

**Editar perfil (comprador)**
| Campo | Tipo |
|---|---|
| Foto de perfil | imagen (opcional) |
| Nombre completo | texto |
| Correo | email |
| WhatsApp | teléfono |
| Dirección por defecto | texto |
| Referencia por defecto | texto |

**Direcciones (CRUD)** — lista de tarjetas (alias, dirección, referencia, badge "Principal", eliminar).
Bottom sheet "Nueva dirección":
| Campo | Tipo | Validación |
|---|---|---|
| Nombre / Alias * | texto | requerido (ej. Casa, Trabajo) |
| Dirección completa * | texto | requerido |
| Referencia | texto | opcional |
| Usar como principal | checkbox | — |

---

### 4.3 Vendedora

**Dashboard** — KPIs en tarjetas verdes:
- Ventas de hoy (S/), Pedidos de hoy, Pedidos pendientes, Productos activos, Calificación promedio (★).

**Productos** — lista con foto, nombre, precio/unidad, stock, estado activo; acciones editar/desactivar; FAB "Nuevo producto".

**Nuevo / Editar producto**
| Campo | Tipo | Validación / opciones |
|---|---|---|
| Foto del producto | imagen | opcional (galería, 1080px) |
| Nombre del producto * | texto | requerido |
| Precio (S/) * | número decimal | requerido |
| Unidad | select | **kg · unidad · litro · manojo · gramo** |
| Stock disponible | número decimal | opcional (default 0) |
| Descripción | texto largo (3 líneas) | opcional |

**Pedidos (vendedora)** — tabs por estado, lista con número, comprador, total, fecha, estado.
Pull-to-refresh.

**Detalle de pedido (vendedora)**
- Datos del comprador, productos, total, dirección/referencia, método de pago.
- **Cambiar estado** (select/stepper): pendiente → preparando → en_camino → entregado / cancelado.
- Acceso a programar **Delivery**.

**Delivery (programar)**
| Campo | Tipo | Validación |
|---|---|---|
| Fecha de entrega * | date picker | hoy a +30 días |
| Hora inicio * | time picker | requerido |
| Hora fin * | time picker | requerido |
| Nombre del repartidor | texto | opcional |

**Reportes** — KPIs del día + **Top 5 productos** (nombre, veces vendido).

**Perfil (vendedora)** — foto, nombre, tienda, calificación, total ventas; accesos a editar, notificaciones, cambiar contraseña, cerrar sesión.

**Editar perfil (vendedora) / datos de tienda**
| Campo | Tipo |
|---|---|
| Foto de perfil | imagen |
| Nombre completo | texto |
| WhatsApp | teléfono |
| Nombre de la tienda | texto |
| Descripción de la tienda | texto largo |
| Dirección de la tienda | texto |
| Horario apertura | hora |
| Horario cierre | hora |
| Ubicación (lat/lng) | mapa / coordenadas |
| Tienda activa | switch |

---

### 4.4 Compartidas

**Notificaciones** — lista: título, cuerpo, fecha, estado leída/no leída; marcar como leídas.

**Cambiar contraseña**
| Campo | Tipo | Validación |
|---|---|---|
| Contraseña actual * | password | requerido |
| Contraseña nueva * | password | mín. 6 caracteres |
| Confirmar nueva * | password | debe coincidir |

---

## 5. Catálogos / valores fijos (enums)

| Catálogo | Valores |
|---|---|
| **Unidades de producto** | kg · unidad · litro · manojo · gramo |
| **Métodos de pago** | efectivo · yape · plin · tarjeta |
| **Estados de pedido** | pendiente · preparando · en_camino · entregado · cancelado |
| **Roles** | comprador · vendedora · admin |
| **Categorías** | emoji + nombre (dinámicas; ej. Verduras, Frutas, Abarrotes) |
| **Calificación** | 1 a 5 estrellas + comentario opcional |

---

## 6. Notas para el diseño en Stitch

- Todas las pantallas deben usar la **paleta verde** (no azul/ámbar como color primario de un rol).
- Pantallas pensadas para **una mano**, botones grandes (56px), buen contraste (usuarias de mercado).
- El flujo estrella es **explorar → carrito → confirmar (WhatsApp)**: priorizar claridad del "+",
  del carrito y del botón "Confirmar pedido".
- Mostrar siempre estados vacíos amables (carrito vacío, sin tiendas, sin pedidos, sin direcciones).
- Indicadores de estado de pedido con **color + texto** (no solo color).
