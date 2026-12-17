from datetime import datetime, timedelta, timezone
import os
import json
import secrets
from pathlib import Path

import bcrypt
import jwt
import psycopg

from dotenv import load_dotenv
from fastapi.responses import FileResponse
from fastapi import (
    FastAPI,
    Depends,
    HTTPException,
    UploadFile,
    File,
    Form
)
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field
from psycopg.rows import dict_row
from psycopg.errors import UniqueViolation

# --------------------------------------------------
# CONFIGURACION
# --------------------------------------------------

load_dotenv(os.path.join(os.path.dirname(__file__), ".env"))

DB_CONFIG = {
    "host": os.getenv("DB_HOST"),
    "port": os.getenv("DB_PORT"),
    "dbname": os.getenv("DB_NAME"),
    "user": os.getenv("DB_USER"),
    "password": os.getenv("DB_PASSWORD"),
}

JWT_SECRET = os.getenv("JWT_SECRET")
JWT_ALGORITHM = os.getenv("JWT_ALGORITHM", "HS256")
JWT_EXPIRE_MINUTES = int(os.getenv("JWT_EXPIRE_MINUTES", "480"))

if not all(DB_CONFIG.values()) or not JWT_SECRET:
    raise RuntimeError("Faltan variables de configuracion en .env")


def obtener_conexion():
    return psycopg.connect(**DB_CONFIG, row_factory=dict_row)


# --------------------------------------------------
# APLICACION FASTAPI
# --------------------------------------------------

