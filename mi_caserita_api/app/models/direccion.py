import uuid
from sqlalchemy import String, Float, Boolean, ForeignKey
from sqlalchemy.orm import Mapped, mapped_column, relationship
from ..database import Base


class DireccionComprador(Base):
    __tablename__ = "direcciones_comprador"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    comprador_id: Mapped[str] = mapped_column(String(36), ForeignKey("compradores.id"), nullable=False)
    alias: Mapped[str] = mapped_column(String(50), nullable=False)
    direccion: Mapped[str] = mapped_column(String(200), nullable=False)
    referencia: Mapped[str | None] = mapped_column(String(200))
    lat: Mapped[float | None] = mapped_column(Float)
    lng: Mapped[float | None] = mapped_column(Float)
    es_default: Mapped[bool] = mapped_column(Boolean, default=False)

    comprador: Mapped["Comprador"] = relationship("Comprador", back_populates="direcciones")
