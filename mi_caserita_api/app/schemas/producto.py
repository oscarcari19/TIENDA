from pydantic import BaseModel
from datetime import datetime


class ProductoCreate(BaseModel):
    nombre: str
    descripcion: str | None = None
    precio: float
    unidad: str = "unidad"
    categoria_id: str | None = None
    stock_disponible: float = 0.0


class ProductoUpdate(BaseModel):
    nombre: str | None = None
    descripcion: str | None = None
    precio: float | None = None
    unidad: str | None = None
    categoria_id: str | None = None
    stock_disponible: float | None = None
    esta_activo: bool | None = None


class ProductoOut(BaseModel):
    id: str
    vendedora_id: str
    categoria_id: str | None
    nombre: str
    descripcion: str | None
    precio: float
    unidad: str
    foto_url: str | None
    stock_disponible: float
    esta_activo: bool
    veces_vendido: int
    creado_en: datetime
    nombre_categoria: str | None = None
    nombre_vendedora: str | None = None
    nombre_tienda: str | None = None
    whatsapp_numero: str | None = None
    esta_activa_tienda: bool | None = None

    model_config = {"from_attributes": True}
