import uuid
from sqlalchemy import String, Integer
from sqlalchemy.orm import Mapped, mapped_column, relationship
from ..database import Base


class Categoria(Base):
    __tablename__ = "categorias"

    id: Mapped[str] = mapped_column(String(36), primary_key=True, default=lambda: str(uuid.uuid4()))
    nombre: Mapped[str] = mapped_column(String(50), nullable=False)
    icono_url: Mapped[str | None] = mapped_column(String(300))
    emoji: Mapped[str | None] = mapped_column(String(10))
    orden: Mapped[int] = mapped_column(Integer, default=0)

    productos: Mapped[list["Producto"]] = relationship("Producto", back_populates="categoria")
