import uuid
from datetime import datetime, timezone
from sqlalchemy import String, Float, Boolean, DateTime, Integer, Text, ForeignKey, Numeric, Date
from sqlalchemy.orm import Mapped, mapped_column, relationship
from ..database import Base
import enum


class EstadoPedidoEnum(str, enum.Enum):
    pendiente = "pendiente"
    preparando = "preparando"
    en_camino = "en_camino"
    entregado = "entregado"
    cancelado = "cancelado"


class MetodoPedidoEnum(str, enum.Enum):
    app = "app"
    whatsapp = "whatsapp"


class MetodoPagoEnum(str, enum.Enum):
    efectivo = "efectivo"
    yape = "yape"
    plin = "plin"
    tarjeta = "tarjeta"


class Pedido(Base):
    __tablename__ = "pedidos"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    numero_pedido: Mapped[str] = mapped_column(String(10), unique=True, nullable=False)
    comprador_id: Mapped[str] = mapped_column(String(36), ForeignKey("compradores.id"), nullable=False)
    vendedora_id: Mapped[str] = mapped_column(String(36), ForeignKey("vendedoras.id"), nullable=False)
    estado: Mapped[str] = mapped_column(String(20), default="pendiente")
    metodo_pedido: Mapped[str] = mapped_column(String(20), default="app")
    metodo_pago: Mapped[str] = mapped_column(String(20), default="efectivo")
    total: Mapped[float] = mapped_column(Numeric(10, 2), default=0.0)
    direccion_entrega: Mapped[str | None] = mapped_column(String(200))
    referencia: Mapped[str | None] = mapped_column(String(200))
    lat_entrega: Mapped[float | None] = mapped_column(Float)
    lng_entrega: Mapped[float | None] = mapped_column(Float)
    fecha_entrega_prog: Mapped[str | None] = mapped_column(String(10))
    hora_inicio: Mapped[str | None] = mapped_column(String(5))
    hora_fin: Mapped[str | None] = mapped_column(String(5))
    repartidor_nombre: Mapped[str | None] = mapped_column(String(100))
    notas: Mapped[str | None] = mapped_column(Text)
    calificacion: Mapped[int | None] = mapped_column(Integer)
    creado_en: Mapped[datetime] = mapped_column(DateTime, default=lambda: datetime.now(timezone.utc))

    comprador: Mapped["Comprador"] = relationship("Comprador", back_populates="pedidos")
    vendedora: Mapped["Vendedora"] = relationship("Vendedora", back_populates="pedidos")
    detalles: Mapped[list["DetallePedido"]] = relationship("DetallePedido", back_populates="pedido", cascade="all, delete-orphan")
    calificaciones: Mapped[list["Calificacion"]] = relationship("Calificacion", back_populates="pedido")


class DetallePedido(Base):
    __tablename__ = "detalle_pedido"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    pedido_id: Mapped[str] = mapped_column(String(36), ForeignKey("pedidos.id"), nullable=False)
    producto_id: Mapped[str | None] = mapped_column(String(36), ForeignKey("productos.id"))
    nombre_producto: Mapped[str] = mapped_column(String(100), nullable=False)
    precio_unitario: Mapped[float] = mapped_column(Numeric(10, 2), nullable=False)
    cantidad: Mapped[float] = mapped_column(Float, nullable=False)
    subtotal: Mapped[float] = mapped_column(Numeric(10, 2), nullable=False)

    pedido: Mapped["Pedido"] = relationship("Pedido", back_populates="detalles")
    producto: Mapped["Producto"] = relationship("Producto", back_populates="detalles")