app = FastAPI(
    title="API - Tecnico de Mantenimiento",
    description="API para gestionar tecnicos y pasajeros",
    version="1.0.0"
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

security = HTTPBearer()


# --------------------------------------------------
# MODELOS
# --------------------------------------------------

class LoginTecnico(BaseModel):
    nombre: str = Field(min_length=2, max_length=120)
    celular: str = Field(min_length=7, max_length=20)
    correo: str = Field(min_length=5, max_length=150)
    contrasena: str = Field(min_length=1, max_length=128)
    carnet_identidad: str = Field(min_length=3, max_length=30)

class NuevoPasajero(BaseModel):
    nombre: str = Field(min_length=2, max_length=120)
    carnet_identidad: str = Field(min_length=3, max_length=30)
    numero_celular: str = Field(min_length=7, max_length=20)
class EditarPasajero(BaseModel):
    nombre: str = Field(min_length=2, max_length=120)
    carnet_identidad: str = Field(min_length=3, max_length=30)
    numero_celular: str = Field(min_length=7, max_length=20)
class LoginPasajero(BaseModel):
    nombre: str = Field(min_length=2, max_length=120)
    carnet_identidad: str = Field(min_length=3, max_length=30)
    numero_celular: str = Field(min_length=7, max_length=20)
# --------------------------------------------------
# AUTENTICACION
# --------------------------------------------------

def crear_token(tecnico):
    ahora = datetime.now(timezone.utc)

    datos = {
        "sub": str(tecnico["id_tecnico"]),
        "nombre": tecnico["nombre"],
        "correo": tecnico["correo"],
        "debe_cambiar_contrasena": tecnico["debe_cambiar_contrasena"],
        "iat": ahora,
        "exp": ahora + timedelta(minutes=JWT_EXPIRE_MINUTES),
    }

    return jwt.encode(datos, JWT_SECRET, algorithm=JWT_ALGORITHM)


def obtener_tecnico_actual(
    credenciales: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        datos = jwt.decode(
            credenciales.credentials,
            JWT_SECRET,
            algorithms=[JWT_ALGORITHM]
        )

        id_tecnico = int(datos["sub"])

        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
SELECT
    id_tecnico,
    nombre,
    carnet_identidad,
    correo,
    celular,
    activo,
    debe_cambiar_contrasena
FROM tecnicos_mantenimiento
WHERE id_tecnico = %s
                    """,
                    (id_tecnico,)
                )
                tecnico = cur.fetchone()

        if not tecnico or not tecnico["activo"]:
            raise HTTPException(
                status_code=401,
                detail="Cuenta de tecnico inactiva o inexistente"
            )

        return tecnico

    except HTTPException:
        raise

    except (jwt.InvalidTokenError, ValueError, KeyError, TypeError):
        raise HTTPException(
            status_code=401,
            detail="Token invalido o vencido"
        )



def crear_token_pasajero(pasajero):
    ahora = datetime.now(timezone.utc)

    datos = {
        "sub": str(pasajero["id_pasajero"]),
        "nombre": pasajero["nombre"],
        "tipo": "pasajero",
        "iat": ahora,
        "exp": ahora + timedelta(minutes=JWT_EXPIRE_MINUTES),
    }

    return jwt.encode(datos, JWT_SECRET, algorithm=JWT_ALGORITHM)


def obtener_usuario_musica(
    credenciales: HTTPAuthorizationCredentials = Depends(security)
):
    try:
        datos = jwt.decode(
            credenciales.credentials,
            JWT_SECRET,
            algorithms=[JWT_ALGORITHM]
        )

        identificador = int(datos["sub"])
        tipo = datos.get("tipo")

        with obtener_conexion() as conn:
            with conn.cursor() as cur:

                if tipo == "pasajero":
                    cur.execute("""
                        SELECT id_pasajero, nombre, activo
                        FROM usuarios_pasajeros
                        WHERE id_pasajero = %s
                    """, (identificador,))

                    usuario = cur.fetchone()

                    if not usuario or not usuario["activo"]:
                        raise HTTPException(
                            status_code=401,
                            detail="Pasajero inactivo o inexistente"
                        )

                    return {
                        "tipo": "pasajero",
                        "id": usuario["id_pasajero"],
                        "nombre": usuario["nombre"]
                    }

                cur.execute("""
                    SELECT id_tecnico, nombre, activo
                    FROM tecnicos_mantenimiento
                    WHERE id_tecnico = %s
                """, (identificador,))

                usuario = cur.fetchone()

                if not usuario or not usuario["activo"]:
                    raise HTTPException(
                        status_code=401,
                        detail="Técnico inactivo o inexistente"
                    )

                return {
                    "tipo": "tecnico",
                    "id": usuario["id_tecnico"],
                    "nombre": usuario["nombre"]
                }

    except HTTPException:
        raise

    except (jwt.InvalidTokenError, ValueError, KeyError, TypeError):
        raise HTTPException(
            status_code=401,
            detail="Token inválido o vencido"
        )


# --------------------------------------------------
# RUTAS GENERALES
# --------------------------------------------------

@app.get("/")
def inicio():
    return {
        "mensaje": "API de Tecnico de Mantenimiento funcionando"
    }


@app.get("/salud")
def salud():
    try:
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT current_database()")
                resultado = cur.fetchone()

        return {
            "estado": "correcto",
            "base_datos": resultado["current_database"]
        }

    except Exception:
        raise HTTPException(
            status_code=503,
            detail="No se pudo conectar con PostgreSQL"
        )


# --------------------------------------------------
# INICIO DE SESION DE TECNICOS
# --------------------------------------------------

@app.post("/tecnicos/login")
def login_tecnico(datos: LoginTecnico):

    correo = datos.correo.strip().lower()
    nombre = datos.nombre.strip()
    celular = datos.celular.strip()
    ci = datos.carnet_identidad.strip()

    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id_tecnico, nombre, celular, correo,
                       carnet_identidad, contrasena_hash,
                       activo, debe_cambiar_contrasena
                FROM tecnicos_mantenimiento
                WHERE LOWER(correo) = %s
                """,
                (correo,)
            )
            tecnico = cur.fetchone()

    if not tecnico or not tecnico["activo"]:
        raise HTTPException(
            status_code=401,
            detail="Datos de acceso incorrectos"
        )

    # Comprobar los datos personales
    datos_correctos = (
        tecnico["nombre"].strip().casefold() == nombre.casefold()
        and tecnico["celular"] is not None
        and tecnico["celular"].strip() == celular
        and tecnico["carnet_identidad"].strip().casefold() == ci.casefold()
    )

    if not datos_correctos:
        raise HTTPException(
            status_code=401,
            detail="Datos de acceso incorrectos"
        )

    # Verificar contraseña mediante bcrypt
    try:
        contrasena_correcta = bcrypt.checkpw(
            datos.contrasena.encode("utf-8"),
            tecnico["contrasena_hash"].encode("utf-8")
        )
    except (ValueError, TypeError):
        contrasena_correcta = False

    if not contrasena_correcta:
        raise HTTPException(
            status_code=401,
            detail="Datos de acceso incorrectos"
        )

    token = crear_token(tecnico)

    return {
        "mensaje": "Inicio de sesion correcto",
        "access_token": token,
        "token_type": "bearer",
        "tecnico": {
            "id_tecnico": tecnico["id_tecnico"],
            "nombre": tecnico["nombre"],
            "correo": tecnico["correo"],
            "debe_cambiar_contrasena": tecnico["debe_cambiar_contrasena"]
        }
    }


# --------------------------------------------------
# REGISTRAR PASAJEROS
# --------------------------------------------------
@app.post("/pasajeros/login")
def login_pasajero(datos: LoginPasajero):
    nombre = datos.nombre.strip()
    ci = datos.carnet_identidad.strip()
    celular = datos.numero_celular.strip()

    try:
        with obtener_conexion() as conexion:
            with conexion.cursor() as cursor:
                cursor.execute("""
                    SELECT id_pasajero, nombre
                    FROM usuarios_pasajeros
                    WHERE LOWER(TRIM(nombre)) = LOWER(%s)
                    AND TRIM(carnet_identidad) = %s
                    AND TRIM(numero_celular) = %s
                    AND activo = TRUE
                    LIMIT 1
                """, (nombre, ci, celular))

                pasajero = cursor.fetchone()

        if not pasajero:
            raise HTTPException(
                status_code=401,
                detail="Datos incorrectos o pasajero no registrado"
            )

        token = crear_token_pasajero(pasajero)

        return {
            "mensaje": "Acceso autorizado",
            "access_token": token,
            "token_type": "bearer",
            "pasajero": {
                "id_pasajero": pasajero["id_pasajero"],
                "nombre": pasajero["nombre"]
            }
        }

    except HTTPException:
        raise
    except Exception as error:
        print(f"Error en login de pasajero: {error}")
        raise HTTPException(
            status_code=500,
            detail="Error interno al validar el pasajero"
        )
@app.post("/pasajeros", status_code=201)
def registrar_pasajero(
    datos: NuevoPasajero,
    tecnico=Depends(obtener_tecnico_actual)
):

    nombre = datos.nombre.strip()
    ci = datos.carnet_identidad.strip()
    celular = datos.numero_celular.strip()

    if not nombre or not ci or not celular:
        raise HTTPException(
            status_code=400,
            detail="Todos los campos son obligatorios"
        )

    try:
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO usuarios_pasajeros
                    (id_tecnico, nombre, carnet_identidad, numero_celular)
                    VALUES (%s, %s, %s, %s)
                    RETURNING id_pasajero, id_tecnico, nombre,
                              carnet_identidad, numero_celular,
                              activo, fecha_registro
                    """,
                    (
                        tecnico["id_tecnico"],
                        nombre,
                        ci,
                        celular
                    )
                )
                pasajero = cur.fetchone()

        return {
            "mensaje": "Pasajero registrado correctamente",
            "pasajero": pasajero
        }

    except UniqueViolation:
        raise HTTPException(
            status_code=409,
            detail="El CI o numero de celular ya esta registrado"
        )


# --------------------------------------------------
# CONSULTAR PASAJEROS DEL TECNICO
# --------------------------------------------------

@app.get("/pasajeros")
def consultar_pasajeros(
    tecnico=Depends(obtener_tecnico_actual)
):

    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id_pasajero, nombre, carnet_identidad,
                       numero_celular, activo, fecha_registro
                FROM usuarios_pasajeros
                WHERE id_tecnico = %s
                ORDER BY fecha_registro DESC
                """,
                (tecnico["id_tecnico"],)
            )

            pasajeros = cur.fetchall()

    return {
        "total": len(pasajeros),
        "pasajeros": pasajeros
   }

# --------------------------------------------------
# EDITAR PASAJERO
# --------------------------------------------------

@app.put("/pasajeros/{id_pasajero}")
def editar_pasajero(
    id_pasajero: int,
    datos: EditarPasajero,
    tecnico=Depends(obtener_tecnico_actual)
):
    try:
        with obtener_conexion() as conn:
            with conn.cursor() as cur:

                # Comprobar que pertenece al tecnico
                cur.execute(
                    """
                    SELECT id_pasajero, nombre,
                           carnet_identidad, numero_celular
                    FROM usuarios_pasajeros
                    WHERE id_pasajero = %s
                      AND id_tecnico = %s
                      AND activo = TRUE
                    FOR UPDATE
                    """,
                    (id_pasajero, tecnico["id_tecnico"])
                )

                anterior = cur.fetchone()
                if not anterior:
                    raise HTTPException(
                        status_code=404,
                        detail="Pasajero no encontrado o inactivo"
                    )

                # Actualizar datos
                cur.execute(
                    """
                    UPDATE usuarios_pasajeros
                    SET nombre = %s,
                        carnet_identidad = %s,
                        numero_celular = %s
                    WHERE id_pasajero = %s
                      AND id_tecnico = %s
                    RETURNING id_pasajero, nombre,
                              carnet_identidad, numero_celular,
                              activo, fecha_registro
                    """,
                    (
                        datos.nombre.strip(),
                        datos.carnet_identidad.strip(),
                        datos.numero_celular.strip(),
                        id_pasajero,
                        tecnico["id_tecnico"]
                    )
                )

                pasajero = cur.fetchone()

                # Registrar auditoria
                cur.execute(
                    """
                    INSERT INTO auditoria_tecnicos
                    (id_tecnico, accion, modulo, id_registro, descripcion)
                    VALUES (%s, 'EDITAR', 'PASAJEROS', %s, %s)
                    """,
                    (
                        tecnico["id_tecnico"],
                        id_pasajero,
                        "Se editaron los datos del pasajero"
                    )
                )

        return {
            "mensaje": "Pasajero actualizado correctamente",
            "pasajero": pasajero
        }

    except UniqueViolation:
        raise HTTPException(
            status_code=409,
            detail="El carnet o celular ya esta registrado"
        )


