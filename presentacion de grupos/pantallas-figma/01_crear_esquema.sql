
SET NOCOUNT ON;

-- =============================================
-- ELIMINAR TABLAS EXISTENTES
-- =============================================

IF OBJECT_ID('dbo.IncidenteRutaAzure', 'U') IS NOT NULL
    DROP TABLE dbo.IncidenteRutaAzure;

IF OBJECT_ID('dbo.IncidentesAzure', 'U') IS NOT NULL
    DROP TABLE dbo.IncidentesAzure;

IF OBJECT_ID('dbo.DemandaParadasAzure', 'U') IS NOT NULL
    DROP TABLE dbo.DemandaParadasAzure;

IF OBJECT_ID('dbo.ViajesAzure', 'U') IS NOT NULL
    DROP TABLE dbo.ViajesAzure;

IF OBJECT_ID('dbo.VehiculosAzure', 'U') IS NOT NULL
    DROP TABLE dbo.VehiculosAzure;

IF OBJECT_ID('dbo.ParadasAzure', 'U') IS NOT NULL
    DROP TABLE dbo.ParadasAzure;

IF OBJECT_ID('dbo.RutasAzure', 'U') IS NOT NULL
    DROP TABLE dbo.RutasAzure;


-- =============================================
-- 1. TABLA DE RUTAS
-- =============================================

CREATE TABLE dbo.RutasAzure (
    AnioFuente SMALLINT NOT NULL,
    RutaHistoricaId NVARCHAR(30) NOT NULL,
    CodigoRuta NVARCHAR(20) NOT NULL,
    NombreRuta NVARCHAR(120) NOT NULL,
    Origen NVARCHAR(80) NOT NULL,
    Destino NVARCHAR(80) NOT NULL,
    VigenciaDesde DATE NOT NULL,
    VigenciaHasta DATE NOT NULL,
    Estado NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_RutasAzure
        PRIMARY KEY (AnioFuente, RutaHistoricaId)
);


-- =============================================
-- 2. TABLA DE PARADAS
-- =============================================

CREATE TABLE dbo.ParadasAzure (
    AnioFuente SMALLINT NOT NULL,
    ParadaHistoricaId NVARCHAR(30) NOT NULL,
    CodigoPublicado NVARCHAR(20) NOT NULL,
    NombreParada NVARCHAR(120) NOT NULL,
    Zona NVARCHAR(40) NOT NULL,
    Latitud DECIMAL(9,6) NOT NULL,
    Longitud DECIMAL(9,6) NOT NULL,
    VigenciaDesde DATE NOT NULL,
    VigenciaHasta DATE NOT NULL,
    Estado NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_ParadasAzure
        PRIMARY KEY (AnioFuente, ParadaHistoricaId)
);


-- =============================================
-- 3. TABLA DE VEHÍCULOS
-- =============================================

CREATE TABLE dbo.VehiculosAzure (
    AnioFuente SMALLINT NOT NULL,
    VehiculoId NVARCHAR(20) NOT NULL,
    Placa NVARCHAR(20) NOT NULL,
    TipoVehiculo NVARCHAR(30) NOT NULL,
    CapacidadEfectiva INT NOT NULL,
    VigenciaDesde DATE NOT NULL,
    VigenciaHasta DATE NOT NULL,
    Estado NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_VehiculosAzure
        PRIMARY KEY (AnioFuente, VehiculoId)
);


-- =============================================
-- 4. TABLA DE VIAJES
-- =============================================

CREATE TABLE dbo.ViajesAzure (
    AnioFuente SMALLINT NOT NULL,
    ViajeId NVARCHAR(30) NOT NULL,
    RutaHistoricaId NVARCHAR(30) NOT NULL,
    VehiculoId NVARCHAR(20) NOT NULL,
    FechaServicio DATE NOT NULL,
    HoraProgramada TIME NOT NULL,
    HoraSalida TIME NOT NULL,
    HoraLlegada TIME NOT NULL,
    ValidacionesTarjeta INT NOT NULL,
    KmRecorridos DECIMAL(8,1) NOT NULL,
    EstadoViaje NVARCHAR(20) NOT NULL,

    CONSTRAINT PK_ViajesAzure
        PRIMARY KEY (AnioFuente, ViajeId),

    CONSTRAINT FK_Viajes_Rutas
        FOREIGN KEY (AnioFuente, RutaHistoricaId)
        REFERENCES dbo.RutasAzure (AnioFuente, RutaHistoricaId),

    CONSTRAINT FK_Viajes_Vehiculos
        FOREIGN KEY (AnioFuente, VehiculoId)
        REFERENCES dbo.VehiculosAzure (AnioFuente, VehiculoId)
);


