# Entretenimiento a Bordo - Servidor de Peliculas

## Descripcion
Servidor de peliculas desarrollado con Docker Compose y Nginx.
Proporciona un catalogo JSON, portadas JPG y videos HLS.

## Contenido
- 10 peliculas registradas.
- 2 peliculas disponibles para reproduccion.
- 8 peliculas de exhibicion sin video.
- 10 portadas JPG alojadas localmente.

## Requisitos
- Docker
- Docker Compose

## Iniciar
sudo docker compose up -d

## Detener
sudo docker compose down

## Puerto
TCP 8080 (host) -> 80 (contenedor).

## Catalogo
http://localhost:8080/catalogo.json

## Videos disponibles
- Big Buck Bunny: /videos/pelicula1/index.m3u8
- Caminandes: /videos/pelicula3/index.m3u8

## Portadas
Las imagenes se encuentran en /img/:
- big-buck-bunny.jpg
- caminandes.jpg
- interstellar.jpg
- inception.jpg
- coco.jpg
- toy-story.jpg
- jurassic-park.jpg
- avatar.jpg
- rey-leon.jpg
- spider-man.jpg

## Integracion
El frontend debe consultar catalogo.json y construir las URLs
utilizando la direccion base del servidor y las rutas relativas.

Los videos utilizan HLS (.m3u8) y sus segmentos (.ts).
Los registros sin contenido tienen disponible=false y url_video=null.

Nginx tiene CORS habilitado para GET, HEAD y OPTIONS.

IMPORTANTE:
localhost solo funciona en el equipo donde se ejecuta Docker.
Para acceder desde otro equipo se necesita una direccion de red accesible.
