from pydantic import BaseModel
from datetime import datetime


class DetallePedidoCreate(BaseModel):
    producto_id: str
    cantidad: float


class DetallePedidoOut(BaseModel):
    id: str
    producto_id: str | None
    nombre_producto: str
    precio_unitario: float
    cantidad: float
    subtotal: float

    model_config = {"from_attributes": True}


class PedidoCreate(BaseModel):
    vendedora_id: str
    metodo_pago: str = "efectivo"
    direccion_entrega: str
    referencia: str | None = None
    lat_entrega: float | None = None
    lng_entrega: float | None = None
    notas: str | None = None
    items: list[DetallePedidoCreate]


class PedidoOut(BaseModel):
    id: str
    numero_pedido: str
    comprador_id: str
    vendedora_id: str
    estado: str
    metodo_pedido: str
    metodo_pago: str
    total: float
    direccion_entrega: str | None
    referencia: str | None
    lat_entrega: float | None
    lng_entrega: float | None
    fecha_entrega_prog: str | None
    hora_inicio: str | None
    hora_fin: str | None
    repartidor_nombre: str | None
    notas: str | None
    calificacion: int | None
    creado_en: datetime
    detalles: list[DetallePedidoOut] = []
    nombre_comprador: str | None = None
    nombre_vendedora: str | None = None
    nombre_tienda: str | None = None

    model_config = {"from_attributes": True}


class EstadoUpdate(BaseModel):
    estado: str


class DeliveryUpdate(BaseModel):
    fecha_entrega_prog: str
    hora_inicio: str
    hora_fin: str
    repartidor_nombre: str | None = None


class CalificarPedido(BaseModel):
    puntaje: int
    comentario: str | None = None
