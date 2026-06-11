const pptxgen = require("pptxgenjs");
const React = require("react");
const ReactDOMServer = require("react-dom/server");
const sharp = require("sharp");
const fa = require("react-icons/fa");

// ---------- Paleta (verde mercado fresco, marca Mi Caserita) ----------
const GREEN = "16A34A";
const GREEN2 = "22C55E";
const DARK = "0B3D24";   // verde bosque profundo
const TINT = "DCFCE7";   // verde claro
const BG = "FFFFFF";
const SOFT = "F8FAFC";
const TEXT = "0F172A";
const MUTED = "64748B";
const AMBER = "F59E0B";
const BORDER = "E2E8F0";
const WHITE = "FFFFFF";

const HEAD = "Trebuchet MS";
const BODY = "Calibri";
const LOGO = "E:\\TIENDITA\\tiendita_app\\logo.png";

// ---------- Helpers de íconos ----------
function svg(IconComponent, color, size = 256) {
  return ReactDOMServer.renderToStaticMarkup(
    React.createElement(IconComponent, { color, size: String(size) })
  );
}
async function icon(IconComponent, color) {
  const buf = await sharp(Buffer.from(svg(IconComponent, color))).png().toBuffer();
  return "image/png;base64," + buf.toString("base64");
}

const mkShadow = () => ({ type: "outer", color: "000000", blur: 8, offset: 3, angle: 135, opacity: 0.12 });

let pres = new pptxgen();
pres.layout = "LAYOUT_16x9"; // 10 x 5.625
pres.author = "Mi Caserita Online";
pres.title = "Mi Caserita Online — Presentación";

// ---------- Helpers de layout ----------
function pageHeader(slide, kicker, title) {
  slide.background = { color: BG };
  slide.addText(kicker.toUpperCase(), {
    x: 0.6, y: 0.4, w: 9, h: 0.3, fontFace: BODY, fontSize: 12, bold: true,
    color: GREEN, charSpacing: 2, margin: 0,
  });
  slide.addText(title, {
    x: 0.6, y: 0.68, w: 9, h: 0.7, fontFace: HEAD, fontSize: 30, bold: true,
    color: TEXT, margin: 0,
  });
}

function iconCircle(slide, x, y, d, fill, iconData) {
  slide.addShape(pres.shapes.OVAL, { x, y, w: d, h: d, fill: { color: fill } });
  const pad = d * 0.26;
  slide.addImage({ data: iconData, x: x + pad, y: y + pad, w: d - 2 * pad, h: d - 2 * pad });
}

