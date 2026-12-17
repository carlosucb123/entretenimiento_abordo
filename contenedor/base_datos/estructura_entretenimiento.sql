--
-- PostgreSQL database dump
--

\restrict OA2SQPS3zBOh2JlB7i2RhDNn6ESOp3XaRt68BRygvgB2ssclV6fMy6ILngQN7cv

-- Dumped from database version 17.12
-- Dumped by pg_dump version 17.12

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: Peliculas_daner; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."Peliculas_daner" (
    id_pelicula integer NOT NULL,
    id_externo character varying(50) NOT NULL,
    titulo character varying(200) NOT NULL,
    categoria character varying(100) NOT NULL,
    descripcion text,
    portada character varying(255),
    tipo_video character varying(20) NOT NULL,
    url_video text NOT NULL,
    disponible boolean DEFAULT true NOT NULL,
    fecha_registro timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    url_trailer text,
    tipo_trailer character varying(30)
);


--
-- Name: Peliculas_daner_id_pelicula_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public."Peliculas_daner" ALTER COLUMN id_pelicula ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public."Peliculas_daner_id_pelicula_seq"
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: auditoria_tecnicos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditoria_tecnicos (
    id_auditoria bigint NOT NULL,
    id_tecnico integer NOT NULL,
    accion character varying(20) NOT NULL,
    modulo character varying(30) NOT NULL,
    id_registro integer,
    descripcion text,
    datos_anteriores jsonb,
    datos_nuevos jsonb,
    fecha_hora timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT auditoria_tecnicos_accion_check CHECK (((accion)::text = ANY ((ARRAY['CREAR'::character varying, 'EDITAR'::character varying, 'DESACTIVAR'::character varying, 'ACTIVAR'::character varying, 'ELIMINAR'::character varying])::text[]))),
    CONSTRAINT auditoria_tecnicos_modulo_check CHECK (((modulo)::text = ANY ((ARRAY['PASAJEROS'::character varying, 'PELICULAS'::character varying, 'JUEGOS'::character varying, 'MUSICA'::character varying, 'PERFIL'::character varying])::text[])))
);


--
-- Name: auditoria_tecnicos_id_auditoria_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.auditoria_tecnicos ALTER COLUMN id_auditoria ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.auditoria_tecnicos_id_auditoria_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: historial_pasajeros_contenido; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.historial_pasajeros_contenido (
    id_contenido_pasajero integer NOT NULL,
    id_pasajero integer NOT NULL,
    id_pelicula integer,
    id_juego integer,
    id_musica integer,
    fecha_acceso timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    fecha_finalizacion timestamp without time zone,
    estado character varying(20) DEFAULT 'en_progreso'::character varying NOT NULL,
    tiempo_uso_segundos integer DEFAULT 0 NOT NULL,
    progreso_segundos integer DEFAULT 0 NOT NULL,
    CONSTRAINT chk_estado_contenido CHECK (((estado)::text = ANY ((ARRAY['iniciado'::character varying, 'en_progreso'::character varying, 'finalizado'::character varying, 'cancelado'::character varying])::text[]))),
    CONSTRAINT chk_fechas CHECK (((fecha_finalizacion IS NULL) OR (fecha_finalizacion >= fecha_acceso))),
    CONSTRAINT chk_tiempos_no_negativos CHECK (((tiempo_uso_segundos >= 0) AND (progreso_segundos >= 0))),
    CONSTRAINT chk_un_solo_contenido CHECK ((num_nonnulls(id_pelicula, id_juego, id_musica) = 1))
);


--
-- Name: historial_pasajeros_contenido_id_contenido_pasajero_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.historial_pasajeros_contenido ALTER COLUMN id_contenido_pasajero ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.historial_pasajeros_contenido_id_contenido_pasajero_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: juegos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.juegos (
    id_juego integer NOT NULL,
    titulo character varying(100) NOT NULL,
    categoria_filtro character varying(50) NOT NULL,
    subcategoria character varying(100),
    descripcion_corta text,
    imagen character varying(255),
    url_juego character varying(255),
    activo boolean DEFAULT true NOT NULL
);


--
-- Name: juegos_id_juego_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.juegos ALTER COLUMN id_juego ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.juegos_id_juego_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: musicas_RUBY; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public."musicas_RUBY" (
    id_musica integer NOT NULL,
    id_externo character varying(32) NOT NULL,
    nombre character varying(200) NOT NULL,
    artistas text[] NOT NULL,
    album character varying(200),
    contenedor character varying(20) DEFAULT 'mp3'::character varying NOT NULL,
    es_mock boolean DEFAULT false NOT NULL,
    ruta_stream text NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    fecha_registro timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    portada character varying(255),
    archivo_mp3 character varying(255)
);


--
-- Name: musicas_id_musica_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.musicas_id_musica_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: musicas_id_musica_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.musicas_id_musica_seq OWNED BY public."musicas_RUBY".id_musica;


