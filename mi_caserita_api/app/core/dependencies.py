from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from jose import JWTError
from ..database import get_db
from ..models import Vendedora, Comprador, Admin
from .security import decode_token

bearer = HTTPBearer()


def _get_token_data(credentials: HTTPAuthorizationCredentials = Depends(bearer)) -> dict:
    try:
        return decode_token(credentials.credentials)
    except JWTError:
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Token inválido o expirado")


def get_current_vendedora(token: dict = Depends(_get_token_data), db: Session = Depends(get_db)) -> Vendedora:
    if token.get("rol") != "vendedora":
        raise HTTPException(status_code=403, detail="Acceso solo para vendedoras")
    vendedora = db.get(Vendedora, token["sub"])
    if not vendedora or not vendedora.esta_activa:
        raise HTTPException(status_code=404, detail="Vendedora no encontrada")
    return vendedora


def get_current_comprador(token: dict = Depends(_get_token_data), db: Session = Depends(get_db)) -> Comprador:
    if token.get("rol") != "comprador":
        raise HTTPException(status_code=403, detail="Acceso solo para compradores")
    comprador = db.get(Comprador, token["sub"])
    if not comprador or not comprador.esta_activo:
        raise HTTPException(status_code=404, detail="Comprador no encontrado")
    return comprador


def get_current_admin(token: dict = Depends(_get_token_data), db: Session = Depends(get_db)) -> Admin:
    if token.get("rol") != "admin":
        raise HTTPException(status_code=403, detail="Acceso solo para administradores")
    admin = db.get(Admin, token["sub"])
    if not admin or not admin.esta_activo:
        raise HTTPException(status_code=404, detail="Admin no encontrado")
    return admin


def get_current_user(token: dict = Depends(_get_token_data), db: Session = Depends(get_db)):
    rol = token.get("rol")
    uid = token.get("sub")
    if rol == "vendedora":
        return db.get(Vendedora, uid)
    if rol == "comprador":
        return db.get(Comprador, uid)
    if rol == "admin":
        return db.get(Admin, uid)
    raise HTTPException(status_code=401, detail="Token inválido")
