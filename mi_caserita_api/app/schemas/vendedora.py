from pydantic import BaseModel
from datetime import datetime


class VendedoraOut(BaseModel):
    id: str
    nombre_completo: str
    celular: str
    correo: str
    whatsapp_numero: str
    foto_perfil: str | None
    nombre_tienda: str | None
    descripcion_tienda: str | None
    direccion_tienda: str | None
    latitud: float | None
    longitud: float | None
    horario_apertura: str | None
    horario_cierre: str | None
    esta_activa: bool
    calificacion_prom: float
    total_ventas: float
    creado_en: datetime

    model_config = {"from_attributes": True}


class VendedoraUpdate(BaseModel):
    nombre_completo: str | None = None
    whatsapp_numero: str | None = None
    nombre_tienda: str | None = None
    descripcion_tienda: str | None = None
    direccion_tienda: str | None = None
    latitud: float | None = None
    longitud: float | None = None
    horario_apertura: str | None = None
    horario_cierre: str | None = None
    esta_activa: bool | None = None


class VendedoraCercana(BaseModel):
    id: str
    nombre_completo: str
    nombre_tienda: str | None
    foto_perfil: str | None
    direccion_tienda: str | None
    latitud: float | None
    longitud: float | None
    calificacion_prom: float
    horario_apertura: str | None
    horario_cierre: str | None
    esta_activa: bool
    whatsapp_numero: str = ''
    distancia_km: float | None = None
    total_productos: int = 0

    model_config = {"from_attributes": True}


class ReporteVendedora(BaseModel):
    ventas_hoy: float
    pedidos_hoy: int
    pedidos_pendientes: int
    productos_activos: int
    calificacion_prom: float
    top_productos: list[dict]
