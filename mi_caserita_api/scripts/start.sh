#!/bin/bash
set -e

echo "======================================"
echo "  Mi Caserita Online — API"
echo "======================================"

echo "→ Creando directorios necesarios..."
mkdir -p data uploads

echo "→ Inicializando base de datos..."
python -c "
from app.database import engine, Base
from app.models import *  # noqa
Base.metadata.create_all(bind=engine)
print('   Base de datos OK')
"

echo "→ Arrancando servidor de producción..."
exec gunicorn main:app \
    --workers 2 \
    --worker-class uvicorn.workers.UvicornWorker \
    --bind 0.0.0.0:8000 \
    --timeout 120 \
    --keep-alive 5 \
    --access-logfile - \
    --error-logfile - \
    --log-level info
