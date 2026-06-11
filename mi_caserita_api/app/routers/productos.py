from fastapi import APIRouter, Depends, Query, HTTPException, UploadFile, File
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import Producto, Vendedora, Categoria
from ..schemas.producto import ProductoCreate, ProductoUpdate, ProductoOut
from ..core.dependencies import get_current_vendedora
from ..core.config import settings
import aiofiles, os, uuid

router = APIRouter(prefix="/productos", tags=["Productos"])

_ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}
_ALLOWED_EXTENSIONS = {"jpg", "jpeg", "png", "webp"}
_CHUNK_SIZE = 256 * 1024  # 256 KB


def _enrich(p: Producto) -> ProductoOut:
    out = ProductoOut.model_validate(p)
    out.nombre_categoria = p.categoria.nombre if p.categoria else None
    out.nombre_vendedora = p.vendedora.nombre_completo if p.vendedora else None
    out.nombre_tienda = p.vendedora.nombre_tienda if p.vendedora else None
    out.whatsapp_numero = p.vendedora.whatsapp_numero if p.vendedora else None
    out.esta_activa_tienda = p.vendedora.esta_activa if p.vendedora else None
    out.precio = float(p.precio)
    return out


@router.get("", response_model=list[ProductoOut])
def listar_productos(
    vendedora_id: str | None = Query(None),
    categoria_id: str | None = Query(None),
    buscar: str | None = Query(None),
    solo_activos: bool = Query(True),
    db: Session = Depends(get_db),
):
    q = db.query(Producto)
    if vendedora_id:
        q = q.filter(Producto.vendedora_id == vendedora_id)
    if categoria_id:
        q = q.filter(Producto.categoria_id == categoria_id)
    if buscar:
        q = q.filter(Producto.nombre.ilike(f"%{buscar}%"))
    if solo_activos:
        q = q.filter(Producto.esta_activo == True)  # noqa: E712
    return [_enrich(p) for p in q.all()]


@router.post("", response_model=ProductoOut, status_code=201)
def crear_producto(
    body: ProductoCreate,
    vendedora: Vendedora = Depends(get_current_vendedora),
    db: Session = Depends(get_db),
):
    p = Producto(vendedora_id=vendedora.id, **body.model_dump())
    db.add(p)
    db.commit()
    db.refresh(p)
    return _enrich(p)


@router.put("/{producto_id}", response_model=ProductoOut)
def actualizar_producto(
    producto_id: str,
    body: ProductoUpdate,
    vendedora: Vendedora = Depends(get_current_vendedora),
    db: Session = Depends(get_db),
):
    p = db.get(Producto, producto_id)
    if not p or p.vendedora_id != vendedora.id:
        raise HTTPException(404, "Producto no encontrado")
    for field, val in body.model_dump(exclude_none=True).items():
        setattr(p, field, val)
    db.commit()
    db.refresh(p)
    return _enrich(p)


@router.delete("/{producto_id}", status_code=204)
def eliminar_producto(
    producto_id: str,
    vendedora: Vendedora = Depends(get_current_vendedora),
    db: Session = Depends(get_db),
):
    p = db.get(Producto, producto_id)
    if not p or p.vendedora_id != vendedora.id:
        raise HTTPException(404, "Producto no encontrado")
    p.esta_activo = False
    db.commit()


@router.post("/{producto_id}/foto", response_model=ProductoOut)
async def subir_foto(
    producto_id: str,
    foto: UploadFile = File(...),
    vendedora: Vendedora = Depends(get_current_vendedora),
    db: Session = Depends(get_db),
):
    p = db.get(Producto, producto_id)
    if not p or p.vendedora_id != vendedora.id:
        raise HTTPException(404, "Producto no encontrado")

    if foto.content_type not in _ALLOWED_CONTENT_TYPES:
        raise HTTPException(400, "Solo se permiten imágenes JPG, PNG o WebP")

    raw_ext = (foto.filename or "").rsplit(".", 1)[-1].lower()
    ext = raw_ext if raw_ext in _ALLOWED_EXTENSIONS else "jpg"

    os.makedirs(settings.UPLOAD_DIR, exist_ok=True)
    filename = f"{uuid.uuid4()}.{ext}"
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

    p.foto_url = f"/uploads/{filename}"
    db.commit()
    db.refresh(p)
    return _enrich(p)
