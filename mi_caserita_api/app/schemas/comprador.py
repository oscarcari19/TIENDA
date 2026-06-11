from pydantic import BaseModel
from datetime import datetime
from typing import Optional


class CompradorOut(BaseModel):
    id: str
    nombre_completo: str
    celular: str
    correo: str | None
    foto_perfil: str | None
    direccion_default: str | None
    referencia_default: str | None
    whatsapp_numero: str | None
    esta_activo: bool
    total_pedidos: int
    creado_en: datetime

    model_config = {"from_attributes": True}


class CompradorUpdate(BaseModel):
    nombre_completo: str | None = None
    correo: str | None = None
    direccion_default: str | None = None
    referencia_default: str | None = None
    whatsapp_numero: str | None = None


class DireccionOut(BaseModel):
    id: str
    alias: str
    direccion: str
    referencia: Optional[str] = None
    lat: Optional[float] = None
    lng: Optional[float] = None
    es_default: bool

    model_config = {"from_attributes": True}


class DireccionCreate(BaseModel):
    alias: str
    direccion: str
    referencia: Optional[str] = None
    lat: Optional[float] = None
    lng: Optional[float] = None
    es_default: bool = False
