from pydantic import BaseModel


class CategoriaOut(BaseModel):
    id: str
    nombre: str
    icono_url: str | None
    emoji: str | None
    orden: int

    model_config = {"from_attributes": True}


class CategoriaCreate(BaseModel):
    nombre: str
    emoji: str | None = None
    orden: int = 0