# --------------------------------------------------
# DESACTIVAR PASAJERO
# --------------------------------------------------

@app.patch("/pasajeros/{id_pasajero}/desactivar")
def desactivar_pasajero(
    id_pasajero: int,
    tecnico=Depends(obtener_tecnico_actual)
):
    with obtener_conexion() as conn:
        with conn.cursor() as cur:

            cur.execute(
                """
                UPDATE usuarios_pasajeros
                SET activo = FALSE
                WHERE id_pasajero = %s
                  AND id_tecnico = %s
                  AND activo = TRUE
                RETURNING id_pasajero
                """,
                (id_pasajero, tecnico["id_tecnico"])
            )

            pasajero = cur.fetchone()

            if not pasajero:
                raise HTTPException(
                    status_code=404,
                    detail="Pasajero no encontrado o ya desactivado"
                )

            cur.execute(
                """
                INSERT INTO auditoria_tecnicos
                (id_tecnico, accion, modulo, id_registro, descripcion)
                VALUES (%s, 'DESACTIVAR', 'PASAJEROS', %s, %s)
                """,
                (
                    tecnico["id_tecnico"],
                    id_pasajero,
                    "Se desactivo un pasajero"
                )
            )

    return {
        "mensaje": "Pasajero desactivado correctamente",
        "id_pasajero": id_pasajero
    }
@app.delete("/pasajeros/{id_pasajero}")
def eliminar_pasajero(
    id_pasajero: int,
    tecnico=Depends(obtener_tecnico_actual)
):
    with obtener_conexion() as conn:
        with conn.cursor() as cur:

            # Comprobar que el pasajero pertenece al técnico
            cur.execute(
                """
                SELECT id_pasajero
                FROM usuarios_pasajeros
                WHERE id_pasajero = %s
                  AND id_tecnico = %s
                """,
                (id_pasajero, tecnico["id_tecnico"])
            )

            pasajero = cur.fetchone()

            if not pasajero:
                raise HTTPException(
                    status_code=404,
                    detail="Pasajero no encontrado"
                )

            # Eliminar pasajero
            cur.execute(
                """
                DELETE FROM usuarios_pasajeros
                WHERE id_pasajero = %s
                  AND id_tecnico = %s
                """,
                (id_pasajero, tecnico["id_tecnico"])
            )

            # Registrar auditoría
            cur.execute(
                """
                INSERT INTO auditoria_tecnicos
                (id_tecnico, accion, modulo, id_registro, descripcion)
                VALUES (%s, 'ELIMINAR', 'PASAJEROS', %s, %s)
                """,
                (
                    tecnico["id_tecnico"],
                    id_pasajero,
                    "Se eliminó definitivamente un pasajero"
                )
            )

    return {
        "mensaje": "Pasajero eliminado definitivamente",
        "id_pasajero": id_pasajero
    }

#----------
# ----

# --------------------------------------------------
# PERFIL DEL TECNICO AUTENTICADO
# --------------------------------------------------

@app.get("/tecnicos/perfil")
def perfil_tecnico(
    tecnico=Depends(obtener_tecnico_actual)
):
    return {
        "id_tecnico": tecnico["id_tecnico"],
        "nombre": tecnico["nombre"],
        "carnet_identidad": tecnico["carnet_identidad"],
        "correo": tecnico["correo"],
        "celular": tecnico["celular"],
        "debe_cambiar_contrasena": tecnico["debe_cambiar_contrasena"]
    }

# --------------------------------------------------
# ACTUALIZAR PERFIL DEL TECNICO AUTENTICADO
# --------------------------------------------------

class PerfilTecnicoActualizar(BaseModel):
    nombre: str = Field(min_length=2, max_length=120)
    carnet_identidad: str = Field(min_length=3, max_length=30)
    correo: str = Field(min_length=5, max_length=150)
    celular: str | None = Field(default=None, max_length=20)


@app.put("/tecnicos/perfil")
def actualizar_perfil_tecnico(
    datos: PerfilTecnicoActualizar,
    tecnico=Depends(obtener_tecnico_actual)
):
    nombre = datos.nombre.strip()
    carnet = datos.carnet_identidad.strip()
    correo = datos.correo.strip().lower()
    celular = datos.celular.strip() if datos.celular else None

    if not nombre or not carnet or not correo:
        raise HTTPException(
            status_code=400,
            detail="Nombre, carnet y correo son obligatorios"
        )

    if "@" not in correo or "." not in correo.split("@")[-1]:
        raise HTTPException(
            status_code=400,
            detail="El correo electronico no es valido"
        )

    datos_anteriores = {
        "nombre": tecnico["nombre"],
        "carnet_identidad": tecnico["carnet_identidad"],
        "correo": tecnico["correo"],
        "celular": tecnico["celular"]
    }

    datos_nuevos = {
        "nombre": nombre,
        "carnet_identidad": carnet,
        "correo": correo,
        "celular": celular
    }

    if datos_anteriores == datos_nuevos:
        return {
            "mensaje": "No se realizaron cambios",
            "perfil": datos_nuevos
        }

    try:
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    UPDATE tecnicos_mantenimiento
                    SET nombre = %s,
                        carnet_identidad = %s,
                        correo = %s,
                        celular = %s
                    WHERE id_tecnico = %s
                    """,
                    (
                        nombre,
                        carnet,
                        correo,
                        celular,
                        tecnico["id_tecnico"]
                    )
                )

                cur.execute(
                    """
                    INSERT INTO auditoria_tecnicos (
                        id_tecnico,
                        accion,
                        modulo,
                        id_registro,
                        descripcion,
                        datos_anteriores,
                        datos_nuevos
                    )
                    VALUES (
                        %s, 'EDITAR', 'PERFIL', %s, %s,
                        %s::jsonb, %s::jsonb
                    )
                    """,
                    (
                        tecnico["id_tecnico"],
                        tecnico["id_tecnico"],
                        "El tecnico actualizo su propio perfil",
                        json.dumps(datos_anteriores),
                        json.dumps(datos_nuevos)
                    )
                )

        return {
            "mensaje": "Perfil actualizado correctamente",
            "perfil": datos_nuevos
        }

    except UniqueViolation as e:
        if "carnet_identidad" in str(e):
            raise HTTPException(
                status_code=409,
                detail="Ese carnet de identidad ya esta registrado"
            )
        if "correo" in str(e):
            raise HTTPException(
                status_code=409,
                detail="Ese correo ya esta registrado"
            )
        raise HTTPException(
            status_code=409,
            detail="El carnet o correo ya esta registrado"
        )

# --------------------------------------------------
# CATALOGO DE JUEGOS
# --------------------------------------------------

@app.get("/catalogos/juegos")
def consultar_juegos(
    usuario=Depends(obtener_usuario_musica)
):
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                SELECT id_juego, titulo, categoria_filtro,
                       subcategoria, descripcion_corta,
                       imagen, url_juego, activo
                FROM juegos
                WHERE activo = TRUE
                ORDER BY titulo
                """
            )
            juegos = cur.fetchall()

    return {
        "total": len(juegos),
        "juegos": juegos
    }


