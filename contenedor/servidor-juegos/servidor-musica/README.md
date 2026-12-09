# Servicio de Música (Jellyfin)

## Levantar desde cero
1. Clonar el repositorio y entrar a la carpeta del proyecto.
2. Crear `.env` a partir de `.env.example`:
   `cp .env.example .env`
3. Levantar los servicios:
   `docker compose up -d`

## Variables de entorno (`.env.example`)
* `MUSICA_DOMAIN`: nombre interno de la intranet para el servicio de música.
* `JELLYFIN_INTERNAL_PORT`: puerto interno del servicio Jellyfin.
* `JELLYFIN_API_KEY`: clave o token necesario para la integración (configurar localmente en `.env`).
