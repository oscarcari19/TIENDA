from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    APP_NAME: str = "Mi Caserita Online API"
    VERSION: str = "1.0.0"
    DEBUG: bool = False

    DATABASE_URL: str = "sqlite:///./mi_caserita.db"

    # Obligatorio desde .env — sin default para evitar que un entorno mal configurado
    # arranque con una clave pública y permita falsificar tokens JWT.
    SECRET_KEY: str
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24
    REFRESH_TOKEN_EXPIRE_DAYS: int = 30

    UPLOAD_DIR: str = "uploads"
    MAX_FILE_SIZE: int = 5 * 1024 * 1024  # 5 MB

    ALLOWED_ORIGINS: str = "*"

    class Config:
        env_file = ".env"


settings = Settings()