# --------------------------------------------------
# CATALOGO DE MUSICAS
# --------------------------------------------------
@app.get("/catalogos/musicas")
def consultar_musicas(usuario=Depends(obtener_usuario_musica)):
    carpeta_mp3 = (
        Path.home() / "servidor-juegos/servidor-musica/mp3"
    )
    carpeta_imagenes = (
        Path.home() / "servidor-juegos/servidor-musica/imagenes"
    )

    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT id_musica, id_externo, nombre,
                       artistas, album, contenedor,
                       es_mock, ruta_stream, activo,
                       fecha_registro, portada, archivo_mp3
                FROM "musicas_RUBY"
                WHERE activo = TRUE
                ORDER BY nombre
            """)
            musicas = cur.fetchall()

    for musica in musicas:
        archivo = musica.get("archivo_mp3")
        portada = musica.get("portada")

        musica["mp3_disponible"] = bool(
            archivo
            and Path(archivo).name == archivo
            and (carpeta_mp3 / archivo).is_file()
        )

        nombre_portada = Path(portada).name if portada else None
        musica["portada_disponible"] = bool(
            nombre_portada
            and (carpeta_imagenes / nombre_portada).is_file()
        )

    return {
        "total": len(musicas),
        "musicas": musicas
    }

@app.get("/Audio/{id_externo}/stream")
def reproducir_musica(
    id_externo: str,
    usuario=Depends(obtener_usuario_musica)
):
    import re

    if not re.fullmatch(r"[a-fA-F0-9]{32}", id_externo):
        raise HTTPException(
            status_code=400,
            detail="Identificador de música inválido"
        )

    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT archivo_mp3
                FROM "musicas_RUBY"
                WHERE id_externo = %s
                  AND activo = TRUE
                LIMIT 1
            """, (id_externo,))

            musica = cur.fetchone()

    if not musica or not musica["archivo_mp3"]:
        raise HTTPException(
            status_code=404,
            detail="Canción no encontrada"
        )

    nombre_archivo = musica["archivo_mp3"]

    if (
        Path(nombre_archivo).name != nombre_archivo
        or Path(nombre_archivo).suffix.lower() != ".mp3"
    ):
        raise HTTPException(
            status_code=400,
            detail="Nombre de archivo no válido"
        )

    carpeta_mp3 = Path.home() / "servidor-juegos/servidor-musica/mp3"
    archivo_mp3 = carpeta_mp3 / nombre_archivo

    if not archivo_mp3.is_file():
        raise HTTPException(
            status_code=404,
            detail="Archivo MP3 no disponible"
        )

    return FileResponse(
        path=archivo_mp3,
        media_type="audio/mpeg",
        headers={
            "Accept-Ranges": "bytes",
            "Cache-Control": "no-store"
        }
    )


# --------------------------------------------------
# REGISTRAR MUSICA
# --------------------------------------------------

