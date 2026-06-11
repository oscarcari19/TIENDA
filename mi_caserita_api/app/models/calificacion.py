import uuid
from datetime import datetime, timezone
from sqlalchemy import String, Integer, DateTime, Text, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column, relationship
from ..database import Base


class Calificacion(Base):
    __tablename__ = "calificaciones"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    pedido_id: Mapped[str] = mapped_column(String(36), ForeignKey("pedidos.id"), nullable=False)
    comprador_id: Mapped[str] = mapped_column(String(36), ForeignKey("compradores.id"), nullable=False)
    vendedora_id: Mapped[str] = mapped_column(String(36), ForeignKey("vendedoras.id"), nullable=False)
    puntaje: Mapped[int] = mapped_column(Integer, nullable=False)
    comentario: Mapped[str | None] = mapped_column(Text)
    creado_en: Mapped[datetime] = mapped_column(DateTime, default=lambda: datetime.now(timezone.utc))

    pedido: Mapped["Pedido"] = relationship("Pedido", back_populates="calificaciones")
    comprador: Mapped["Comprador"] = relationship("Comprador", back_populates="calificaciones")
    vendedora: Mapped["Vendedora"] = relationship("Vendedora", back_populates="calificaciones")
