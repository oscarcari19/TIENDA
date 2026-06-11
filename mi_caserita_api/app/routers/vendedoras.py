from fastapi import APIRouter, Depends, Query, UploadFile, File, HTTPException
from sqlalchemy.orm import Session
from sqlalchemy import func
from datetime import date, datetime, timezone
from ..database import get_db
from ..models import Vendedora, Pedido, Producto
from ..schemas.vendedora import VendedoraOut, VendedoraUpdate, VendedoraCercana, ReporteVendedora
from ..core.dependencies import get_current_vendedora
from ..core.config import settings
import math, os, uuid, aiofiles

router = APIRouter(prefix="/vendedoras", tags=["Vendedoras"])

_ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}
_ALLOWED_EXTENSIONS = {"jpg", "jpeg", "png", "webp"}
_CHUNK_SIZE = 256 * 1024  # 256 KB


@router.get("/perfil", response_model=VendedoraOut)
def get_perfil(vendedora: Vendedora = Depends(get_current_vendedora)):
    return vendedora


@router.put("/perfil", response_model=VendedoraOut)
def update_perfil(
    body: VendedoraUpdate,
    vendedora: Vendedora = Depends(get_current_vendedora),
    db: Session = Depends(get_db),
):
    for field, val in body.model_dump(exclude_none=True).items():
        setattr(vendedora, field, val)
    vendedora.actualizado_en = datetime.now(timezone.utc)
    db.commit()
    db.refresh(vendedora)
    return vendedora


@router.get("/reportes", response_model=ReporteVendedora)
def get_reportes(
    vendedora: Vendedora = Depends(get_current_vendedora),
    db: Session = Depends(get_db),
):
    hoy = date.today().isoformat()
    pedidos_hoy = db.query(Pedido).filter(
        Pedido.vendedora_id == vendedora.id,
        Pedido.creado_en >= hoy,
    ).all()
    ventas_hoy = sum(float(p.total) for p in pedidos_hoy if p.estado == "entregado")
    pendientes = db.query(Pedido).filter(
        Pedido.vendedora_id == vendedora.id,
        Pedido.estado == "pendiente",
    ).count()
    activos = db.query(Producto).filter(
        Producto.vendedora_id == vendedora.id,
        Producto.esta_activo == True,  # noqa: E712
    ).count()
    top = db.query(Producto).filter(
        Producto.vendedora_id == vendedora.id,
    ).order_by(Producto.veces_vendido.desc()).limit(5).all()
    return ReporteVendedora(
        ventas_hoy=ventas_hoy,
        pedidos_hoy=len(pedidos_hoy),
        pedidos_pendientes=pendientes,
        productos_activos=activos,
        calificacion_prom=vendedora.calificacion_prom,
        top_productos=[
            {"id": p.id, "nombre": p.nombre, "veces_vendido": p.veces_vendido}
            for p in top
        ],
    )


@router.post("/perfil/foto", response_model=VendedoraOut)
async def subir_foto_perfil(
    foto: UploadFile = File(...),
    vendedora: Vendedora = Depends(get_current_vendedora),
    db: Session = Depends(get_db),
):
    if foto.content_type not in _ALLOWED_CONTENT_TYPES:
        raise HTTPException(400, "Solo se permiten imágenes JPG, PNG o WebP")

    raw_ext = (foto.filename or "").rsplit(".", 1)[-1].lower()
    ext = raw_ext if raw_ext in _ALLOWED_EXTENSIONS else "jpg"

    os.makedirs(settings.UPLOAD_DIR, exist_ok=True)
    filename = f"perfil_{uuid.uuid4()}.{ext}"
    path = os.path.join(settings.UPLOAD_DIR, filename)

    size = 0
    try:
        async with aiofiles.open(path, "wb") as f:
            while chunk := await foto.read(_CHUNK_SIZE):
                size += len(chunk)
                if size > settings.MAX_FILE_SIZE:
                    raise HTTPException(
                        413,
                        f"La imagen supera el tamaño máximo de "
                        f"{settings.MAX_FILE_SIZE // (1024 * 1024)} MB",
                    )
                await f.write(chunk)
    except HTTPException:
        if os.path.exists(path):
            os.remove(path)
        raise

    vendedora.foto_perfil = f"/uploads/{filename}"
    vendedora.actualizado_en = datetime.now(timezone.utc)
    db.commit()
    db.refresh(vendedora)
    return vendedora


@router.get("/todas", response_model=list[VendedoraCercana])
def get_todas(
    lat: float | None = Query(None),
    lng: float | None = Query(None),
    db: Session = Depends(get_db),
):
    vendedoras = db.query(Vendedora).filter(
        Vendedora.esta_activa == True,  # noqa: E712
    ).all()
    result = []
    for v in vendedoras:
        total = db.query(Producto).filter(
            Producto.vendedora_id == v.id,
            Producto.esta_activo == True,  # noqa: E712
        ).count()
        item = VendedoraCercana.model_validate(v)
        if lat is not None and lng is not None and v.latitud is not None and v.longitud is not None:
            item.distancia_km = round(_haversine(lat, lng, v.latitud, v.longitud), 2)
        item.total_productos = total
        result.append(item)
    result.sort(key=lambda x: (x.distancia_km is None, x.distancia_km or 0, x.nombre_tienda or x.nombre_completo))
    return result


@router.get("/cercanas", response_model=list[VendedoraCercana])
def get_cercanas(
    lat: float = Query(...),
    lng: float = Query(...),
    radio: float = Query(5.0),
    db: Session = Depends(get_db),
):
    vendedoras = db.query(Vendedora).filter(
        Vendedora.esta_activa == True,  # noqa: E712
        Vendedora.latitud.isnot(None),
    ).all()
    result = []
    for v in vendedoras:
        dist = _haversine(lat, lng, v.latitud, v.longitud)
        if dist <= radio:
            total = db.query(Producto).filter(
                Producto.vendedora_id == v.id,
                Producto.esta_activo == True,  # noqa: E712
            ).count()
            item = VendedoraCercana.model_validate(v)
            item.distancia_km = round(dist, 2)
            item.total_productos = total
            result.append(item)
    result.sort(key=lambda x: x.distancia_km or 999)
    return result


def _haversine(lat1, lon1, lat2, lon2) -> float:
    R = 6371
    phi1, phi2 = math.radians(lat1), math.radians(lat2)
    dphi = math.radians(lat2 - lat1)
    dlambda = math.radians(lon2 - lon1)
    a = math.sin(dphi / 2) ** 2 + math.cos(phi1) * math.cos(phi2) * math.sin(dlambda / 2) ** 2
    return R * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))