@app.post("/catalogos/musicas")
async def registrar_musica(
    nombre: str = Form(...),
    artistas: str = Form(...),
    album: str = Form(""),
    archivo_mp3: UploadFile = File(...),
    portada: UploadFile = File(...),
    tecnico=Depends(obtener_tecnico_actual)
):
    carpeta_mp3 = Path.home() / "servidor-juegos/servidor-musica/mp3"
    carpeta_portadas = Path.home() / "servidor-juegos/servidor-musica/imagenes"

    nombre = nombre.strip()
    lista_artistas = [
        artista.strip()
        for artista in artistas.split(",")
        if artista.strip()
    ]

    if not nombre or not lista_artistas:
        raise HTTPException(
            status_code=400,
            detail="El nombre y los artistas son obligatorios"
        )

    if Path(archivo_mp3.filename or "").suffix.lower() != ".mp3":
        raise HTTPException(
            status_code=400,
            detail="El archivo de audio debe ser MP3"
        )

    extension_portada = Path(portada.filename or "").suffix.lower()
    if extension_portada not in [".jpg", ".jpeg", ".png", ".webp"]:
        raise HTTPException(
            status_code=400,
            detail="La portada debe ser JPG, JPEG, PNG o WEBP"
        )

    id_externo = secrets.token_hex(16)
    ruta_archivo = carpeta_mp3 / f"{id_externo}.mp3"
    nombre_portada = f"{id_externo}{extension_portada}"
    ruta_portada = carpeta_portadas / nombre_portada

    try:
        carpeta_mp3.mkdir(parents=True, exist_ok=True)
        carpeta_portadas.mkdir(parents=True, exist_ok=True)

        # Guardar MP3 con límite de 100 MB
        total = 0
        with ruta_archivo.open("wb") as destino:
            while bloque := await archivo_mp3.read(1024 * 1024):
                total += len(bloque)
                if total > 100 * 1024 * 1024:
                    raise HTTPException(
                        status_code=413,
                        detail="El MP3 supera el límite de 100 MB"
                    )
                destino.write(bloque)

        if total == 0:
            raise HTTPException(
                status_code=400,
                detail="El archivo MP3 está vacío"
            )

        # Guardar portada con límite de 8 MB
        total = 0
        with ruta_portada.open("wb") as destino:
            while bloque := await portada.read(256 * 1024):
                total += len(bloque)
                if total > 8 * 1024 * 1024:
                    raise HTTPException(
                        status_code=413,
                        detail="La portada supera el límite de 8 MB"
                    )
                destino.write(bloque)

        if total == 0:
            raise HTTPException(
                status_code=400,
                detail="La portada está vacía"
            )

        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO "musicas_RUBY" (
                        id_externo,
                        nombre,
                        artistas,
                        album,
                        contenedor,
                        es_mock,
                        ruta_stream,
                        activo,
                        portada
                    )
                    VALUES (%s, %s, %s, %s, 'mp3', FALSE, %s, TRUE, %s)
                    RETURNING id_musica, id_externo, nombre,
                              artistas, album, contenedor,
                              es_mock, ruta_stream, activo,
                              fecha_registro, portada
                    """,
                    (
                        id_externo,
                        nombre,
                        lista_artistas,
                        album.strip() or None,
                        f"/Audio/{id_externo}/stream",
                        f"/imagenes/{nombre_portada}"
                    )
                )
                musica = cur.fetchone()

        return {
            "mensaje": "Música registrada correctamente",
            "musica": musica
        }

    except Exception:
        ruta_archivo.unlink(missing_ok=True)
        ruta_portada.unlink(missing_ok=True)
        raise

    finally:
        await archivo_mp3.close()
        await portada.close()

# --------------------------------------------------
# ACTUALIZAR MUSICA
# --------------------------------------------------


@app.put("/catalogos/musicas/{id_musica}")
async def actualizar_musica(
    id_musica: int,
    nombre: str = Form(...),
    artistas: str = Form(...),
    album: str = Form(""),
    archivo_mp3: UploadFile | None = File(None),
    portada: UploadFile | None = File(None),
    tecnico=Depends(obtener_tecnico_actual)
):
    nombre = nombre.strip()

    lista_artistas = [
        artista.strip()
        for artista in artistas.split(",")
        if artista.strip()
    ]

    if not nombre or not lista_artistas:
        raise HTTPException(
            status_code=400,
            detail="El nombre y los artistas son obligatorios"
        )

    carpeta_mp3 = (
        Path.home() / "servidor-juegos/servidor-musica/mp3"
    )

    carpeta_portadas = (
        Path.home() / "servidor-juegos/servidor-musica/imagenes"
    )

    nuevo_archivo_mp3 = None
    nueva_ruta_portada = None

    mp3_anterior = None
    portada_anterior = None

    try:
        with obtener_conexion() as conn:
            with conn.cursor() as cur:

                # Buscar canción existente.
                cur.execute(
                    """
                    SELECT id_externo, archivo_mp3, portada
                    FROM "musicas_RUBY"
                    WHERE id_musica = %s
                      AND activo = TRUE
                    """,
                    (id_musica,)
                )

                existente = cur.fetchone()

                if existente is None:
                    raise HTTPException(
                        status_code=404,
                        detail="No se encontró la canción"
                    )

                mp3_anterior = existente["archivo_mp3"]
                portada_anterior = existente["portada"]

                ruta_mp3_db = mp3_anterior
                ruta_portada_db = portada_anterior

                # ------------------------------------------
                # SUBIR MP3 NUEVO SI FUE SELECCIONADO
                # ------------------------------------------

                if archivo_mp3 is not None and archivo_mp3.filename:
                    extension = Path(
                        archivo_mp3.filename
                    ).suffix.lower()

                    if extension != ".mp3":
                        raise HTTPException(
                            status_code=400,
                            detail="El archivo de audio debe ser MP3"
                        )

                    carpeta_mp3.mkdir(
                        parents=True,
                        exist_ok=True
                    )

                    nombre_mp3 = (
                        f"{existente['id_externo']}_"
                        f"{secrets.token_hex(8)}.mp3"
                    )

                    nuevo_archivo_mp3 = carpeta_mp3 / nombre_mp3

                    total = 0

                    with nuevo_archivo_mp3.open("wb") as destino:
                        while bloque := await archivo_mp3.read(
                            1024 * 1024
                        ):
                            total += len(bloque)

                            if total > 100 * 1024 * 1024:
                                raise HTTPException(
                                    status_code=413,
                                    detail="El MP3 supera el límite de 100 MB"
                                )

                            destino.write(bloque)

                    if total == 0:
                        raise HTTPException(
                            status_code=400,
                            detail="El archivo MP3 está vacío"
                        )

                    ruta_mp3_db = nombre_mp3

                # ------------------------------------------
                # SUBIR PORTADA NUEVA SI FUE SELECCIONADA
                # ------------------------------------------

                if portada is not None and portada.filename:
                    extension = Path(
                        portada.filename
                    ).suffix.lower()

                    if extension not in [
                        ".jpg",
                        ".jpeg",
                        ".png",
                        ".webp"
                    ]:
                        raise HTTPException(
                            status_code=400,
                            detail="La portada debe ser JPG, JPEG, PNG o WEBP"
                        )

                    carpeta_portadas.mkdir(
                        parents=True,
                        exist_ok=True
                    )

                    nombre_portada = (
                        f"{existente['id_externo']}_"
                        f"{secrets.token_hex(4)}_portada{extension}"
                    )

                    nueva_ruta_portada = (
                        carpeta_portadas / nombre_portada
                    )

                    total = 0

                    with nueva_ruta_portada.open("wb") as destino:
                        while bloque := await portada.read(
                            256 * 1024
                        ):
                            total += len(bloque)

                            if total > 8 * 1024 * 1024:
                                raise HTTPException(
                                    status_code=413,
                                    detail="La portada supera el límite de 8 MB"
                                )

                            destino.write(bloque)

                    if total == 0:
                        raise HTTPException(
                            status_code=400,
                            detail="La portada está vacía"
                        )

                    ruta_portada_db = (
                        f"/imagenes/{nombre_portada}"
                    )

                # ------------------------------------------
                # ACTUALIZAR BASE DE DATOS
                # ------------------------------------------

                cur.execute(
                    """
                    UPDATE "musicas_RUBY"
                    SET nombre = %s,
                        artistas = %s,
                        album = %s,
                        archivo_mp3 = %s,
                        portada = %s
                    WHERE id_musica = %s
                      AND activo = TRUE
                    RETURNING id_musica, id_externo, nombre,
                              artistas, album, contenedor,
                              es_mock, ruta_stream, activo,
                              fecha_registro, portada, archivo_mp3
                    """,
                    (
                        nombre,
                        lista_artistas,
                        album.strip() or None,
                        ruta_mp3_db,
                        ruta_portada_db,
                        id_musica
                    )
                )

                musica = cur.fetchone()

        # ------------------------------------------
        # ELIMINAR ARCHIVOS ANTERIORES
        # SOLO DESPUÉS DE ACTUALIZAR LA BASE DE DATOS
        # ------------------------------------------

        if nuevo_archivo_mp3 and mp3_anterior:
            anterior = carpeta_mp3 / Path(mp3_anterior).name

            if anterior != nuevo_archivo_mp3:
                anterior.unlink(missing_ok=True)

        if nueva_ruta_portada and portada_anterior:
            anterior = (
                carpeta_portadas / Path(portada_anterior).name
            )

            if anterior != nueva_ruta_portada:
                anterior.unlink(missing_ok=True)

        return {
            "mensaje": "Música actualizada correctamente",
            "musica": musica
        }

    except HTTPException:
        if nuevo_archivo_mp3:
            nuevo_archivo_mp3.unlink(missing_ok=True)

        if nueva_ruta_portada:
            nueva_ruta_portada.unlink(missing_ok=True)

        raise

    except Exception as e:
        if nuevo_archivo_mp3:
            nuevo_archivo_mp3.unlink(missing_ok=True)

        if nueva_ruta_portada:
            nueva_ruta_portada.unlink(missing_ok=True)

        raise HTTPException(
            status_code=500,
            detail=f"Error al actualizar música: {str(e)}"
        )

# --------------------------------------------------
# CATALOGO DE PELICULAS
# --------------------------------------------------


# --------------------------------------------------
# CATALOGO DE PELICULAS
# --------------------------------------------------

CARPETA_PORTADAS_PELICULAS = (
    Path.home() / "peliculas_nuevo/html/img"
)

CARPETA_TRAILERS_PELICULAS = (
    Path.home() / "peliculas_nuevo/html/trailers"
)


async def guardar_archivo_pelicula(
    archivo: UploadFile,
    carpeta: Path,
    extensiones: list,
    limite: int,
    tipo: str
):
    extension = Path(archivo.filename or "").suffix.lower()

    if extension not in extensiones:
        raise HTTPException(
            status_code=400,
            detail=f"Formato de {tipo} no permitido"
        )

    carpeta.mkdir(parents=True, exist_ok=True)

    nombre_archivo = f"{secrets.token_hex(16)}{extension}"
    ruta = carpeta / nombre_archivo
    total = 0

    try:
        with ruta.open("wb") as destino:
            while True:
                bloque = await archivo.read(1024 * 1024)

                if not bloque:
                    break

                total += len(bloque)

                if total > limite:
                    raise HTTPException(
                        status_code=413,
                        detail=f"El archivo {tipo} supera el límite permitido"
                    )

                destino.write(bloque)

        if total == 0:
            raise HTTPException(
                status_code=400,
                detail=f"El archivo {tipo} está vacío"
            )

        return nombre_archivo

    except Exception:
        ruta.unlink(missing_ok=True)
        raise


# --------------------------------------------------
# GET: CONSULTAR PELICULAS
# --------------------------------------------------


# --------------------------------------------------
# GET: CONSULTAR PELICULAS
# --------------------------------------------------

@app.get("/catalogos/peliculas")
def consultar_peliculas(
    tecnico=Depends(obtener_tecnico_actual)
):
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT
                    id_pelicula,
                    id_externo,
                    titulo,
                    categoria,
                    descripcion,
                    portada,
                    tipo_video,
                    url_video,
                    url_trailer,
                    tipo_trailer,
                    disponible,
                    fecha_registro
                FROM "Peliculas_daner"
                ORDER BY id_pelicula
            """)

            peliculas = cur.fetchall()

    for pelicula in peliculas:
        nombre_portada = (
            Path(pelicula["portada"]).name
            if pelicula.get("portada") else None
        )

        nombre_trailer = (
            Path(pelicula["url_trailer"]).name
            if pelicula.get("url_trailer") else None
        )

        pelicula["portada_disponible"] = bool(
            nombre_portada
            and (CARPETA_PORTADAS_PELICULAS / nombre_portada).is_file()
        )

        pelicula["trailer_disponible"] = bool(
            nombre_trailer
            and (CARPETA_TRAILERS_PELICULAS / nombre_trailer).is_file()
        )

    return {
        "total": len(peliculas),
        "peliculas": peliculas
    }

