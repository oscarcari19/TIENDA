import uuid
from datetime import datetime, timezone
from sqlalchemy import String, Float, Boolean, DateTime, Text, Time
from sqlalchemy.orm import Mapped, mapped_column, relationship
from ..database import Base


class Vendedora(Base):
    __tablename__ = "vendedoras"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    nombre_completo: Mapped[str] = mapped_column(String(100), nullable=False)
    celular: Mapped[str] = mapped_column(String(15), unique=True, nullable=False)
    correo: Mapped[str] = mapped_column(String(100), unique=True, nullable=False)
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    whatsapp_numero: Mapped[str] = mapped_column(String(15), nullable=False)
    foto_perfil: Mapped[str | None] = mapped_column(String(300))
    nombre_tienda: Mapped[str | None] = mapped_column(String(100))
    descripcion_tienda: Mapped[str | None] = mapped_column(Text)
    direccion_tienda: Mapped[str | None] = mapped_column(String(200))
    latitud: Mapped[float | None] = mapped_column(Float)
    longitud: Mapped[float | None] = mapped_column(Float)
    horario_apertura: Mapped[str | None] = mapped_column(String(5))
    horario_cierre: Mapped[str | None] = mapped_column(String(5))
    esta_activa: Mapped[bool] = mapped_column(Boolean, default=True)
    calificacion_prom: Mapped[float] = mapped_column(Float, default=0.0)
    total_ventas: Mapped[float] = mapped_column(Float, default=0.0)
    creado_en: Mapped[datetime] = mapped_column(DateTime, default=lambda: datetime.now(timezone.utc))
    actualizado_en: Mapped[datetime] = mapped_column(DateTime, default=lambda: datetime.now(timezone.utc), onupdate=lambda: datetime.now(timezone.utc))

    productos: Mapped[list["Producto"]] = relationship("Producto", back_populates="vendedora", lazy="dynamic")
    pedidos: Mapped[list["Pedido"]] = relationship("Pedido", back_populates="vendedora", lazy="dynamic")
    calificaciones: Mapped[list["Calificacion"]] = relationship("Calificacion", back_populates="vendedora")
