import uuid
from datetime import datetime, timezone
from sqlalchemy import String, Float, Boolean, DateTime, Integer, Text, ForeignKey, Numeric, Enum
from sqlalchemy.orm import Mapped, mapped_column, relationship
from ..database import Base
import enum


class UnidadEnum(str, enum.Enum):
    kg = "kg"
    unidad = "unidad"
    litro = "litro"
    manojo = "manojo"
    gramo = "gramo"


class Producto(Base):
    __tablename__ = "productos"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    vendedora_id: Mapped[str] = mapped_column(String(36), ForeignKey("vendedoras.id"), nullable=False)
    categoria_id: Mapped[str | None] = mapped_column(String(36), ForeignKey("categorias.id"))
    nombre: Mapped[str] = mapped_column(String(100), nullable=False)
    descripcion: Mapped[str | None] = mapped_column(Text)
    precio: Mapped[float] = mapped_column(Numeric(10, 2), nullable=False)
    unidad: Mapped[str] = mapped_column(String(20), default="unidad")
    foto_url: Mapped[str | None] = mapped_column(String(300))
    stock_disponible: Mapped[float] = mapped_column(Float, default=0.0)
    esta_activo: Mapped[bool] = mapped_column(Boolean, default=True)
    veces_vendido: Mapped[int] = mapped_column(Integer, default=0)
    creado_en: Mapped[datetime] = mapped_column(DateTime, default=lambda: datetime.now(timezone.utc))

    vendedora: Mapped["Vendedora"] = relationship("Vendedora", back_populates="productos")
    categoria: Mapped["Categoria"] = relationship("Categoria", back_populates="productos")
    detalles: Mapped[list["DetallePedido"]] = relationship("DetallePedido", back_populates="producto")
