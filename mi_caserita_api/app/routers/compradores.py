from fastapi import APIRouter, Depends, HTTPException, UploadFile, File
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import Comprador, DireccionComprador
from ..schemas.comprador import CompradorOut, CompradorUpdate, DireccionOut, DireccionCreate
from ..core.dependencies import get_current_comprador
from ..core.config import settings
import os, uuid, aiofiles

router = APIRouter(prefix="/compradores", tags=["Compradores"])

_ALLOWED_CONTENT_TYPES = {"image/jpeg", "image/png", "image/webp"}
_ALLOWED_EXTENSIONS = {"jpg", "jpeg", "png", "webp"}
_CHUNK_SIZE = 256 * 1024  # 256 KB


@router.get("/perfil", response_model=CompradorOut)
def get_perfil(comprador: Comprador = Depends(get_current_comprador)):
    return comprador


@router.put("/perfil", response_model=CompradorOut)
def update_perfil(
    body: CompradorUpdate,
    comprador: Comprador = Depends(get_current_comprador),
    db: Session = Depends(get_db),
):
    for field, val in body.model_dump(exclude_none=True).items():
        setattr(comprador, field, val)
    db.commit()
    db.refresh(comprador)
    return comprador


@router.post("/perfil/foto", response_model=CompradorOut)
async def subir_foto_perfil(
    foto: UploadFile = File(...),
    comprador: Comprador = Depends(get_current_comprador),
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

    comprador.foto_perfil = f"/uploads/{filename}"
    db.commit()
    db.refresh(comprador)
    return comprador


@router.get("/direcciones", response_model=list[DireccionOut])
def list_direcciones(
    comprador: Comprador = Depends(get_current_comprador),
    db: Session = Depends(get_db),
):
    return db.query(DireccionComprador).filter(
        DireccionComprador.comprador_id == comprador.id
    ).all()


@router.post("/direcciones", response_model=DireccionOut, status_code=201)
def create_direccion(
    body: DireccionCreate,
    comprador: Comprador = Depends(get_current_comprador),
    db: Session = Depends(get_db),
):
    if body.es_default:
        db.query(DireccionComprador).filter(
            DireccionComprador.comprador_id == comprador.id
        ).update({"es_default": False})
    d = DireccionComprador(comprador_id=comprador.id, **body.model_dump())
    db.add(d)
    db.commit()
    db.refresh(d)
    return d


@router.delete("/direcciones/{direccion_id}", status_code=204)
def delete_direccion(
    direccion_id: str,
    comprador: Comprador = Depends(get_current_comprador),
    db: Session = Depends(get_db),
):
    d = db.get(DireccionComprador, direccion_id)
    if not d or d.comprador_id != comprador.id:
        raise HTTPException(404, "Dirección no encontrada")
    db.delete(d)
    db.commit()