# --------------------------------------------------
# GET PUBLICO: CONSULTAR CATALOGO DE PELICULAS
# --------------------------------------------------

@app.get("/publico/catalogos/peliculas")
def consultar_peliculas_publico():

    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT
                    id_pelicula,
                    id_externo,
                    titulo,
                    categoria,
                    descripcion,
                    portada,
                    tipo_video,
                    url_video,
                    url_trailer,
                    tipo_trailer,
                    disponible,
                    fecha_registro
                FROM "Peliculas_daner"
                ORDER BY id_pelicula
            """)

            peliculas = cur.fetchall()

    for pelicula in peliculas:
        nombre_portada = (
            Path(pelicula["portada"]).name
            if pelicula.get("portada") else None
        )

        nombre_trailer = (
            Path(pelicula["url_trailer"]).name
            if pelicula.get("url_trailer") else None
        )

        pelicula["portada_disponible"] = bool(
            nombre_portada
            and (CARPETA_PORTADAS_PELICULAS / nombre_portada).is_file()
        )

        pelicula["trailer_disponible"] = bool(
            nombre_trailer
            and (CARPETA_TRAILERS_PELICULAS / nombre_trailer).is_file()
        )

    return {
        "total": len(peliculas),
        "peliculas": peliculas
    }

# --------------------------------------------------
# POST: REGISTRAR PELICULA
# --------------------------------------------------

@app.post("/catalogos/peliculas", status_code=201)
async def registrar_pelicula(
    titulo: str = Form(...),
    categoria: str = Form(...),
    descripcion: str = Form(""),
    portada: UploadFile = File(...),
    archivo_trailer: UploadFile = File(...),
    tecnico=Depends(obtener_tecnico_actual)
):
    titulo = titulo.strip()
    categoria = categoria.strip()

    if not titulo or not categoria:
        raise HTTPException(
            status_code=400,
            detail="El título y la categoría son obligatorios"
        )

    nombre_portada = None
    nombre_trailer = None

    try:
        nombre_portada = await guardar_archivo_pelicula(
            portada,
            CARPETA_PORTADAS_PELICULAS,
            [".jpg", ".jpeg", ".png", ".webp"],
            8 * 1024 * 1024,
            "portada"
        )

        nombre_trailer = await guardar_archivo_pelicula(
            archivo_trailer,
            CARPETA_TRAILERS_PELICULAS,
            [".mp4"],
            100 * 1024 * 1024,
            "tráiler"
        )

        id_externo = secrets.token_hex(16)

        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO "Peliculas_daner" (
                        id_externo,
                        titulo,
                        categoria,
                        descripcion,
                        portada,
                        tipo_video,
                        url_video,
                        url_trailer,
                        tipo_trailer,
                        disponible
                    )
                    VALUES (
                        %s, %s, %s, %s, %s,
                        'no_disponible', '',
                        %s, 'mp4', TRUE
                    )
                    RETURNING *
                    """,
                    (
                        id_externo,
                        titulo,
                        categoria,
                        descripcion.strip() or None,
                        f"/img/{nombre_portada}",
                        f"/trailers/{nombre_trailer}"
                    )
                )
                pelicula = cur.fetchone()

        return {
            "mensaje": "Película registrada correctamente",
            "pelicula": pelicula
        }

    except HTTPException:
        if nombre_portada:
            (CARPETA_PORTADAS_PELICULAS / nombre_portada).unlink(
                missing_ok=True
            )
        if nombre_trailer:
            (CARPETA_TRAILERS_PELICULAS / nombre_trailer).unlink(
                missing_ok=True
            )
        raise

    except Exception as e:
        if nombre_portada:
            (CARPETA_PORTADAS_PELICULAS / nombre_portada).unlink(
                missing_ok=True
            )
        if nombre_trailer:
            (CARPETA_TRAILERS_PELICULAS / nombre_trailer).unlink(
                missing_ok=True
            )

        raise HTTPException(
            status_code=500,
            detail=f"Error al registrar película: {str(e)}"
        )

    finally:
        await portada.close()
        await archivo_trailer.close()


