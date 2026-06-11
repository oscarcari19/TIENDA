import uuid
from datetime import datetime, timezone
from sqlalchemy import String, Float, Boolean, DateTime, Integer
from sqlalchemy.orm import Mapped, mapped_column, relationship
from ..database import Base


class Comprador(Base):
    __tablename__ = "compradores"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    nombre_completo: Mapped[str] = mapped_column(String(100), nullable=False)
    celular: Mapped[str] = mapped_column(String(15), unique=True, nullable=False)
    correo: Mapped[str | None] = mapped_column(String(100))
    password_hash: Mapped[str] = mapped_column(String(255), nullable=False)
    foto_perfil: Mapped[str | None] = mapped_column(String(300))
    direccion_default: Mapped[str | None] = mapped_column(String(200))
    referencia_default: Mapped[str | None] = mapped_column(String(200))
    latitud: Mapped[float | None] = mapped_column(Float)
    longitud: Mapped[float | None] = mapped_column(Float)
    whatsapp_numero: Mapped[str | None] = mapped_column(String(15))
    esta_activo: Mapped[bool] = mapped_column(Boolean, default=True)
    total_pedidos: Mapped[int] = mapped_column(Integer, default=0)
    creado_en: Mapped[datetime] = mapped_column(DateTime, default=lambda: datetime.now(timezone.utc))

    pedidos: Mapped[list["Pedido"]] = relationship("Pedido", back_populates="comprador", lazy="dynamic")
    calificaciones: Mapped[list["Calificacion"]] = relationship("Calificacion", back_populates="comprador")
    direcciones: Mapped[list["DireccionComprador"]] = relationship("DireccionComprador", back_populates="comprador")
