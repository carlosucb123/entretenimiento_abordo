# Base de datos - Entretenimiento a Bordo

## Archivos

- `estructura_entretenimiento.sql`: estructura SQL de la base de datos.
- `entretenimiento_demo.dump`: respaldo anonimizado en formato CUSTOM de PostgreSQL.

## Requisitos

- Docker instalado.
- PostgreSQL 17 o compatible.
- Contenedor PostgreSQL llamado `entretenimiento-db`.
- Usuario PostgreSQL `entretenimiento_admin`.

## Restauración

Desde la raíz del repositorio, ejecutar:

    docker exec entretenimiento-db psql -U entretenimiento_admin -d postgres -c "CREATE DATABASE entretenimiento_demo;"

    docker exec -i entretenimiento-db pg_restore --no-owner --no-acl -U entretenimiento_admin -d entretenimiento_demo < contenedor/base_datos/entretenimiento_demo.dump

La base de destino debe estar vacía y no debe existir previamente.

## Técnicos de demostración

Contraseña compartida: `Demo1234!`

| ID | Nombre | Correo | Carnet | Celular |
|---|---|---|---|---|
| 1 | Tecnico Demo 01 | tecnico1@demo.local | DEMO-TEC-1 | 70010001 |
| 2 | Tecnico Demo 02 | tecnico2@demo.local | DEMO-TEC-2 | 70010002 |
| 3 | Tecnico Demo 03 | tecnico3@demo.local | DEMO-TEC-3 | 70010003 |

El inicio de sesión técnico requiere correo, nombre, celular, carnet y contraseña.

## Pasajeros de demostración

| ID | Nombre | Carnet | Celular |
|---|---|---|---|
| 1 | Pasajero Demo 01 | DEMO-PAS-1 | 70020001 |
| 5 | Pasajero Demo 05 | DEMO-PAS-5 | 70020005 |
| 6 | Pasajero Demo 06 | DEMO-PAS-6 | 70020006 |
| 7 | Pasajero Demo 07 | DEMO-PAS-7 | 70020007 |
| 9 | Pasajero Demo 09 | DEMO-PAS-9 | 70020009 |
| 10 | Pasajero Demo 10 | DEMO-PAS-10 | 70020010 |
| 12 | Pasajero Demo 12 | DEMO-PAS-12 | 70020012 |
| 14 | Pasajero Demo 14 | DEMO-PAS-14 | 70020014 |

El inicio de sesión de pasajeros requiere nombre, carnet y celular. No utilizan contraseña.

## Contenido del respaldo

| Tabla | Registros |
|---|---:|
| Peliculas_daner | 11 |
| auditoria_tecnicos | 12 |
| historial_pasajeros_contenido | 0 |
| juegos | 21 |
| musicas_RUBY | 14 |
| tecnicos_mantenimiento | 3 |
| usuarios_pasajeros | 8 |
| **Total** | **69** |

## Seguridad

- El respaldo contiene datos preparados para demostración.
- Las credenciales son públicas y exclusivas para pruebas.
- No utilizar estas cuentas en producción.
- No publicar archivos `.env`, contraseñas reales ni respaldos originales.
