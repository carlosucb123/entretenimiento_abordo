
from fastapi import FastAPI, HTTPException, Response
from pydantic import BaseModel

app = FastAPI(title="Préstamos del laboratorio", root_path="/api")

# Datos en memoria: se pierden al reiniciar la API
prestamos = [
    {"id": 1, "id_est": 7, "id_equipo": 3, "estado": "activo"},
    {"id": 2, "id_est": 9, "id_equipo": 5, "estado": "devuelto"},
]
siguiente_id = 3


class PrestamoNuevo(BaseModel):
    id_est: int
    id_equipo: int


class CambioEstado(BaseModel):
    estado: str


def buscar(id: int):
    for p in prestamos:
        if p["id"] == id:
            return p

    raise HTTPException(
        status_code=404,
        detail={
            "error": "no_existe",
            "mensaje": f"El préstamo {id} no existe"
        }
    )


@app.get("/prestamos")
def listar(estado: str | None = None):
    if estado:
        return [p for p in prestamos if p["estado"] == estado]
    return prestamos


@app.get("/prestamos/{id}")
def consultar(id: int):
    return buscar(id)


@app.post("/prestamos", status_code=201)
def crear(datos: PrestamoNuevo, response: Response):
    global siguiente_id

    for p in prestamos:
        if p["id_equipo"] == datos.id_equipo and p["estado"] == "activo":
            raise HTTPException(
                status_code=409,
                detail={
                    "error": "equipo_prestado",
                    "mensaje": f"El equipo {datos.id_equipo} ya está prestado"
                }
            )

    nuevo = {
        "id": siguiente_id,
        "id_est": datos.id_est,
        "id_equipo": datos.id_equipo,
        "estado": "activo"
    }

    prestamos.append(nuevo)
    siguiente_id += 1
    response.headers["Location"] = f"/api/prestamos/{nuevo['id']}"
    return nuevo


@app.patch("/prestamos/{id}")
def cambiar_estado(id: int, datos: CambioEstado):
    p = buscar(id)

    if datos.estado not in ("activo", "devuelto"):
        raise HTTPException(
            status_code=400,
            detail={
                "error": "estado_invalido",
                "mensaje": "El estado debe ser activo o devuelto"
            }
        )

    p["estado"] = datos.estado
    return p


@app.delete("/prestamos/{id}", status_code=204)
def eliminar(id: int):
    p = buscar(id)
    prestamos.remove(p)