async function main() {
  // Pre-render de íconos
  const I = {
    store: await icon(fa.FaStore, "#" + WHITE),
    cart: await icon(fa.FaShoppingBasket, "#" + WHITE),
    admin: await icon(fa.FaUserShield, "#" + WHITE),
    mobile: await icon(fa.FaMobileAlt, "#" + WHITE),
    server: await icon(fa.FaServer, "#" + WHITE),
    db: await icon(fa.FaDatabase, "#" + WHITE),
    whatsapp: await icon(fa.FaWhatsapp, "#" + WHITE),
    gps: await icon(fa.FaMapMarkerAlt, "#" + WHITE),
    camera: await icon(fa.FaCamera, "#" + WHITE),
    cloud: await icon(fa.FaCloud, "#" + WHITE),
    box: await icon(fa.FaBoxOpen, "#" + WHITE),
    lock: await icon(fa.FaLock, "#" + WHITE),
    key: await icon(fa.FaKey, "#" + WHITE),
    shield: await icon(fa.FaShieldAlt, "#" + WHITE),
    check: await icon(fa.FaCheckCircle, "#" + WHITE),
    leaf: await icon(fa.FaLeaf, "#" + WHITE),
    money: await icon(fa.FaMoneyBillWave, "#" + WHITE),
    warn: await icon(fa.FaExclamationTriangle, "#" + WHITE),
    bolt: await icon(fa.FaBolt, "#" + WHITE),
    code: await icon(fa.FaCode, "#" + WHITE),
    greenLeaf: await icon(fa.FaLeaf, "#" + GREEN),
  };

  // ============ SLIDE 1 — Portada ============
  {
    const s = pres.addSlide();
    s.background = { color: DARK };
    // textura suave: óvalos translúcidos
    s.addShape(pres.shapes.OVAL, { x: 7.4, y: -1.6, w: 4.5, h: 4.5, fill: { color: GREEN, transparency: 75 } });
    s.addShape(pres.shapes.OVAL, { x: -1.3, y: 3.4, w: 3.8, h: 3.8, fill: { color: GREEN2, transparency: 80 } });

    // logo en círculo blanco
    s.addShape(pres.shapes.OVAL, { x: 4.27, y: 0.7, w: 1.45, h: 1.45, fill: { color: WHITE }, shadow: mkShadow() });
    s.addImage({ path: LOGO, x: 4.46, y: 0.89, w: 1.07, h: 1.07, rounding: true, sizing: { type: "cover", w: 1.07, h: 1.07 } });

    s.addText("Mi Caserita Online", {
      x: 0.5, y: 2.45, w: 9, h: 0.8, align: "center", fontFace: HEAD, fontSize: 44, bold: true, color: WHITE, margin: 0,
    });
    s.addText("Del mercado de Puno, directo a tu casa", {
      x: 0.5, y: 3.3, w: 9, h: 0.5, align: "center", fontFace: BODY, fontSize: 18, color: TINT, margin: 0,
    });

    // chip inferior
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 3.05, y: 4.25, w: 3.9, h: 0.5, fill: { color: GREEN }, rectRadius: 0.25 });
    s.addText("Plataforma móvil  •  Android e iOS", {
      x: 3.05, y: 4.25, w: 3.9, h: 0.5, align: "center", valign: "middle", fontFace: BODY, fontSize: 13, bold: true, color: WHITE, margin: 0,
    });
    s.addText("Presentado por: ______________________", {
      x: 0.5, y: 5.0, w: 9, h: 0.35, align: "center", fontFace: BODY, fontSize: 12, color: "9CC5AE", margin: 0,
    });
  }

  // ============ SLIDE 2 — Problema y solución ============
  {
    const s = pres.addSlide();
    pageHeader(s, "El punto de partida", "El problema y nuestra solución");

    const cardY = 1.7, cardW = 4.25, cardH = 3.2;
    // Problema
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: cardY, w: cardW, h: cardH, fill: { color: SOFT }, line: { color: BORDER, width: 1 }, rectRadius: 0.12, shadow: mkShadow() });
    iconCircle(s, 0.95, cardY + 0.32, 0.85, AMBER, I.warn);
    s.addText("El problema", { x: 1.95, y: cardY + 0.42, w: 2.7, h: 0.6, fontFace: HEAD, fontSize: 18, bold: true, color: TEXT, valign: "middle", margin: 0 });
    s.addText([
      { text: "Las caseritas venden solo en su puesto físico", options: { bullet: true, breakLine: true } },
      { text: "Llegan a pocos clientes nuevos", options: { bullet: true, breakLine: true } },
      { text: "Los pedidos por teléfono son desordenados", options: { bullet: true } },
    ], { x: 0.95, y: cardY + 1.35, w: cardW - 0.6, h: 1.7, fontFace: BODY, fontSize: 14.5, color: MUTED, paraSpaceAfter: 8, margin: 0 });

    // Solución
    const sx = 5.15;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: sx, y: cardY, w: cardW, h: cardH, fill: { color: TINT }, line: { color: GREEN2, width: 1 }, rectRadius: 0.12, shadow: mkShadow() });
    iconCircle(s, sx + 0.35, cardY + 0.32, 0.85, GREEN, I.leaf);
    s.addText("La solución", { x: sx + 1.35, y: cardY + 0.42, w: 2.7, h: 0.6, fontFace: HEAD, fontSize: 18, bold: true, color: TEXT, valign: "middle", margin: 0 });
    s.addText([
      { text: "Una app que muestra sus productos a todo Puno", options: { bullet: true, breakLine: true } },
      { text: "Pedidos ordenados con delivery programado", options: { bullet: true, breakLine: true } },
      { text: "Conexión directa por WhatsApp", options: { bullet: true } },
    ], { x: sx + 0.35, y: cardY + 1.35, w: cardW - 0.6, h: 1.7, fontFace: BODY, fontSize: 14.5, color: "166534", paraSpaceAfter: 8, margin: 0 });
  }

  // ============ SLIDE 3 — Cómo funciona (4 pasos) ============
  {
    const s = pres.addSlide();
    pageHeader(s, "El recorrido", "¿Cómo funciona? En 4 pasos");

    const steps = [
      { n: "1", t: "Publica", d: "La vendedora sube sus productos con foto y precio" },
      { n: "2", t: "Elige", d: "El comprador ve tiendas cercanas y arma su carrito" },
      { n: "3", t: "Pide", d: "Confirma su pedido desde la app en segundos" },
      { n: "4", t: "Recibe", d: "Coordina la entrega por WhatsApp automático" },
    ];
    const cw = 2.1, gap = 0.27, startX = 0.6, y = 1.95, h = 2.7;
    steps.forEach((st, i) => {
      const x = startX + i * (cw + gap);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: cw, h, fill: { color: BG }, line: { color: BORDER, width: 1 }, rectRadius: 0.1, shadow: mkShadow() });
      s.addShape(pres.shapes.OVAL, { x: x + cw / 2 - 0.42, y: y + 0.3, w: 0.84, h: 0.84, fill: { color: i % 2 === 0 ? GREEN : GREEN2 } });
      s.addText(st.n, { x: x + cw / 2 - 0.42, y: y + 0.3, w: 0.84, h: 0.84, align: "center", valign: "middle", fontFace: HEAD, fontSize: 30, bold: true, color: WHITE, margin: 0 });
      s.addText(st.t, { x: x + 0.15, y: y + 1.3, w: cw - 0.3, h: 0.4, align: "center", fontFace: HEAD, fontSize: 17, bold: true, color: TEXT, margin: 0 });
      s.addText(st.d, { x: x + 0.18, y: y + 1.72, w: cw - 0.36, h: 0.85, align: "center", fontFace: BODY, fontSize: 12.5, color: MUTED, margin: 0 });
      if (i < 3) {
        s.addText("→", { x: x + cw - 0.02, y: y + h / 2 - 0.35, w: gap + 0.04, h: 0.7, align: "center", valign: "middle", fontFace: HEAD, fontSize: 24, bold: true, color: GREEN, margin: 0 });
      }
    });
  }

  // ============ SLIDE 4 — Tres tipos de usuarios ============
  {
    const s = pres.addSlide();
    pageHeader(s, "Para quién es", "¿Quiénes usan la app?");

    const roles = [
      { ic: I.store, c: GREEN, t: "Vendedora", d: "Publica sus productos, recibe pedidos y programa las entregas. Es la caserita del mercado." },
      { ic: I.cart, c: GREEN2, t: "Comprador", d: "Busca tiendas, agrega productos al carrito y hace su pedido sin salir de casa." },
      { ic: I.admin, c: DARK, t: "Administrador", d: "Supervisa todo: vendedoras, compradores y pedidos. Mantiene la plataforma sana." },
    ];
    const cw = 2.9, gap = 0.3, startX = 0.6, y = 1.8, h = 3.1;
    roles.forEach((r, i) => {
      const x = startX + i * (cw + gap);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: cw, h, fill: { color: BG }, line: { color: BORDER, width: 1 }, rectRadius: 0.12, shadow: mkShadow() });
      iconCircle(s, x + cw / 2 - 0.55, y + 0.35, 1.1, r.c, r.ic);
      s.addText(r.t, { x: x + 0.2, y: y + 1.6, w: cw - 0.4, h: 0.45, align: "center", fontFace: HEAD, fontSize: 19, bold: true, color: TEXT, margin: 0 });
      s.addText(r.d, { x: x + 0.28, y: y + 2.08, w: cw - 0.56, h: 0.9, align: "center", fontFace: BODY, fontSize: 13, color: MUTED, margin: 0 });
    });
  }

  // ============ SLIDE 5 — Tecnología explicada fácil ============
  {
    const s = pres.addSlide();
    pageHeader(s, "Lo técnico, sin complicaciones", "La tecnología, explicada fácil");
    s.addText("Toda app tiene 3 partes que trabajan juntas, como un restaurante:", {
      x: 0.6, y: 1.45, w: 9, h: 0.4, fontFace: BODY, fontSize: 15, italic: true, color: MUTED, margin: 0,
    });

    const parts = [
      { ic: I.mobile, c: GREEN, t: "La App", s2: "Lo que ves", d: "El celular: pantallas, botones y fotos. Es la cara visible, el mesero que te atiende." },
      { ic: I.server, c: GREEN2, t: "El Servidor", s2: "El cerebro", d: "Recibe y procesa todo: guarda pedidos y valida usuarios. Es la cocina que prepara." },
      { ic: I.db, c: DARK, t: "Base de datos", s2: "La memoria", d: "Guarda todo: usuarios, productos y pedidos. Es la despensa que nunca olvida nada." },
    ];
    const cw = 2.9, gap = 0.3, startX = 0.6, y = 2.0, h = 3.0;
    parts.forEach((p, i) => {
      const x = startX + i * (cw + gap);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: cw, h, fill: { color: SOFT }, line: { color: BORDER, width: 1 }, rectRadius: 0.12, shadow: mkShadow() });
      iconCircle(s, x + 0.3, y + 0.35, 1.0, p.c, p.ic);
      s.addText(p.t, { x: x + 1.4, y: y + 0.42, w: cw - 1.5, h: 0.4, fontFace: HEAD, fontSize: 18, bold: true, color: TEXT, margin: 0 });
      s.addText(p.s2, { x: x + 1.4, y: y + 0.86, w: cw - 1.5, h: 0.35, fontFace: BODY, fontSize: 13, bold: true, color: p.c === DARK ? GREEN : p.c, margin: 0 });
      s.addText(p.d, { x: x + 0.3, y: y + 1.55, w: cw - 0.6, h: 1.25, fontFace: BODY, fontSize: 13, color: MUTED, margin: 0 });
    });
  }

  // ============ SLIDE 6 — Con qué está construida ============
  {
    const s = pres.addSlide();
    pageHeader(s, "Las herramientas", "¿Con qué está construida?");

    const rows = [
      { ic: I.mobile, c: GREEN, t: "Flutter", d: "Crea la app para Android y iPhone con un solo código. Tecnología de Google." },
      { ic: I.bolt, c: GREEN2, t: "FastAPI  (Python)", d: "El servidor que conecta todo. Moderno, rápido y muy usado en el mundo." },
      { ic: I.db, c: DARK, t: "SQLite", d: "La base de datos donde se guarda de forma segura toda la información." },
    ];
    const y0 = 1.7, rh = 0.92, gap = 0.18, x = 0.6, w = 8.8;
    rows.forEach((r, i) => {
      const y = y0 + i * (rh + gap);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w, h: rh, fill: { color: BG }, line: { color: BORDER, width: 1 }, rectRadius: 0.1, shadow: mkShadow() });
      iconCircle(s, x + 0.22, y + 0.16, 0.6, r.c, r.ic);
      s.addText(r.t, { x: x + 1.0, y: y + 0.12, w: 2.6, h: rh - 0.24, valign: "middle", fontFace: HEAD, fontSize: 17, bold: true, color: TEXT, margin: 0 });
      s.addText(r.d, { x: x + 3.6, y: y + 0.12, w: w - 3.8, h: rh - 0.24, valign: "middle", fontFace: BODY, fontSize: 13.5, color: MUTED, margin: 0 });
    });
    s.addText("+  También usa el WhatsApp, el GPS y la cámara del propio celular.", {
      x: 0.6, y: 5.02, w: 8.8, h: 0.35, align: "center", fontFace: BODY, fontSize: 13, italic: true, bold: true, color: GREEN, margin: 0,
    });
  }

  // ============ SLIDE 7 — Dónde vive (nube + Docker) ============
  {
    const s = pres.addSlide();
    pageHeader(s, "El hogar de la app", "¿Dónde vive? En la nube, lista 24/7");

    const cardY = 1.75, cw = 4.25, ch = 3.1;
    // Nube
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 0.6, y: cardY, w: cw, h: ch, fill: { color: TINT }, line: { color: GREEN2, width: 1 }, rectRadius: 0.12, shadow: mkShadow() });
    iconCircle(s, 0.6 + cw / 2 - 0.55, cardY + 0.3, 1.1, GREEN, I.cloud);
    s.addText("Un servidor en internet", { x: 0.7, y: cardY + 1.55, w: cw - 0.2, h: 0.4, align: "center", fontFace: HEAD, fontSize: 17, bold: true, color: TEXT, margin: 0 });
    s.addText("Está encendido todo el día, todos los días. Cualquiera puede usar la app desde su casa, sin importar dónde esté.", { x: 0.85, y: cardY + 2.0, w: cw - 0.5, h: 1.0, align: "center", fontFace: BODY, fontSize: 13.5, color: "166534", margin: 0 });

    // Docker
    const dx = 5.15;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: dx, y: cardY, w: cw, h: ch, fill: { color: SOFT }, line: { color: BORDER, width: 1 }, rectRadius: 0.12, shadow: mkShadow() });
    iconCircle(s, dx + cw / 2 - 0.55, cardY + 0.3, 1.1, DARK, I.box);
    s.addText("Docker: una caja sellada", { x: dx + 0.1, y: cardY + 1.55, w: cw - 0.2, h: 0.4, align: "center", fontFace: HEAD, fontSize: 17, bold: true, color: TEXT, margin: 0 });
    s.addText("Empaca el servidor con todo lo que necesita. Así funciona igual en cualquier computadora, sin sorpresas ni fallas.", { x: dx + 0.35, y: cardY + 2.0, w: cw - 0.5, h: 1.0, align: "center", fontFace: BODY, fontSize: 13.5, color: MUTED, margin: 0 });
  }

  // ============ SLIDE 8 — Funciones especiales (2x2) ============
  {
    const s = pres.addSlide();
    pageHeader(s, "Lo que la distingue", "Funciones que la hacen especial");

    const feats = [
      { ic: I.whatsapp, c: GREEN, t: "WhatsApp automático", d: "El pedido llega listo y ordenado al chat de la vendedora." },
      { ic: I.gps, c: GREEN2, t: "Tiendas cercanas", d: "El GPS muestra los puestos más cerca del comprador." },
      { ic: I.camera, c: AMBER, t: "Fotos de productos", d: "Cada producto se ve con su imagen real y apetecible." },
      { ic: I.cart, c: DARK, t: "Carrito de compras", d: "Agrega, quita y suma productos como en cualquier tienda online." },
    ];
    const cw = 4.25, ch = 1.45, gx = 0.6, gy = 1.7, gapX = 0.3, gapY = 0.25;
    feats.forEach((f, i) => {
      const col = i % 2, row = Math.floor(i / 2);
      const x = gx + col * (cw + gapX), y = gy + row * (ch + gapY);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: cw, h: ch, fill: { color: BG }, line: { color: BORDER, width: 1 }, rectRadius: 0.1, shadow: mkShadow() });
      iconCircle(s, x + 0.25, y + ch / 2 - 0.45, 0.9, f.c, f.ic);
      s.addText(f.t, { x: x + 1.35, y: y + 0.22, w: cw - 1.55, h: 0.4, fontFace: HEAD, fontSize: 16.5, bold: true, color: TEXT, margin: 0 });
      s.addText(f.d, { x: x + 1.35, y: y + 0.62, w: cw - 1.55, h: 0.7, fontFace: BODY, fontSize: 12.5, color: MUTED, margin: 0 });
    });
  }

  // ============ SLIDE 9 — Seguridad (2x2) ============
  {
    const s = pres.addSlide();
    pageHeader(s, "Confianza y protección", "¿Es segura?");

    const items = [
      { ic: I.key, t: "Contraseñas cifradas", d: "Se guardan codificadas. Nadie puede leerlas, ni nosotros." },
      { ic: I.lock, t: "Sesión protegida", d: "La sesión se cierra sola si detecta algún riesgo." },
      { ic: I.check, t: "Datos validados", d: "Revisa que la información ingresada sea correcta y real." },
      { ic: I.shield, t: "Servidor blindado", d: "Limita los intentos para frenar ataques automáticos." },
    ];
    const cw = 4.25, ch = 1.45, gx = 0.6, gy = 1.7, gapX = 0.3, gapY = 0.25;
    items.forEach((f, i) => {
      const col = i % 2, row = Math.floor(i / 2);
      const x = gx + col * (cw + gapX), y = gy + row * (ch + gapY);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: cw, h: ch, fill: { color: SOFT }, line: { color: BORDER, width: 1 }, rectRadius: 0.1, shadow: mkShadow() });
      iconCircle(s, x + 0.25, y + ch / 2 - 0.45, 0.9, i % 2 === 0 ? GREEN : GREEN2, f.ic);
      s.addText(f.t, { x: x + 1.35, y: y + 0.22, w: cw - 1.55, h: 0.4, fontFace: HEAD, fontSize: 16.5, bold: true, color: TEXT, margin: 0 });
      s.addText(f.d, { x: x + 1.35, y: y + 0.62, w: cw - 1.55, h: 0.7, fontFace: BODY, fontSize: 12.5, color: MUTED, margin: 0 });
    });
  }

  // ============ SLIDE 10 — El proyecto en números ============
  {
    const s = pres.addSlide();
    pageHeader(s, "Resultados", "El proyecto en números");

    const stats = [
      { n: "44", l: "funciones en el servidor" },
      { n: "30+", l: "pantallas en la app" },
      { n: "3", l: "tipos de usuario" },
      { n: "10", l: "tablas de información" },
    ];
    const cw = 2.1, gap = 0.27, startX = 0.6, y = 1.95, h = 2.5;
    stats.forEach((st, i) => {
      const x = startX + i * (cw + gap);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: cw, h, fill: { color: i % 2 === 0 ? GREEN : DARK }, rectRadius: 0.12, shadow: mkShadow() });
      s.addText(st.n, { x: x + 0.1, y: y + 0.45, w: cw - 0.2, h: 1.0, align: "center", fontFace: HEAD, fontSize: 54, bold: true, color: WHITE, margin: 0 });
      s.addText(st.l, { x: x + 0.2, y: y + 1.55, w: cw - 0.4, h: 0.8, align: "center", fontFace: BODY, fontSize: 13, color: TINT, margin: 0 });
    });
    s.addText("Un sistema completo y funcionando, listo para crecer.", {
      x: 0.6, y: 4.75, w: 8.8, h: 0.4, align: "center", fontFace: BODY, fontSize: 14, italic: true, bold: true, color: GREEN, margin: 0,
    });
  }

  // ============ SLIDE 11 — Cierre ============
  {
    const s = pres.addSlide();
    s.background = { color: DARK };
    s.addShape(pres.shapes.OVAL, { x: -1.4, y: -1.5, w: 4.2, h: 4.2, fill: { color: GREEN, transparency: 78 } });
    s.addShape(pres.shapes.OVAL, { x: 7.8, y: 3.0, w: 4.0, h: 4.0, fill: { color: GREEN2, transparency: 82 } });

    s.addShape(pres.shapes.OVAL, { x: 4.45, y: 0.55, w: 1.1, h: 1.1, fill: { color: WHITE } });
    s.addImage({ path: LOGO, x: 4.6, y: 0.7, w: 0.8, h: 0.8, rounding: true, sizing: { type: "cover", w: 0.8, h: 0.8 } });

    s.addText("Mi Caserita Online", { x: 0.5, y: 1.75, w: 9, h: 0.7, align: "center", fontFace: HEAD, fontSize: 40, bold: true, color: WHITE, margin: 0 });
    s.addText("Tecnología simple para un mercado de toda la vida", { x: 0.5, y: 2.5, w: 9, h: 0.4, align: "center", fontFace: BODY, fontSize: 16, italic: true, color: TINT, margin: 0 });

    // Lo que viene
    s.addText("LO QUE VIENE", { x: 0.5, y: 3.2, w: 9, h: 0.3, align: "center", fontFace: BODY, fontSize: 12, bold: true, color: GREEN2, charSpacing: 2, margin: 0 });
    const next = ["Notificaciones push", "Certificado de seguridad (HTTPS)", "Publicación en Play Store"];
    const cw = 2.75, gap = 0.25, startX = (10 - (cw * 3 + gap * 2)) / 2, y = 3.55;
    next.forEach((t, i) => {
      const x = startX + i * (cw + gap);
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x, y, w: cw, h: 0.6, fill: { color: WHITE, transparency: 88 }, line: { color: GREEN2, width: 1 }, rectRadius: 0.3 });
      s.addText(t, { x, y, w: cw, h: 0.6, align: "center", valign: "middle", fontFace: BODY, fontSize: 12.5, bold: true, color: WHITE, margin: 0 });
    });

    s.addText("¡Gracias!", { x: 0.5, y: 4.55, w: 9, h: 0.6, align: "center", fontFace: HEAD, fontSize: 26, bold: true, color: WHITE, margin: 0 });
  }

  await pres.writeFile({ fileName: "E:\\TIENDITA\\ppt\\Mi_Caserita_Online.pptx" });
  console.log("OK: PPTX generado");
}

main().catch((e) => { console.error(e); process.exit(1); });
