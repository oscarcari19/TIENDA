FROM python:3.11-slim

WORKDIR /app

# Dependencias del sistema para bcrypt y cryptography
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libffi-dev \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Instalar dependencias Python primero (cache de Docker)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiar código de la app
COPY . .

# Crear directorios de datos y uploads
RUN mkdir -p data uploads

# Script de arranque ejecutable
RUN chmod +x scripts/start.sh

EXPOSE 8000

HEALTHCHECK --interval=30s --timeout=10s --start-period=15s --retries=3 \
    CMD curl -f http://localhost:8000/ || exit 1

CMD ["./scripts/start.sh"]
