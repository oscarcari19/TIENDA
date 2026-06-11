from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from ..database import get_db
from ..models import Categoria
from ..schemas.categoria import CategoriaOut, CategoriaCreate
from ..core.dependencies import get_current_admin

router = APIRouter(prefix="/categorias", tags=["Categorias"])


@router.get("", response_model=list[CategoriaOut])
def listar(db: Session = Depends(get_db)):
    return db.query(Categoria).order_by(Categoria.orden).all()


@router.post("", response_model=CategoriaOut, status_code=201)
def crear(body: CategoriaCreate, admin=Depends(get_current_admin), db: Session = Depends(get_db)):
    c = Categoria(**body.model_dump())
    db.add(c)
    db.commit()
    db.refresh(c)
    return c