-- =============================================
-- 5. TABLA DE DEMANDA POR PARADAS
-- =============================================

CREATE TABLE dbo.DemandaParadasAzure (
    AnioFuente SMALLINT NOT NULL,
    DemandaId NVARCHAR(30) NOT NULL,
    FechaServicio DATE NOT NULL,
    RutaHistoricaId NVARCHAR(30) NOT NULL,
    ParadaHistoricaId NVARCHAR(30) NOT NULL,
    Franja NVARCHAR(20) NOT NULL,
    ValidacionesTarjeta INT NOT NULL,
    Descensos INT NOT NULL,
    DemandaNoAtendida INT NOT NULL,
    Metodo NVARCHAR(30) NOT NULL,

    CONSTRAINT PK_DemandaParadasAzure
        PRIMARY KEY (AnioFuente, DemandaId),

    CONSTRAINT FK_Demanda_Rutas
        FOREIGN KEY (AnioFuente, RutaHistoricaId)
        REFERENCES dbo.RutasAzure (AnioFuente, RutaHistoricaId),

    CONSTRAINT FK_Demanda_Paradas
        FOREIGN KEY (AnioFuente, ParadaHistoricaId)
        REFERENCES dbo.ParadasAzure (AnioFuente, ParadaHistoricaId)
);


-- =============================================
-- 6. TABLA DE INCIDENTES
-- =============================================

CREATE TABLE dbo.IncidentesAzure (
    AnioFuente SMALLINT NOT NULL,
    IncidenteId NVARCHAR(30) NOT NULL,
    TipoIncidente NVARCHAR(30) NOT NULL,
    Severidad NVARCHAR(15) NOT NULL,
    FechaHoraInicio DATETIME2(0) NOT NULL,
    FechaHoraFin DATETIME2(0) NOT NULL,
    FechaHoraRegistro DATETIME2(0) NOT NULL,
    VehiculoId NVARCHAR(20) NULL,
    Descripcion NVARCHAR(200) NOT NULL,

    CONSTRAINT PK_IncidentesAzure
        PRIMARY KEY (AnioFuente, IncidenteId),

    CONSTRAINT FK_Incidentes_Vehiculos
        FOREIGN KEY (AnioFuente, VehiculoId)
        REFERENCES dbo.VehiculosAzure (AnioFuente, VehiculoId)
);


-- =============================================
-- 7. TABLA INTERMEDIA INCIDENTES Y RUTAS
-- =============================================

CREATE TABLE dbo.IncidenteRutaAzure (
    AnioFuente SMALLINT NOT NULL,
    IncidenteId NVARCHAR(30) NOT NULL,
    RutaHistoricaId NVARCHAR(30) NOT NULL,
    EsPrincipal BIT NOT NULL,

    CONSTRAINT PK_IncidenteRutaAzure
        PRIMARY KEY (AnioFuente, IncidenteId, RutaHistoricaId),

    CONSTRAINT FK_IncidenteRuta_Incidentes
        FOREIGN KEY (AnioFuente, IncidenteId)
        REFERENCES dbo.IncidentesAzure (AnioFuente, IncidenteId),

    CONSTRAINT FK_IncidenteRuta_Rutas
        FOREIGN KEY (AnioFuente, RutaHistoricaId)
        REFERENCES dbo.RutasAzure (AnioFuente, RutaHistoricaId)
);


-- =============================================
-- 8. CREACIÓN DE ÍNDICES
-- =============================================

CREATE INDEX IX_ViajesAzure_FechaRuta
    ON dbo.ViajesAzure (FechaServicio, RutaHistoricaId);

CREATE INDEX IX_DemandaAzure_FechaFranja
    ON dbo.DemandaParadasAzure (FechaServicio, Franja);


-- =============================================
-- FIN DEL SCRIPT
-- =============================================

GO

