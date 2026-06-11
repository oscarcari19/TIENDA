from fastapi import APIRouter, Depends, Query
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import Vendedora, Comprador, Pedido
from ..core.dependencies import get_current_admin
from pydantic import BaseModel
from datetime import datetime

router = APIRouter(prefix="/admin", tags=["Admin"])


class ResumenGlobal(BaseModel):
    total_vendedoras: int
    total_compradores: int
    total_pedidos: int
    pedidos_hoy: int
    ventas_totales: float


@router.get("/resumen", response_model=ResumenGlobal)
def resumen(admin=Depends(get_current_admin), db: Session = Depends(get_db)):
    hoy = datetime.utcnow().date().isoformat()
    return ResumenGlobal(
        total_vendedoras=db.query(Vendedora).count(),
        total_compradores=db.query(Comprador).count(),
        total_pedidos=db.query(Pedido).count(),
        pedidos_hoy=db.query(Pedido).filter(Pedido.creado_en >= hoy).count(),
        ventas_totales=sum(float(p.total) for p in db.query(Pedido).filter(Pedido.estado == "entregado").all()),
    )


@router.get("/vendedoras")
def listar_vendedoras(activa: bool | None = Query(None), admin=Depends(get_current_admin), db: Session = Depends(get_db)):
    q = db.query(Vendedora)
    if activa is not None:
        q = q.filter(Vendedora.esta_activa == activa)
    return [{"id": v.id, "nombre_completo": v.nombre_completo, "celular": v.celular, "esta_activa": v.esta_activa, "nombre_tienda": v.nombre_tienda, "creado_en": v.creado_en} for v in q.all()]


@router.put("/vendedoras/{vid}/toggle")
def toggle_vendedora(vid: str, admin=Depends(get_current_admin), db: Session = Depends(get_db)):
    v = db.get(Vendedora, vid)
    if not v:
        from fastapi import HTTPException
        raise HTTPException(404, "No encontrada")
    v.esta_activa = not v.esta_activa
    db.commit()
    return {"id": v.id, "esta_activa": v.esta_activa}


@router.get("/compradores")
def listar_compradores(admin=Depends(get_current_admin), db: Session = Depends(get_db)):
    return [{"id": c.id, "nombre_completo": c.nombre_completo, "celular": c.celular, "total_pedidos": c.total_pedidos, "creado_en": c.creado_en} for c in db.query(Comprador).all()]


@router.get("/pedidos")
def listar_pedidos(estado: str | None = Query(None), admin=Depends(get_current_admin), db: Session = Depends(get_db)):
    q = db.query(Pedido)
    if estado:
        q = q.filter(Pedido.estado == estado)
    pedidos = q.order_by(Pedido.creado_en.desc()).limit(100).all()
    return [{"id": p.id, "numero_pedido": p.numero_pedido, "estado": p.estado, "total": float(p.total), "creado_en": p.creado_en} for p in pedidos]
