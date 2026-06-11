from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import Notificacion
from ..core.dependencies import get_current_user
from pydantic import BaseModel
from datetime import datetime

router = APIRouter(prefix="/notificaciones", tags=["Notificaciones"])


class NotificacionOut(BaseModel):
    id: str
    titulo: str
    cuerpo: str
    leida: bool
    creado_en: datetime
    model_config = {"from_attributes": True}


@router.get("", response_model=list[NotificacionOut])
def listar(user=Depends(get_current_user), db: Session = Depends(get_db)):
    return db.query(Notificacion).filter(
        Notificacion.usuario_id == user.id
    ).order_by(Notificacion.creado_en.desc()).limit(50).all()


@router.put("/{nid}/leer", response_model=NotificacionOut)
def marcar_leida(nid: str, user=Depends(get_current_user), db: Session = Depends(get_db)):
    n = db.get(Notificacion, nid)
    if not n or n.usuario_id != user.id:
        raise HTTPException(404, "Notificacion no encontrada")
    n.leida = True
    db.commit()
    db.refresh(n)
    return n


@router.put("/leer-todas", status_code=204)
def leer_todas(user=Depends(get_current_user), db: Session = Depends(get_db)):
    db.query(Notificacion).filter(
        Notificacion.usuario_id == user.id,
        Notificacion.leida == False,
    ).update({"leida": True})
    db.commit()
