"""Ejecutar: python seed.py"""
from app.database import SessionLocal, engine
from app.database import Base
from app.models import *  # noqa
from app.core.security import hash_password

Base.metadata.create_all(bind=engine)
db = SessionLocal()

# Categorías
cats = [
    Categoria(nombre="Verduras", emoji=None, orden=1),
    Categoria(nombre="Frutas", emoji=None, orden=2),
    Categoria(nombre="Abarrotes", emoji=None, orden=3),
    Categoria(nombre="Lacteos", emoji=None, orden=4),
    Categoria(nombre="Carnes", emoji=None, orden=5),
    Categoria(nombre="Tuberculos", emoji=None, orden=6),
]
for c in cats:
    db.add(c)
db.flush()

# Admin
admin = Admin(
    nombre_completo="Administrador",
    correo="admin@micaserita.pe",
    password_hash=hash_password("admin123"),
)
db.add(admin)

# Vendedoras
v1 = Vendedora(
    nombre_completo="María Quispe",
    celular="951234567",
    correo="maria@micaserita.pe",
    password_hash=hash_password("123456"),
    whatsapp_numero="951234567",
    nombre_tienda="Verduras María",
    descripcion_tienda="Productos frescos del mercado central de Puno",
    direccion_tienda="Mercado Central, Stand 23, Puno",
    latitud=-15.8402,
    longitud=-70.0219,
    horario_apertura="06:00",
    horario_cierre="18:00",
    calificacion_prom=4.8,
)
v2 = Vendedora(
    nombre_completo="Rosa Mamani",
    celular="952345678",
    correo="rosa@micaserita.pe",
    password_hash=hash_password("123456"),
    whatsapp_numero="952345678",
    nombre_tienda="La Huerta Fresca",
    descripcion_tienda="Frutas y verduras orgánicas de Puno",
    direccion_tienda="Mercado Laykakota, Puno",
    latitud=-15.8350,
    longitud=-70.0250,
    horario_apertura="07:00",
    horario_cierre="17:00",
    calificacion_prom=4.6,
)
db.add_all([v1, v2])
db.flush()

# Comprador
c1 = Comprador(
    nombre_completo="Carlos Huanca",
    celular="953456789",
    correo="carlos@gmail.com",
    password_hash=hash_password("123456"),
    direccion_default="Jr. Lima 456, Puno",
    referencia_default="Frente al parque",
    latitud=-15.8410,
    longitud=-70.0230,
)
db.add(c1)
db.flush()

# Productos
productos = [
    Producto(vendedora_id=v1.id, categoria_id=cats[0].id, nombre="Tomate", precio=3.00, unidad="kg", stock_disponible=50, veces_vendido=120),
    Producto(vendedora_id=v1.id, categoria_id=cats[5].id, nombre="Papa Amarilla", precio=2.50, unidad="kg", stock_disponible=100, veces_vendido=200),
    Producto(vendedora_id=v1.id, categoria_id=cats[0].id, nombre="Lechuga", precio=1.50, unidad="unidad", stock_disponible=30, veces_vendido=80),
    Producto(vendedora_id=v1.id, categoria_id=cats[0].id, nombre="Zanahoria", precio=2.00, unidad="kg", stock_disponible=40, veces_vendido=90),
    Producto(vendedora_id=v1.id, categoria_id=cats[0].id, nombre="Espinaca", precio=1.00, unidad="manojo", stock_disponible=25, veces_vendido=60),
    Producto(vendedora_id=v2.id, categoria_id=cats[1].id, nombre="Manzana", precio=5.00, unidad="kg", stock_disponible=30, veces_vendido=70),
    Producto(vendedora_id=v2.id, categoria_id=cats[1].id, nombre="Plátano", precio=3.50, unidad="kg", stock_disponible=20, veces_vendido=110),
    Producto(vendedora_id=v2.id, categoria_id=cats[3].id, nombre="Queso Fresco", precio=12.00, unidad="unidad", stock_disponible=15, veces_vendido=45),
    Producto(vendedora_id=v2.id, categoria_id=cats[4].id, nombre="Pollo entero", precio=18.00, unidad="unidad", stock_disponible=10, veces_vendido=55),
]
for p in productos:
    db.add(p)

db.commit()
print("Seed completado!")
print("   Admin:     admin@micaserita.pe / admin123")
print("   Vendedora: 951234567 / 123456  (Maria Quispe)")
print("   Vendedora: 952345678 / 123456  (Rosa Mamani)")
print("   Comprador: 953456789 / 123456  (Carlos Huanca)")
db.close()
