from fastapi import APIRouter, Depends, Query, HTTPException
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import Pedido, DetallePedido, Producto, Vendedora, Comprador, Calificacion, Notificacion
from ..schemas.pedido import PedidoCreate, PedidoOut, EstadoUpdate, DeliveryUpdate, CalificarPedido
from ..core.dependencies import get_current_vendedora, get_current_comprador
from datetime import datetime, timezone
import random, string

router = APIRouter(prefix="/pedidos", tags=["Pedidos"])


def _num():
    return "#" + "".join(random.choices(string.digits, k=5))


def _enrich(p: Pedido) -> PedidoOut:
    out = PedidoOut.model_validate(p)
    out.nombre_comprador = p.comprador.nombre_completo if p.comprador else None
    out.nombre_vendedora = p.vendedora.nombre_completo if p.vendedora else None
    out.nombre_tienda = p.vendedora.nombre_tienda if p.vendedora else None
    out.total = float(p.total)
    for d in out.detalles:
        d.precio_unitario = float(d.precio_unitario)
        d.subtotal = float(d.subtotal)
    return out


@router.post("", response_model=PedidoOut, status_code=201)
def crear_pedido(body: PedidoCreate, comprador: Comprador = Depends(get_current_comprador), db: Session = Depends(get_db)):
    total = 0.0
    detalles = []
    for item in body.items:
        prod = db.get(Producto, item.producto_id)
        if not prod or not prod.esta_activo:
            raise HTTPException(400, f"Producto {item.producto_id} no disponible")
        subtotal = float(prod.precio) * item.cantidad
        total += subtotal
        detalles.append(DetallePedido(
            producto_id=prod.id,
            nombre_producto=prod.nombre,
            precio_unitario=float(prod.precio),
            cantidad=item.cantidad,
            subtotal=subtotal,
        ))
        prod.veces_vendido += 1

    pedido = Pedido(
        numero_pedido=_num(),
        comprador_id=comprador.id,
        vendedora_id=body.vendedora_id,
        metodo_pago=body.metodo_pago,
        total=total,
        direccion_entrega=body.direccion_entrega,
        referencia=body.referencia,
        lat_entrega=body.lat_entrega,
        lng_entrega=body.lng_entrega,
        notas=body.notas,
        detalles=detalles,
    )
    comprador.total_pedidos += 1
    db.add(pedido)

    notif = Notificacion(
        usuario_id=body.vendedora_id,
        rol="vendedora",
        titulo="Nuevo pedido",
        cuerpo=f"Tienes un nuevo pedido de {comprador.nombre_completo}",
    )
    db.add(notif)
    db.commit()
    db.refresh(pedido)
    return _enrich(pedido)



@router.get("/vendedora", response_model=list[PedidoOut])
def pedidos_vendedora(estado: str | None = Query(None), vendedora: Vendedora = Depends(get_current_vendedora), db: Session = Depends(get_db)):
    q = db.query(Pedido).filter(Pedido.vendedora_id == vendedora.id)
    if estado:
        q = q.filter(Pedido.estado == estado)
    return [_enrich(p) for p in q.order_by(Pedido.creado_en.desc()).all()]


@router.get("/comprador", response_model=list[PedidoOut])
def pedidos_comprador(estado: str | None = Query(None), comprador: Comprador = Depends(get_current_comprador), db: Session = Depends(get_db)):
    q = db.query(Pedido).filter(Pedido.comprador_id == comprador.id)
    if estado:
        q = q.filter(Pedido.estado == estado)
    return [_enrich(p) for p in q.order_by(Pedido.creado_en.desc()).all()]


@router.get("/{pedido_id}", response_model=PedidoOut)
def get_pedido(pedido_id: str, db: Session = Depends(get_db)):
    p = db.get(Pedido, pedido_id)
    if not p:
        raise HTTPException(404, "Pedido no encontrado")
    return _enrich(p)


@router.put("/{pedido_id}/estado", response_model=PedidoOut)
def cambiar_estado(pedido_id: str, body: EstadoUpdate, vendedora: Vendedora = Depends(get_current_vendedora), db: Session = Depends(get_db)):
    p = db.get(Pedido, pedido_id)
    if not p or p.vendedora_id != vendedora.id:
        raise HTTPException(404, "Pedido no encontrado")
    p.estado = body.estado
    if body.estado == "entregado":
        vendedora.total_ventas = float(vendedora.total_ventas) + float(p.total)
    notif = Notificacion(
        usuario_id=p.comprador_id, rol="comprador",
        titulo="Estado de tu pedido",
        cuerpo=f"Tu pedido {p.numero_pedido} ahora está: {body.estado}",
    )
    db.add(notif)
    db.commit()
    db.refresh(p)
    return _enrich(p)


@router.put("/{pedido_id}/delivery", response_model=PedidoOut)
def programar_delivery(pedido_id: str, body: DeliveryUpdate, vendedora: Vendedora = Depends(get_current_vendedora), db: Session = Depends(get_db)):
    p = db.get(Pedido, pedido_id)
    if not p or p.vendedora_id != vendedora.id:
        raise HTTPException(404, "Pedido no encontrado")
    p.fecha_entrega_prog = body.fecha_entrega_prog
    p.hora_inicio = body.hora_inicio
    p.hora_fin = body.hora_fin
    p.repartidor_nombre = body.repartidor_nombre
    db.commit()
    db.refresh(p)
    return _enrich(p)


@router.post("/{pedido_id}/calificar", response_model=PedidoOut)
def calificar(pedido_id: str, body: CalificarPedido, comprador: Comprador = Depends(get_current_comprador), db: Session = Depends(get_db)):
    p = db.get(Pedido, pedido_id)
    if not p or p.comprador_id != comprador.id:
        raise HTTPException(404, "Pedido no encontrado")
    if p.estado != "entregado":
        raise HTTPException(400, "Solo se pueden calificar pedidos entregados")
    if not 1 <= body.puntaje <= 5:
        raise HTTPException(400, "Puntaje debe ser entre 1 y 5")
    p.calificacion = body.puntaje
    cal = Calificacion(
        pedido_id=p.id,
        comprador_id=comprador.id,
        vendedora_id=p.vendedora_id,
        puntaje=body.puntaje,
        comentario=body.comentario,
    )
    db.add(cal)
    vendedora = db.get(Vendedora, p.vendedora_id)
    all_cals = db.query(Calificacion).filter(Calificacion.vendedora_id == p.vendedora_id).all()
    total = sum(c.puntaje for c in all_cals) + body.puntaje
    vendedora.calificacion_prom = round(total / (len(all_cals) + 1), 2)
    db.commit()
    db.refresh(p)
    return _enrich(p)
