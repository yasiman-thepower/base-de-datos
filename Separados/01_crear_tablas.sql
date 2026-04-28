-- ============================================================
-- PROYECTO INTERMODULAR - ASIR 1º
-- Módulo: Gestión de Bases de Datos (0372)
-- Empresa: Agencia Espanito - Servicios Educativos y Migratorios
-- Estudiante: Yassin Mansouri
-- Archivo: 01_crear_tablas.sql
-- Descripción: Creación de la base de datos y todas las tablas
-- Gestor: MySQL 8.0
-- ============================================================

DROP DATABASE IF EXISTS espanito_db;
CREATE DATABASE espanito_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE espanito_db;

-- ------------------------------------------------------------
-- TABLA: asesores
-- Descripción: Personal interno de la agencia.
--              Cada asesor acompaña a varios estudiantes (1:N).
-- ------------------------------------------------------------
CREATE TABLE asesores (
    id_asesor    INT          NOT NULL AUTO_INCREMENT,
    nombre       VARCHAR(80)  NOT NULL,
    apellido     VARCHAR(80)  NOT NULL,
    email        VARCHAR(120) NOT NULL UNIQUE,
    telefono     VARCHAR(20),
    especialidad VARCHAR(100)
        COMMENT 'País o región de especialización',
    activo       TINYINT(1)   NOT NULL DEFAULT 1,
    fecha_alta   DATE         NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_asesor)
) COMMENT = 'Asesores y consultores de la agencia Espanito';

-- ------------------------------------------------------------
-- TABLA: universidades
-- Descripción: Instituciones europeas de educación superior
--              con acuerdos de colaboración con la agencia.
-- ------------------------------------------------------------
CREATE TABLE universidades (
    id_universidad  INT          NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(200) NOT NULL,
    pais            ENUM('España','Alemania','Francia',
                         'Paises Bajos','Reino Unido',
                         'Italia','Belgica','Suecia') NOT NULL,
    ciudad          VARCHAR(100) NOT NULL,
    ranking_mundial VARCHAR(20),
    sitio_web       VARCHAR(255),
    acreditada      TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id_universidad)
) COMMENT = 'Universidades europeas de destino';

-- ------------------------------------------------------------
-- TABLA: programas
-- Descripción: Oferta académica (grados, másteres, doctorados,
--              intercambios) de cada universidad.
-- Relación: Una universidad ofrece múltiples programas (1:N).
-- ------------------------------------------------------------
CREATE TABLE programas (
    id_programa        INT           NOT NULL AUTO_INCREMENT,
    id_universidad     INT           NOT NULL,
    nombre_programa    VARCHAR(200)  NOT NULL,
    nivel              ENUM('Bachillerato','Licenciatura',
                            'Maestria','Doctorado','Intercambio') NOT NULL,
    duracion_meses     SMALLINT      NOT NULL,
    coste_anual        DECIMAL(10,2) NOT NULL,
    idioma             VARCHAR(50)   NOT NULL DEFAULT 'Ingles',
    fecha_inicio       DATE,
    plazas_disponibles SMALLINT      DEFAULT NULL,
    PRIMARY KEY (id_programa),
    CONSTRAINT fk_prog_uni FOREIGN KEY (id_universidad)
        REFERENCES universidades(id_universidad)
        ON DELETE RESTRICT ON UPDATE CASCADE
) COMMENT = 'Programas académicos por universidad';

-- ------------------------------------------------------------
-- TABLA: estudiantes
-- Descripción: Clientes principales de la agencia.
--              Cada estudiante tiene un único asesor asignado.
-- ------------------------------------------------------------
CREATE TABLE estudiantes (
    id_estudiante    INT           NOT NULL AUTO_INCREMENT,
    id_asesor        INT,
    nombre           VARCHAR(80)   NOT NULL,
    apellido         VARCHAR(80)   NOT NULL,
    email            VARCHAR(120)  NOT NULL UNIQUE,
    telefono         VARCHAR(20),
    fecha_nacimiento DATE,
    nacionalidad     VARCHAR(80)   NOT NULL DEFAULT 'Irani',
    pasaporte        VARCHAR(20)   UNIQUE,
    pasaporte_expira DATE,
    nivel_educativo  VARCHAR(100),
    idiomas          VARCHAR(200),
    nota_media       DECIMAL(4,2)
        COMMENT 'Nota media del expediente académico',
    fecha_registro   DATE          NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_estudiante),
    CONSTRAINT fk_est_asesor FOREIGN KEY (id_asesor)
        REFERENCES asesores(id_asesor)
        ON DELETE SET NULL ON UPDATE CASCADE
) COMMENT = 'Estudiantes clientes de la agencia';