# --------------------------------------------------
# PUT: ACTUALIZAR PELICULA
# --------------------------------------------------

# PUT: ACTUALIZAR PELICULA
@app.put("/catalogos/peliculas/{id_pelicula}")
async def actualizar_pelicula(
    id_pelicula: int,
    titulo: str = Form(...),
    categoria: str = Form(...),
    descripcion: str = Form(""),
    portada: UploadFile | None = File(None),
    archivo_trailer: UploadFile | None = File(None),
    tecnico=Depends(obtener_tecnico_actual)
):
    nueva_portada = None
    nuevo_trailer = None

    try:
        titulo = titulo.strip()
        categoria = categoria.strip()
        descripcion = descripcion.strip()

        if not titulo:
            raise HTTPException(
                status_code=400,
                detail="El título es obligatorio"
            )

        if not categoria:
            raise HTTPException(
                status_code=400,
                detail="La categoría es obligatoria"
            )

        # Guardar nueva portada si se seleccionó
        if portada and portada.filename:
            nueva_portada = await guardar_archivo_pelicula(
                portada,
                CARPETA_PORTADAS_PELICULAS,
                [".jpg", ".jpeg", ".png", ".webp"],
                8 * 1024 * 1024,
                "portada"
            )

        # Guardar nuevo tráiler si se seleccionó
        if archivo_trailer and archivo_trailer.filename:
            nuevo_trailer = await guardar_archivo_pelicula(
                archivo_trailer,
                CARPETA_TRAILERS_PELICULAS,
                [".mp4"],
                100 * 1024 * 1024,
                "tráiler"
            )

        # Actualizar información en PostgreSQL
        with obtener_conexion() as conn:
            with conn.cursor() as cur:

                cur.execute("""
                    UPDATE "Peliculas_daner"
                    SET
                        titulo = %s,
                        categoria = %s,
                        descripcion = %s,
                        portada = COALESCE(%s::text, portada),
                        url_trailer = COALESCE(%s::text, url_trailer),
                        tipo_trailer = CASE
                            WHEN %s::text IS NOT NULL THEN 'mp4'
                            ELSE tipo_trailer
                        END
                    WHERE id_pelicula = %s
                    RETURNING *
                """, (
                    titulo,
                    categoria,
                    descripcion or None,
                    f"/img/{nueva_portada}" if nueva_portada else None,
                    f"/trailers/{nuevo_trailer}" if nuevo_trailer else None,
                    nuevo_trailer,
                    id_pelicula
                ))

                pelicula = cur.fetchone()

                if not pelicula:
                    raise HTTPException(
                        status_code=404,
                        detail="Película no encontrada"
                    )

        return {
            "mensaje": "Película actualizada correctamente",
            "pelicula": pelicula
        }

    except HTTPException:
        if nueva_portada:
            (CARPETA_PORTADAS_PELICULAS / nueva_portada).unlink(
                missing_ok=True
            )

        if nuevo_trailer:
            (CARPETA_TRAILERS_PELICULAS / nuevo_trailer).unlink(
                missing_ok=True
            )

        raise

    except Exception as e:
        if nueva_portada:
            (CARPETA_PORTADAS_PELICULAS / nueva_portada).unlink(
                missing_ok=True
            )

        if nuevo_trailer:
            (CARPETA_TRAILERS_PELICULAS / nuevo_trailer).unlink(
                missing_ok=True
            )

        raise HTTPException(
            status_code=500,
            detail=f"Error al actualizar película: {str(e)}"
        )

    finally:
        if portada:
            await portada.close()

        if archivo_trailer:
            await archivo_trailer.close()


# --------------------------------------------------
# DELETE: DESACTIVAR PELICULA
# --------------------------------------------------

