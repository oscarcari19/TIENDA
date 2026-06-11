from pydantic import BaseModel
from typing import Literal


class RegistroVendedoraRequest(BaseModel):
    nombre_completo: str
    celular: str
    correo: str
    password: str
    whatsapp_numero: str
    nombre_tienda: str | None = None


class RegistroCompradorRequest(BaseModel):
    nombre_completo: str
    celular: str
    password: str
    correo: str | None = None


class LoginRequest(BaseModel):
    celular: str
    password: str
    rol: Literal["vendedora", "comprador", "admin"]


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    rol: str
    usuario_id: str
    nombre_completo: str


class RefreshRequest(BaseModel):
    refresh_token: str


class CambiarPasswordRequest(BaseModel):
    password_actual: str
    password_nuevo: str