-- ------------------------------------------------------------
-- TABLA: solicitudes
-- Descripción: Candidatura de un estudiante a un programa.
-- Flujo de estados: Pendiente → En_proceso → Aceptada/Rechazada
-- Relación: Un estudiante puede tener múltiples solicitudes (1:N).
-- ------------------------------------------------------------
CREATE TABLE solicitudes (
    id_solicitud    INT      NOT NULL AUTO_INCREMENT,
    id_estudiante   INT      NOT NULL,
    id_programa     INT      NOT NULL,
    fecha_solicitud DATE     NOT NULL DEFAULT (CURRENT_DATE),
    estado          ENUM('Pendiente','En_proceso','Aceptada',
                         'Rechazada','Cancelada','Lista_espera')
                             NOT NULL DEFAULT 'Pendiente',
    prioridad       TINYINT  NOT NULL DEFAULT 1
        COMMENT '1 = primera opción del estudiante',
    notas           TEXT,
    fecha_respuesta DATE,
    PRIMARY KEY (id_solicitud),
    UNIQUE KEY uq_est_prog (id_estudiante, id_programa),
    CONSTRAINT fk_sol_est  FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes(id_estudiante)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_sol_prog FOREIGN KEY (id_programa)
        REFERENCES programas(id_programa)
        ON DELETE RESTRICT ON UPDATE CASCADE
) COMMENT = 'Solicitudes de admisión universitaria';

-- ------------------------------------------------------------
-- TABLA: tramites_visa
-- Descripción: Seguimiento completo del proceso de visado
--              de estudios de cada estudiante.
-- ------------------------------------------------------------
CREATE TABLE tramites_visa (
    id_tramite           INT          NOT NULL AUTO_INCREMENT,
    id_estudiante        INT          NOT NULL,
    id_solicitud         INT          NOT NULL,
    tipo_visa            ENUM('Estudio_corta_duracion',
                              'Estudio_larga_duracion',
                              'Schengen','Student_visa_UK') NOT NULL,
    pais_destino         VARCHAR(80)  NOT NULL,
    consulado            VARCHAR(200),
    fecha_inicio         DATE
        COMMENT 'Fecha de inicio del trámite',
    fecha_cita_consulado DATE,
    fecha_fin_prevista   DATE
        COMMENT 'Fecha estimada de resolución del visado',
    fecha_resolucion     DATE
        COMMENT 'Fecha real de resolución',
    estado_visa          ENUM('No_iniciado','Documentacion',
                              'Cita_pendiente','En_revision',
                              'Aprobada','Denegada','Cancelada')
                                      NOT NULL DEFAULT 'No_iniciado',
    numero_expediente    VARCHAR(50),
    notas                TEXT,
    PRIMARY KEY (id_tramite),
    CONSTRAINT fk_visa_est FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes(id_estudiante)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_visa_sol FOREIGN KEY (id_solicitud)
        REFERENCES solicitudes(id_solicitud)
        ON DELETE RESTRICT ON UPDATE CASCADE
) COMMENT = 'Trámites de visado de estudios';

-- ------------------------------------------------------------
-- TABLA: alojamientos
-- Descripción: Opciones habitacionales disponibles en los
--              destinos europeos gestionadas por la agencia.
-- ------------------------------------------------------------
CREATE TABLE alojamientos (
    id_alojamiento  INT           NOT NULL AUTO_INCREMENT,
    nombre          VARCHAR(200)  NOT NULL,
    tipo            ENUM('Residencia_universitaria','Piso_compartido',
                         'Homestay','Apartamento','Hotel_temporal') NOT NULL,
    pais            ENUM('España','Alemania','Francia',
                         'Paises Bajos','Reino Unido',
                         'Italia','Belgica','Suecia') NOT NULL,
    ciudad          VARCHAR(100)  NOT NULL,
    direccion       VARCHAR(300),
    precio_mes      DECIMAL(8,2)  NOT NULL,
    plazas_totales  SMALLINT      NOT NULL DEFAULT 1,
    plazas_libres   SMALLINT      NOT NULL DEFAULT 1,
    incluye_comidas TINYINT(1)    NOT NULL DEFAULT 0,
    incluye_wifi    TINYINT(1)    NOT NULL DEFAULT 1,
    contacto        VARCHAR(200),
    PRIMARY KEY (id_alojamiento),
    CONSTRAINT chk_plazas CHECK (plazas_libres <= plazas_totales)
) COMMENT = 'Opciones de alojamiento en destinos europeos';