@app.delete("/catalogos/peliculas/{id_pelicula}")
def eliminar_pelicula(
    id_pelicula: int,
    tecnico=Depends(obtener_tecnico_actual)
):
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                UPDATE "Peliculas_daner"
                SET disponible = FALSE
                WHERE id_pelicula = %s
                RETURNING id_pelicula, titulo, disponible
                """,
                (id_pelicula,)
            )

            pelicula = cur.fetchone()

            if not pelicula:
                raise HTTPException(
                    status_code=404,
                    detail="Película no encontrada"
                )

    return {
        "mensaje": "Película desactivada correctamente",
        "pelicula": pelicula
    }


# --------------------------------------------------
# DELETE: ELIMINAR PELICULA PERMANENTEMENTE
# --------------------------------------------------

@app.delete("/catalogos/peliculas/{id_pelicula}")
def eliminar_pelicula(
    id_pelicula: int,
    tecnico=Depends(obtener_tecnico_actual)
):
    with obtener_conexion() as conn:
        with conn.cursor() as cur:

            # Comprobar que la película existe
            cur.execute("""
                SELECT id_pelicula, titulo
                FROM "Peliculas_daner"
                WHERE id_pelicula = %s
            """, (id_pelicula,))

            pelicula = cur.fetchone()

            if not pelicula:
                raise HTTPException(
                    status_code=404,
                    detail="Película no encontrada"
                )

            # Conservar el título en el historial
            cur.execute("""
                UPDATE historial_pasajeros_contenido
                SET titulo_contenido = %s
                WHERE id_pelicula = %s
            """, (
                pelicula["titulo"],
                id_pelicula
            ))

            # Eliminar permanentemente la película
            # La FK ON DELETE SET NULL desvincula el historial
            cur.execute("""
                DELETE FROM "Peliculas_daner"
                WHERE id_pelicula = %s
                RETURNING id_pelicula, titulo
            """, (id_pelicula,))

            eliminada = cur.fetchone()

    return {
        "mensaje": "Película eliminada permanentemente",
        "pelicula": eliminada
    }


# --------------------------------------------------
# ADMINISTRACION DE JUEGOS
# --------------------------------------------------

CARPETA_PORTADAS_JUEGOS = (
    Path.home() / "servidor-juegos/servidor-musica/imagenes/juegos"
)


async def guardar_portada_juego(imagen: UploadFile | None):
    if imagen is None or not imagen.filename:
        return None, None

    extension = Path(imagen.filename).suffix.lower()

    if extension not in [".jpg", ".jpeg", ".png", ".webp"]:
        raise HTTPException(
            status_code=400,
            detail="La portada debe ser JPG, JPEG, PNG o WEBP"
        )

    CARPETA_PORTADAS_JUEGOS.mkdir(parents=True, exist_ok=True)

    nombre_archivo = f"{secrets.token_hex(16)}{extension}"
    ruta_archivo = CARPETA_PORTADAS_JUEGOS / nombre_archivo

    total = 0

    try:
        with ruta_archivo.open("wb") as destino:
            while bloque := await imagen.read(256 * 1024):
                total += len(bloque)

                if total > 8 * 1024 * 1024:
                    raise HTTPException(
                        status_code=413,
                        detail="La portada supera el límite de 8 MB"
                    )

                destino.write(bloque)

        if total == 0:
            raise HTTPException(
                status_code=400,
                detail="La portada está vacía"
            )

        return ruta_archivo, f"/imagenes/juegos/{nombre_archivo}"

    except Exception:
        ruta_archivo.unlink(missing_ok=True)
        raise

    finally:
        await imagen.close()


# AGREGAR JUEGO
@app.post("/catalogos/juegos", status_code=201)
async def agregar_juego(
    titulo: str = Form(...),
    categoria_filtro: str = Form(...),
    subcategoria: str = Form(""),
    descripcion_corta: str = Form(""),
    url_juego: str = Form(""),
    imagen: UploadFile | None = File(None),
    tecnico=Depends(obtener_tecnico_actual)
):
    titulo = titulo.strip()
    categoria_filtro = categoria_filtro.strip()

    if not titulo or not categoria_filtro:
        raise HTTPException(
            status_code=400,
            detail="El título y la categoría son obligatorios"
        )

    ruta_archivo = None

    try:
        ruta_archivo, ruta_imagen = await guardar_portada_juego(imagen)

        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    INSERT INTO juegos (
                        titulo, categoria_filtro, subcategoria,
                        descripcion_corta, imagen, url_juego, activo
                    )
                    VALUES (%s, %s, %s, %s, %s, %s, TRUE)
                    RETURNING *
                    """,
                    (
                        titulo,
                        categoria_filtro,
                        subcategoria.strip() or None,
                        descripcion_corta.strip() or None,
                        ruta_imagen,
                        url_juego.strip() or None
                    )
                )
                juego = cur.fetchone()

        return {
            "mensaje": "Juego registrado correctamente",
            "juego": juego
        }

    except UniqueViolation:
        if ruta_archivo:
            ruta_archivo.unlink(missing_ok=True)

        raise HTTPException(
            status_code=409,
            detail="Ya existe un juego con ese título"
        )

    except Exception:
        if ruta_archivo:
            ruta_archivo.unlink(missing_ok=True)
        raise


# EDITAR JUEGO
@app.put("/catalogos/juegos/{id_juego}")
async def editar_juego(
    id_juego: int,
    titulo: str = Form(...),
    categoria_filtro: str = Form(...),
    subcategoria: str = Form(""),
    descripcion_corta: str = Form(""),
    url_juego: str = Form(""),
    imagen: UploadFile | None = File(None),
    tecnico=Depends(obtener_tecnico_actual)
):
    titulo = titulo.strip()
    categoria_filtro = categoria_filtro.strip()

    if not titulo or not categoria_filtro:
        raise HTTPException(
            status_code=400,
            detail="El título y la categoría son obligatorios"
        )

    ruta_archivo = None

    try:
        with obtener_conexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT imagen
                    FROM juegos
                    WHERE id_juego = %s AND activo = TRUE
                    """,
                    (id_juego,)
                )
                juego_actual = cur.fetchone()

                if juego_actual is None:
                    raise HTTPException(
                        status_code=404,
                        detail="Juego no encontrado o inactivo"
                    )

                imagen_actual = juego_actual["imagen"]

                ruta_archivo, ruta_imagen_nueva = (
                    await guardar_portada_juego(imagen)
                )

                # Si no se selecciona otra portada,
                # se conserva la imagen existente.
                imagen_final = (
                    ruta_imagen_nueva
                    if ruta_imagen_nueva
                    else imagen_actual
                )

                cur.execute(
                    """
                    UPDATE juegos
                    SET titulo = %s,
                        categoria_filtro = %s,
                        subcategoria = %s,
                        descripcion_corta = %s,
                        imagen = %s,
                        url_juego = %s
                    WHERE id_juego = %s AND activo = TRUE
                    RETURNING *
                    """,
                    (
                        titulo,
                        categoria_filtro,
                        subcategoria.strip() or None,
                        descripcion_corta.strip() or None,
                        imagen_final,
                        url_juego.strip() or None,
                        id_juego
                    )
                )
                juego = cur.fetchone()

        return {
            "mensaje": "Juego actualizado correctamente",
            "juego": juego
        }

    except UniqueViolation:
        if ruta_archivo:
            ruta_archivo.unlink(missing_ok=True)

        raise HTTPException(
            status_code=409,
            detail="Ya existe otro juego con ese título"
        )

    except Exception:
        if ruta_archivo:
            ruta_archivo.unlink(missing_ok=True)
        raise
# ELIMINAR JUEGO (BAJA LOGICA)
@app.delete("/catalogos/juegos/{id_juego}")
def eliminar_juego(
    id_juego: int,
    tecnico=Depends(obtener_tecnico_actual)
):
    with obtener_conexion() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                UPDATE juegos
                SET activo = FALSE
                WHERE id_juego = %s AND activo = TRUE
                RETURNING id_juego, titulo, activo
                """,
                (id_juego,)
            )
            juego = cur.fetchone()

    if juego is None:
        raise HTTPException(
            status_code=404,
            detail="Juego no encontrado o ya inactivo"
        )

    return {"mensaje": "Juego desactivado correctamente", "juego": juego}