--
-- Name: tecnicos_mantenimiento; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tecnicos_mantenimiento (
    id_tecnico integer NOT NULL,
    nombre character varying(120) NOT NULL,
    carnet_identidad character varying(30) NOT NULL,
    correo character varying(150) NOT NULL,
    celular character varying(20),
    contrasena_hash character varying(255) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    debe_cambiar_contrasena boolean DEFAULT true NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: tecnicos_mantenimiento_id_tecnico_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tecnicos_mantenimiento ALTER COLUMN id_tecnico ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tecnicos_mantenimiento_id_tecnico_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: usuarios_pasajeros; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios_pasajeros (
    id_pasajero integer NOT NULL,
    id_tecnico integer NOT NULL,
    nombre character varying(120) NOT NULL,
    numero_celular character varying(20) NOT NULL,
    carnet_identidad character varying(30) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    fecha_registro timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: usuarios_pasajeros_id_pasajero_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.usuarios_pasajeros ALTER COLUMN id_pasajero ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.usuarios_pasajeros_id_pasajero_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: musicas_RUBY id_musica; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."musicas_RUBY" ALTER COLUMN id_musica SET DEFAULT nextval('public.musicas_id_musica_seq'::regclass);


--
-- Name: Peliculas_daner Peliculas_daner_id_externo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Peliculas_daner"
    ADD CONSTRAINT "Peliculas_daner_id_externo_key" UNIQUE (id_externo);


--
-- Name: Peliculas_daner Peliculas_daner_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."Peliculas_daner"
    ADD CONSTRAINT "Peliculas_daner_pkey" PRIMARY KEY (id_pelicula);


--
-- Name: auditoria_tecnicos auditoria_tecnicos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_tecnicos
    ADD CONSTRAINT auditoria_tecnicos_pkey PRIMARY KEY (id_auditoria);


--
-- Name: historial_pasajeros_contenido historial_pasajeros_contenido_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historial_pasajeros_contenido
    ADD CONSTRAINT historial_pasajeros_contenido_pkey PRIMARY KEY (id_contenido_pasajero);


--
-- Name: juegos juegos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.juegos
    ADD CONSTRAINT juegos_pkey PRIMARY KEY (id_juego);


--
-- Name: juegos juegos_titulo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.juegos
    ADD CONSTRAINT juegos_titulo_key UNIQUE (titulo);


--
-- Name: musicas_RUBY musicas_id_externo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."musicas_RUBY"
    ADD CONSTRAINT musicas_id_externo_key UNIQUE (id_externo);


--
-- Name: musicas_RUBY musicas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public."musicas_RUBY"
    ADD CONSTRAINT musicas_pkey PRIMARY KEY (id_musica);


--
-- Name: tecnicos_mantenimiento tecnicos_mantenimiento_carnet_identidad_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tecnicos_mantenimiento
    ADD CONSTRAINT tecnicos_mantenimiento_carnet_identidad_key UNIQUE (carnet_identidad);


--
-- Name: tecnicos_mantenimiento tecnicos_mantenimiento_correo_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tecnicos_mantenimiento
    ADD CONSTRAINT tecnicos_mantenimiento_correo_key UNIQUE (correo);


--
-- Name: tecnicos_mantenimiento tecnicos_mantenimiento_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tecnicos_mantenimiento
    ADD CONSTRAINT tecnicos_mantenimiento_pkey PRIMARY KEY (id_tecnico);


--
-- Name: usuarios_pasajeros usuarios_pasajeros_carnet_identidad_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios_pasajeros
    ADD CONSTRAINT usuarios_pasajeros_carnet_identidad_key UNIQUE (carnet_identidad);


--
-- Name: usuarios_pasajeros usuarios_pasajeros_numero_celular_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios_pasajeros
    ADD CONSTRAINT usuarios_pasajeros_numero_celular_key UNIQUE (numero_celular);


--
-- Name: usuarios_pasajeros usuarios_pasajeros_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios_pasajeros
    ADD CONSTRAINT usuarios_pasajeros_pkey PRIMARY KEY (id_pasajero);


--
-- Name: idx_auditoria_fecha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_auditoria_fecha ON public.auditoria_tecnicos USING btree (fecha_hora DESC);


--
-- Name: idx_auditoria_tecnico; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_auditoria_tecnico ON public.auditoria_tecnicos USING btree (id_tecnico);


--
-- Name: auditoria_tecnicos fk_auditoria_tecnico; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditoria_tecnicos
    ADD CONSTRAINT fk_auditoria_tecnico FOREIGN KEY (id_tecnico) REFERENCES public.tecnicos_mantenimiento(id_tecnico);


--
-- Name: historial_pasajeros_contenido fk_historial_juego; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historial_pasajeros_contenido
    ADD CONSTRAINT fk_historial_juego FOREIGN KEY (id_juego) REFERENCES public.juegos(id_juego);


--
-- Name: historial_pasajeros_contenido fk_historial_musica; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historial_pasajeros_contenido
    ADD CONSTRAINT fk_historial_musica FOREIGN KEY (id_musica) REFERENCES public."musicas_RUBY"(id_musica);


--
-- Name: historial_pasajeros_contenido fk_historial_pasajero; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historial_pasajeros_contenido
    ADD CONSTRAINT fk_historial_pasajero FOREIGN KEY (id_pasajero) REFERENCES public.usuarios_pasajeros(id_pasajero);


--
-- Name: historial_pasajeros_contenido fk_historial_pelicula; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historial_pasajeros_contenido
    ADD CONSTRAINT fk_historial_pelicula FOREIGN KEY (id_pelicula) REFERENCES public."Peliculas_daner"(id_pelicula);


--
-- Name: usuarios_pasajeros fk_pasajero_tecnico; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios_pasajeros
    ADD CONSTRAINT fk_pasajero_tecnico FOREIGN KEY (id_tecnico) REFERENCES public.tecnicos_mantenimiento(id_tecnico);


--
-- PostgreSQL database dump complete
--

\unrestrict OA2SQPS3zBOh2JlB7i2RhDNn6ESOp3XaRt68BRygvgB2ssclV6fMy6ILngQN7cv