-- ------------------------------------------------------------
-- TABLA: reservas_alojamiento
-- Descripción: Asignación de un alojamiento a un estudiante
--              para su período de estudios.
-- ------------------------------------------------------------
CREATE TABLE reservas_alojamiento (
    id_reserva      INT           NOT NULL AUTO_INCREMENT,
    id_estudiante   INT           NOT NULL,
    id_alojamiento  INT           NOT NULL,
    fecha_entrada   DATE          NOT NULL,
    fecha_salida    DATE          NOT NULL,
    estado          ENUM('Pendiente','Confirmada',
                         'Cancelada','Completada')
                                  NOT NULL DEFAULT 'Pendiente',
    precio_total    DECIMAL(10,2),
    notas           TEXT,
    PRIMARY KEY (id_reserva),
    CONSTRAINT fk_res_est  FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes(id_estudiante)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_res_aloj FOREIGN KEY (id_alojamiento)
        REFERENCES alojamientos(id_alojamiento)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_fechas CHECK (fecha_salida > fecha_entrada)
) COMMENT = 'Reservas de alojamiento para estudiantes';

-- ------------------------------------------------------------
-- TABLA: documentos
-- Descripción: Archivos y certificados del expediente de cada
--              estudiante (pasaporte, títulos, idiomas, etc.).
-- ------------------------------------------------------------
CREATE TABLE documentos (
    id_documento   INT          NOT NULL AUTO_INCREMENT,
    id_estudiante  INT          NOT NULL,
    tipo           ENUM('Pasaporte','Titulo_bachiller','Transcripcion',
                        'Carta_motivacion','Carta_recomendacion',
                        'Certificado_idioma','Foto','Otro') NOT NULL,
    ruta_archivo   VARCHAR(300) NOT NULL,
    fecha_subida   DATE         NOT NULL DEFAULT (CURRENT_DATE),
    verificado     TINYINT(1)   NOT NULL DEFAULT 0,
    verificado_por INT          COMMENT 'id_asesor que verificó el documento',
    PRIMARY KEY (id_documento),
    CONSTRAINT fk_doc_est    FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes(id_estudiante)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_doc_asesor FOREIGN KEY (verificado_por)
        REFERENCES asesores(id_asesor)
        ON DELETE SET NULL ON UPDATE CASCADE
) COMMENT = 'Documentos del expediente de cada estudiante';

-- ------------------------------------------------------------
-- TABLA: citas
-- Descripción: Sesiones de asesoramiento programadas entre
--              estudiantes y asesores (académico, visa, aloj.).
-- ------------------------------------------------------------
CREATE TABLE citas (
    id_cita       INT       NOT NULL AUTO_INCREMENT,
    id_estudiante INT       NOT NULL,
    id_asesor     INT       NOT NULL,
    tipo          ENUM('Asesoramiento_academico','Tramite_visa',
                       'Gestion_alojamiento','Seguimiento',
                       'Primera_consulta') NOT NULL DEFAULT 'Primera_consulta',
    fecha_hora    DATETIME  NOT NULL,
    duracion_min  SMALLINT  NOT NULL DEFAULT 60,
    modalidad     ENUM('Presencial','Videoconferencia','Telefonica')
                            NOT NULL DEFAULT 'Videoconferencia',
    resultado     TEXT      COMMENT 'Resultado o conclusión de la cita',
    notas         TEXT,
    completada    TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (id_cita),
    CONSTRAINT fk_cita_est    FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes(id_estudiante)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cita_asesor FOREIGN KEY (id_asesor)
        REFERENCES asesores(id_asesor)
        ON DELETE RESTRICT ON UPDATE CASCADE
) COMMENT = 'Citas de asesoramiento entre estudiantes y asesores';

-- ------------------------------------------------------------
-- TABLA: pagos
-- Descripción: Registro económico de todos los servicios
--              prestados por la agencia.
-- ------------------------------------------------------------
CREATE TABLE pagos (
    id_pago       INT           NOT NULL AUTO_INCREMENT,
    id_estudiante INT           NOT NULL,
    tipo_servicio ENUM('Gestion_admision','Tramite_visa',
                       'Reserva_alojamiento','Consultoria',
                       'Traduccion_documentos','Pack_completo','Otro')
                                NOT NULL
        COMMENT 'Tipo de servicio facturado',
    monto         DECIMAL(10,2) NOT NULL,
    fecha_pago    DATE          NOT NULL DEFAULT (CURRENT_DATE),
    metodo        ENUM('Transferencia','Tarjeta',
                       'Efectivo','PayPal') NOT NULL,
    estado        ENUM('Pendiente','Pagado',
                       'Reembolsado','Fallido') NOT NULL DEFAULT 'Pendiente',
    referencia    VARCHAR(80)   UNIQUE,
    PRIMARY KEY (id_pago),
    CONSTRAINT fk_pago_est FOREIGN KEY (id_estudiante)
        REFERENCES estudiantes(id_estudiante)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_monto CHECK (monto > 0)
) COMMENT = 'Pagos por todos los servicios de la agencia';

-- ============================================================
-- FIN DEL SCRIPT - 11 tablas creadas
-- ============================================================
