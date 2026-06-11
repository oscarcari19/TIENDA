from fastapi import APIRouter, Depends, HTTPException, Request, status
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import Vendedora, Comprador, Admin
from ..schemas.auth import (
    RegistroVendedoraRequest, RegistroCompradorRequest,
    LoginRequest, TokenResponse, RefreshRequest, CambiarPasswordRequest,
)
from ..core.security import hash_password, verify_password, create_access_token, create_refresh_token, decode_token
from ..core.dependencies import _get_token_data
from jose import JWTError
import re

router = APIRouter(prefix="/auth", tags=["Auth"])

_CELULAR_RE = re.compile(r"^9\d{8}$")


def _validar_celular(celular: str):
    if not _CELULAR_RE.match(celular):
        raise HTTPException(400, "Celular inválido. Debe ser un número peruano de 9 dígitos empezando por 9 (ej. 951234567)")


@router.post("/registro/vendedora", response_model=TokenResponse, status_code=201)
def registro_vendedora(body: RegistroVendedoraRequest, db: Session = Depends(get_db)):
    _validar_celular(body.celular)
    if db.query(Vendedora).filter(Vendedora.celular == body.celular).first():
        raise HTTPException(400, "Celular ya registrado")
    if db.query(Comprador).filter(Comprador.celular == body.celular).first():
        raise HTTPException(400, "Este celular ya está registrado como comprador")
    if db.query(Vendedora).filter(Vendedora.correo == body.correo).first():
        raise HTTPException(400, "Correo ya registrado")
    v = Vendedora(
        nombre_completo=body.nombre_completo,
        celular=body.celular,
        correo=body.correo,
        password_hash=hash_password(body.password),
        whatsapp_numero=body.whatsapp_numero,
        nombre_tienda=body.nombre_tienda,
    )
    db.add(v)
    db.commit()
    db.refresh(v)
    return _build_tokens(v.id, "vendedora", v.nombre_completo)


@router.post("/registro/comprador", response_model=TokenResponse, status_code=201)
def registro_comprador(body: RegistroCompradorRequest, db: Session = Depends(get_db)):
    _validar_celular(body.celular)
    if db.query(Comprador).filter(Comprador.celular == body.celular).first():
        raise HTTPException(400, "Celular ya registrado")
    if db.query(Vendedora).filter(Vendedora.celular == body.celular).first():
        raise HTTPException(400, "Este celular ya está registrado como vendedora")
    c = Comprador(
        nombre_completo=body.nombre_completo,
        celular=body.celular,
        correo=body.correo,
        password_hash=hash_password(body.password),
    )
    db.add(c)
    db.commit()
    db.refresh(c)
    return _build_tokens(c.id, "comprador", c.nombre_completo)


@router.post("/login", response_model=TokenResponse)
def login(request: Request, body: LoginRequest, db: Session = Depends(get_db)):
    if body.rol == "vendedora":
        user = db.query(Vendedora).filter(Vendedora.celular == body.celular).first()
    elif body.rol == "comprador":
        user = db.query(Comprador).filter(Comprador.celular == body.celular).first()
    elif body.rol == "admin":
        user = db.query(Admin).filter(Admin.correo == body.celular).first()
    else:
        raise HTTPException(400, "Rol inválido")

    if not user or not verify_password(body.password, user.password_hash):
        raise HTTPException(status.HTTP_401_UNAUTHORIZED, "Celular o contraseña incorrectos")

    return _build_tokens(user.id, body.rol, user.nombre_completo)


@router.post("/refresh-token", response_model=TokenResponse)
def refresh_token(body: RefreshRequest, db: Session = Depends(get_db)):
    try:
        data = decode_token(body.refresh_token)
        if data.get("type") != "refresh":
            raise HTTPException(401, "Token inválido")
        rol = data["rol"]
        uid = data["sub"]
        if rol == "vendedora":
            user = db.get(Vendedora, uid)
        elif rol == "comprador":
            user = db.get(Comprador, uid)
        else:
            user = db.get(Admin, uid)
        if not user:
            raise HTTPException(404, "Usuario no encontrado")
        return _build_tokens(user.id, rol, user.nombre_completo)
    except JWTError:
        raise HTTPException(401, "Token expirado")


@router.post("/cambiar-password", status_code=200)
def cambiar_password(
    body: CambiarPasswordRequest,
    token: dict = Depends(_get_token_data),
    db: Session = Depends(get_db),
):
    rol = token.get("rol")
    uid = token.get("sub")

    if rol == "vendedora":
        user = db.get(Vendedora, uid)
    elif rol == "comprador":
        user = db.get(Comprador, uid)
    elif rol == "admin":
        user = db.get(Admin, uid)
    else:
        raise HTTPException(400, "Rol inválido")

    if not user:
        raise HTTPException(404, "Usuario no encontrado")
    if not verify_password(body.password_actual, user.password_hash):
        raise HTTPException(400, "La contraseña actual es incorrecta")
    if len(body.password_nuevo) < 6:
        raise HTTPException(400, "La nueva contraseña debe tener al menos 6 caracteres")

    user.password_hash = hash_password(body.password_nuevo)
    db.commit()
    return {"mensaje": "Contraseña actualizada correctamente"}


def _build_tokens(uid: str, rol: str, nombre: str) -> TokenResponse:
    payload = {"sub": uid, "rol": rol}
    return TokenResponse(
        access_token=create_access_token(payload),
        refresh_token=create_refresh_token(payload),
        rol=rol,
        usuario_id=uid,
        nombre_completo=nombre,
    )
