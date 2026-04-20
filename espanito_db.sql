-- ============================================================
-- PROYECTO INTERMODULAR - ASIR 1º
-- Módulo: Gestión de Bases de Datos (0372)
-- Empresa: Agencia Espanito - Servicios Educativos y Migratorios
-- Estudiante: Yassin Mansouri
-- Servicios: Admisión universitaria · Visado · Alojamiento
--            · Asesoramiento académico
-- Cobertura: Europa (España, Alemania, Francia, Países Bajos, UK)
-- Gestor: MySQL 8.0
-- ============================================================


-- ============================================================
-- SECCIÓN 1: CREACIÓN DE LA BASE DE DATOS Y TABLAS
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
--              prestados por la agencia (gestión, visado,
--              alojamiento, asesoría, traducciones, etc.).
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
-- SECCIÓN 2: INSERCIÓN DE DATOS DE EJEMPLO
-- ============================================================

-- ------------------------------------------------------------
-- ASESORES
-- ------------------------------------------------------------
INSERT INTO asesores (nombre, apellido, email, telefono, especialidad) VALUES
('Sara',   'Garcia',    'sara.garcia@espanito.com',    '+34 612 111 001', 'Alemania y Paises Bajos'),
('Ahmed',  'Al-Rashid', 'ahmed.rashid@espanito.com',   '+34 612 111 002', 'Reino Unido'),
('Laura',  'Martinez',  'laura.martinez@espanito.com', '+34 612 111 003', 'Francia y Belgica'),
('Carlos', 'Romero',    'carlos.romero@espanito.com',  '+34 612 111 004', 'España e Italia');

-- ------------------------------------------------------------
-- UNIVERSIDADES
-- ------------------------------------------------------------
INSERT INTO universidades (nombre, pais, ciudad, ranking_mundial, sitio_web) VALUES
('Technische Universitat Munchen',    'Alemania',     'Munich',     'TOP 50',  'https://www.tum.de'),
('Ludwig-Maximilians-Universitat',    'Alemania',     'Munich',     'TOP 100', 'https://www.lmu.de'),
('University of Manchester',          'Reino Unido',  'Manchester', 'TOP 100', 'https://www.manchester.ac.uk'),
('University College London',         'Reino Unido',  'Londres',    'TOP 20',  'https://www.ucl.ac.uk'),
('Universite Paris-Saclay',           'Francia',      'Paris',      'TOP 20',  'https://www.universite-paris-saclay.fr'),
('Sorbonne Universite',               'Francia',      'Paris',      'TOP 100', 'https://www.sorbonne-universite.fr'),
('Delft University of Technology',    'Paises Bajos', 'Delft',      'TOP 60',  'https://www.tudelft.nl'),
('Universidad Complutense de Madrid', 'España',       'Madrid',     'TOP 300', 'https://www.ucm.es');

-- ------------------------------------------------------------
-- PROGRAMAS
-- ------------------------------------------------------------
INSERT INTO programas (id_universidad, nombre_programa, nivel, duracion_meses, coste_anual, idioma, fecha_inicio, plazas_disponibles) VALUES
(1, 'Bachelor Informatik',                'Licenciatura', 48,  500.00,   'Aleman',  '2025-10-01', 80),
(1, 'Master Software Engineering',        'Maestria',     24,  1000.00,  'Ingles',  '2025-10-01', 40),
(1, 'Master Data Engineering',            'Maestria',     24,  1000.00,  'Ingles',  '2025-10-01', 35),
(2, 'Bachelor Medieninformatik',          'Licenciatura', 48,  500.00,   'Aleman',  '2025-10-01', 60),
(3, 'BSc Computer Science',               'Licenciatura', 36,  18000.00, 'Ingles',  '2025-09-22', 120),
(3, 'MSc Data Science',                   'Maestria',     12,  22000.00, 'Ingles',  '2025-09-22', 50),
(4, 'MSc Computer Science',               'Maestria',     12,  28000.00, 'Ingles',  '2025-09-15', 45),
(4, 'BSc Artificial Intelligence',        'Licenciatura', 36,  25000.00, 'Ingles',  '2025-09-15', 60),
(5, 'Master Informatique',                'Maestria',     24,  3000.00,  'Frances', '2025-09-10', 50),
(5, 'Licence Mathematiques-Informatique', 'Licenciatura', 36,  2500.00,  'Frances', '2025-09-10', 70),
(7, 'BSc Computer Science Engineering',   'Licenciatura', 36,  10000.00, 'Ingles',  '2025-09-01', 100),
(7, 'MSc Computer Science',               'Maestria',     24,  14000.00, 'Ingles',  '2025-09-01', 60),
(8, 'Grado Ingenieria Informatica',       'Licenciatura', 48,  1200.00,  'Español', '2025-09-15', 150),
(8, 'Master Ciberseguridad',              'Maestria',     12,  2500.00,  'Español', '2025-09-15', 30);

-- ------------------------------------------------------------
-- ESTUDIANTES
-- ------------------------------------------------------------
INSERT INTO estudiantes (id_asesor, nombre, apellido, email, telefono, fecha_nacimiento, pasaporte, pasaporte_expira, nivel_educativo, idiomas, nota_media) VALUES
(1, 'Ali',    'Mohammadi', 'ali.mohammadi@email.com',   '+98 911 100 0001', '2000-05-12', 'IR100001', '2028-05-01', 'Bachillerato', 'Persa, Ingles',          17.50),
(1, 'Reza',   'Ahmadi',    'reza.ahmadi@email.com',     '+98 911 100 0002', '1999-11-08', 'IR100002', '2027-11-07', 'Bachillerato', 'Persa, Ingles, Aleman',  18.20),
(2, 'Fatima', 'Hosseini',  'fatima.hosseini@email.com', '+98 911 100 0003', '2001-03-22', 'IR100003', '2029-03-21', 'Licenciatura', 'Persa, Ingles, Arabe',   16.80),
(2, 'Kamran', 'Tehrani',   'kamran.tehrani@email.com',  '+98 911 100 0004', '2000-12-20', 'IR100004', '2028-12-19', 'Bachillerato', 'Persa, Ingles',          15.90),
(3, 'Shirin', 'Moradi',    'shirin.moradi@email.com',   '+98 911 100 0005', '1999-06-14', 'IR100005', '2027-06-13', 'Licenciatura', 'Persa, Ingles, Frances', 19.00),
(3, 'Nasrin', 'Bagheri',   'nasrin.bagheri@email.com',  '+98 911 100 0006', '2001-09-03', 'IR100006', '2029-09-02', 'Bachillerato', 'Persa, Ingles',          16.50),
(4, 'Darius', 'Shahriari', 'darius.sh@email.com',       '+98 911 100 0007', '1998-01-15', 'IR100007', '2026-01-14', 'Licenciatura', 'Persa, Ingles, Español', 17.00),
(4, 'Maryam', 'Karimi',    'maryam.karimi@email.com',   '+98 911 100 0008', '2002-07-30', 'IR100008', '2030-07-29', 'Bachillerato', 'Persa',                  15.00),
(1, 'Arash',  'Sadeghi',   'arash.sadeghi@email.com',   '+98 911 100 0009', '2000-02-18', 'IR100009', '2028-02-17', 'Bachillerato', 'Persa, Ingles',          18.70),
(2, 'Leila',  'Rahimi',    'leila.rahimi@email.com',    '+98 911 100 0010', '2001-11-25', 'IR100010', '2029-11-24', 'Bachillerato', 'Persa, Ingles, Frances', 17.30);

-- ------------------------------------------------------------
-- SOLICITUDES
-- ------------------------------------------------------------
INSERT INTO solicitudes (id_estudiante, id_programa, fecha_solicitud, estado, prioridad, notas, fecha_respuesta) VALUES
(1,  1,  '2025-01-10', 'Aceptada',   1, 'Carta aceptacion recibida',           '2025-02-20'),
(1,  2,  '2025-01-10', 'En_proceso', 2, 'Master como segunda opcion',          NULL),
(2,  2,  '2025-01-15', 'Aceptada',   1, 'Admitido con mencion de excelencia',  '2025-02-25'),
(3,  6,  '2025-02-01', 'En_proceso', 1, 'Esperando resultado IELTS',           NULL),
(3,  7,  '2025-02-01', 'Pendiente',  2, 'UCL como segunda opcion',             NULL),
(4,  5,  '2025-02-10', 'Rechazada',  1, 'Nota media insuficiente (min 16.0)',  '2025-03-15'),
(4,  13, '2025-02-10', 'En_proceso', 2, 'UCM como alternativa',                NULL),
(5,  9,  '2025-01-20', 'Aceptada',   1, 'Admitida, mejor expediente del grupo','2025-02-28'),
(6,  10, '2025-02-20', 'En_proceso', 1, 'Documentacion casi completa',         NULL),
(7,  14, '2025-03-01', 'En_proceso', 1, 'Master ciberseguridad UCM',           NULL),
(8,  13, '2025-03-05', 'Pendiente',  1, 'Falta traduccion jurada diploma',     NULL),
(9,  3,  '2025-01-25', 'Aceptada',   1, 'Master Data Engineering, inicio oct', '2025-03-01'),
(10, 9,  '2025-02-15', 'En_proceso', 1, 'Paris-Saclay, perfil muy solido',     NULL);

-- ------------------------------------------------------------
-- TRÁMITES DE VISA
-- ------------------------------------------------------------
INSERT INTO tramites_visa (id_estudiante, id_solicitud, tipo_visa, pais_destino, consulado, fecha_inicio, fecha_cita_consulado, fecha_fin_prevista, estado_visa, numero_expediente) VALUES
(1, 1,  'Estudio_larga_duracion', 'Alemania',    'Embajada Alemana Teheran',  '2025-02-25', '2025-03-10', '2025-04-15', 'Aprobada',       'DE-2025-ALI-001'),
(2, 3,  'Estudio_larga_duracion', 'Alemania',    'Embajada Alemana Teheran',  '2025-03-01', '2025-03-15', '2025-04-20', 'En_revision',    'DE-2025-REZ-002'),
(3, 4,  'Student_visa_UK',        'Reino Unido', 'Centro Visa UK Teheran',    '2025-03-10', NULL,         '2025-05-01', 'Documentacion',  NULL),
(5, 8,  'Estudio_larga_duracion', 'Francia',     'Embajada Francesa Teheran', '2025-03-12', '2025-03-20', '2025-04-25', 'Cita_pendiente', 'FR-2025-SHI-003'),
(9, 12, 'Estudio_larga_duracion', 'Alemania',    'Embajada Alemana Teheran',  '2025-03-18', '2025-03-25', '2025-04-30', 'En_revision',    'DE-2025-ARA-004');

-- ------------------------------------------------------------
-- ALOJAMIENTOS
-- ------------------------------------------------------------
INSERT INTO alojamientos (nombre, tipo, pais, ciudad, direccion, precio_mes, plazas_totales, plazas_libres, incluye_comidas, incluye_wifi, contacto) VALUES
('Residencia Max-Planck',          'Residencia_universitaria', 'Alemania',     'Munich',     'Max-Planck-Str. 8',    650.00, 120, 15, 1, 1, 'residencia@tum.de'),
('Piso Compartido Schwabing',      'Piso_compartido',          'Alemania',     'Munich',     'Leopoldstrasse 45',    550.00,   4,  2, 0, 1, 'piso.munich@wg.de'),
('International House Manchester', 'Residencia_universitaria', 'Reino Unido',  'Manchester', '12 Oxford Road',       900.00,  80,  8, 1, 1, 'housing@manchester.ac.uk'),
('CitizenM Hotel Temporal',        'Hotel_temporal',           'Reino Unido',  'Londres',    '20 Lavington Street', 1800.00,  50, 20, 0, 1, 'reservas@citizenm.com'),
('Cite Universitaire Paris',       'Residencia_universitaria', 'Francia',      'Paris',      '17 Blvd Jourdan',      650.00, 200, 25, 1, 1, 'reservations@ciup.fr'),
('Homestay Familia Dupont',        'Homestay',                 'Francia',      'Paris',      'Rue de Rivoli 88',     750.00,   2,  1, 1, 1, 'dupont.famille@orange.fr'),
('TU Delft International Housing', 'Residencia_universitaria', 'Paises Bajos', 'Delft',      'Julianalaan 67',       720.00,  60, 10, 0, 1, 'housing@tudelft.nl'),
('Colegio Mayor San Juan',         'Residencia_universitaria', 'España',       'Madrid',     'Calle Serrano 110',    600.00,  90, 12, 1, 1, 'info@cmsj.es');

-- ------------------------------------------------------------
-- RESERVAS DE ALOJAMIENTO
-- ------------------------------------------------------------
INSERT INTO reservas_alojamiento (id_estudiante, id_alojamiento, fecha_entrada, fecha_salida, estado, precio_total, notas) VALUES
(1, 1, '2025-09-28', '2026-07-31', 'Confirmada',  6500.00, 'Curso academico completo 2025-26'),
(2, 2, '2025-09-28', '2026-07-31', 'Confirmada',  5500.00, 'Habitacion doble con companero'),
(5, 5, '2025-09-07', '2026-06-30', 'Pendiente',   5850.00, 'Pendiente de aprobar visa'),
(9, 1, '2025-09-28', '2027-09-30', 'Confirmada', 19500.00, 'Reserva para todo el master (2 anios)'),
(3, 3, '2025-09-20', '2026-06-30', 'Pendiente',   8100.00, 'Pendiente resultado admision');

-- ------------------------------------------------------------
-- DOCUMENTOS
-- ------------------------------------------------------------
INSERT INTO documentos (id_estudiante, tipo, ruta_archivo, fecha_subida, verificado, verificado_por) VALUES
(1, 'Pasaporte',          '/docs/est1/pasaporte.pdf',    '2025-01-05', 1, 1),
(1, 'Titulo_bachiller',   '/docs/est1/diploma.pdf',      '2025-01-05', 1, 1),
(1, 'Certificado_idioma', '/docs/est1/goethe_b2.pdf',    '2025-01-08', 1, 1),
(1, 'Carta_motivacion',   '/docs/est1/carta_motiv.pdf',  '2025-01-08', 1, 1),
(2, 'Pasaporte',          '/docs/est2/pasaporte.pdf',    '2025-01-12', 1, 1),
(2, 'Titulo_bachiller',   '/docs/est2/diploma.pdf',      '2025-01-12', 1, 1),
(2, 'Certificado_idioma', '/docs/est2/goethe_c1.pdf',    '2025-01-14', 1, 1),
(3, 'Pasaporte',          '/docs/est3/pasaporte.pdf',    '2025-01-28', 1, 2),
(3, 'Titulo_bachiller',   '/docs/est3/diploma.pdf',      '2025-01-28', 1, 2),
(3, 'Certificado_idioma', '/docs/est3/ielts_7.pdf',      '2025-02-01', 0, NULL),
(4, 'Pasaporte',          '/docs/est4/pasaporte.pdf',    '2025-02-07', 1, 2),
(4, 'Titulo_bachiller',   '/docs/est4/diploma.pdf',      '2025-02-07', 0, NULL),
(5, 'Pasaporte',          '/docs/est5/pasaporte.pdf',    '2025-01-18', 1, 3),
(5, 'Titulo_bachiller',   '/docs/est5/diploma.pdf',      '2025-01-18', 1, 3),
(5, 'Transcripcion',      '/docs/est5/transcript.pdf',   '2025-01-18', 1, 3),
(5, 'Certificado_idioma', '/docs/est5/delf_b2.pdf',      '2025-01-20', 1, 3),
(5, 'Carta_motivacion',   '/docs/est5/carta_motiv.pdf',  '2025-01-20', 1, 3),
(9, 'Pasaporte',          '/docs/est9/pasaporte.pdf',    '2025-01-22', 1, 1),
(9, 'Titulo_bachiller',   '/docs/est9/diploma.pdf',      '2025-01-22', 1, 1),
(9, 'Certificado_idioma', '/docs/est9/goethe_c1.pdf',    '2025-01-24', 1, 1),
(9, 'Carta_motivacion',   '/docs/est9/carta_motiv.pdf',  '2025-01-24', 1, 1);

-- ------------------------------------------------------------
-- CITAS
-- ------------------------------------------------------------
INSERT INTO citas (id_estudiante, id_asesor, tipo, fecha_hora, duracion_min, modalidad, notas, completada) VALUES
(1,  1, 'Primera_consulta',        '2025-01-06 10:00:00', 60, 'Videoconferencia', 'Evaluacion perfil, objetivo TUM',           1),
(1,  1, 'Asesoramiento_academico', '2025-01-09 11:00:00', 45, 'Videoconferencia', 'Revision carta de motivacion',              1),
(1,  1, 'Tramite_visa',            '2025-02-28 10:00:00', 60, 'Videoconferencia', 'Preparacion documentos visa Alemania',      1),
(2,  1, 'Primera_consulta',        '2025-01-12 09:00:00', 60, 'Presencial',       'Perfil excelente, acceso directo a master', 1),
(3,  2, 'Primera_consulta',        '2025-01-25 16:00:00', 60, 'Videoconferencia', 'Opciones UK, nivel ingles B2',              1),
(3,  2, 'Tramite_visa',            '2025-03-20 10:00:00', 60, 'Videoconferencia', 'Documentacion visa UK student',             0),
(5,  3, 'Primera_consulta',        '2025-01-18 14:00:00', 90, 'Videoconferencia', 'Paris-Saclay, expediente sobresaliente',    1),
(5,  3, 'Tramite_visa',            '2025-03-18 10:00:00', 60, 'Videoconferencia', 'Cita consulado frances 20 marzo',           0),
(7,  4, 'Primera_consulta',        '2025-02-28 11:00:00', 60, 'Presencial',       'Reorientacion a UCM por perfil',            1),
(9,  1, 'Asesoramiento_academico', '2025-01-23 10:00:00', 60, 'Videoconferencia', 'Data Engineering TUM, beca disponible',     1),
(10, 3, 'Primera_consulta',        '2025-02-12 15:00:00', 60, 'Videoconferencia', 'Primera sesion, paris-saclay opcion ideal', 1),
(8,  4, 'Primera_consulta',        '2025-03-08 12:00:00', 30, 'Telefonica',       'Explicacion requisitos documentales',        1),
(4,  2, 'Seguimiento',             '2025-04-05 10:00:00', 45, 'Videoconferencia', 'Seguimiento alternativa UCM',               0);

-- ------------------------------------------------------------
-- PAGOS
-- ------------------------------------------------------------
INSERT INTO pagos (id_estudiante, tipo_servicio, monto, fecha_pago, metodo, estado, referencia) VALUES
(1,  'Gestion_admision',      300.00, '2025-01-10', 'Transferencia', 'Pagado',   'PAG-2025-001'),
(1,  'Tramite_visa',          250.00, '2025-02-28', 'Transferencia', 'Pagado',   'PAG-2025-002'),
(1,  'Reserva_alojamiento',   200.00, '2025-03-05', 'Tarjeta',       'Pagado',   'PAG-2025-003'),
(2,  'Gestion_admision',      300.00, '2025-01-15', 'Transferencia', 'Pagado',   'PAG-2025-004'),
(2,  'Tramite_visa',          250.00, '2025-03-10', 'Transferencia', 'Pendiente','PAG-2025-005'),
(3,  'Gestion_admision',      300.00, '2025-02-01', 'Tarjeta',       'Pagado',   'PAG-2025-006'),
(3,  'Traduccion_documentos', 120.00, '2025-02-05', 'PayPal',        'Pagado',   'PAG-2025-007'),
(4,  'Gestion_admision',      300.00, '2025-02-10', 'Transferencia', 'Pagado',   'PAG-2025-008'),
(5,  'Pack_completo',         800.00, '2025-01-20', 'Transferencia', 'Pagado',   'PAG-2025-009'),
(6,  'Gestion_admision',      300.00, '2025-02-20', 'PayPal',        'Pagado',   'PAG-2025-010'),
(7,  'Gestion_admision',      300.00, '2025-03-01', 'Tarjeta',       'Pagado',   'PAG-2025-011'),
(8,  'Consultoria',           100.00, '2025-03-08', 'Efectivo',      'Pagado',   'PAG-2025-012'),
(9,  'Pack_completo',         800.00, '2025-01-25', 'Transferencia', 'Pagado',   'PAG-2025-013'),
(10, 'Gestion_admision',      300.00, '2025-02-15', 'Transferencia', 'Pagado',   'PAG-2025-014'),
(10, 'Traduccion_documentos', 120.00, '2025-02-20', 'PayPal',        'Pendiente','PAG-2025-015');


-- ============================================================
-- SECCIÓN 3: CONSULTAS Y EXPLOTACIÓN DE DATOS
-- ============================================================
-- 12 consultas en total: 6 operativas + 6 analíticas

-- ==== CONSULTAS OPERATIVAS ====

-- CO-1: LISTADO COMPLETO DE ESTUDIANTES con asesor asignado y datos de contacto
SELECT
    E.id_estudiante,
    CONCAT(E.nombre, ' ', E.apellido)  AS nombre_completo,
    E.email,
    E.nacionalidad,
    E.nota_media,
    CONCAT(A.nombre, ' ', A.apellido)  AS asesor_asignado,
    A.especialidad
FROM estudiantes E
LEFT JOIN asesores A ON E.id_asesor = A.id_asesor
ORDER BY E.apellido;

-- CO-2: SEGUIMIENTO DE SOLICITUDES - estado actual de todas las candidaturas
SELECT
    S.id_solicitud,
    CONCAT(E.nombre, ' ', E.apellido)  AS estudiante,
    P.nombre_programa                   AS programa,
    U.nombre                            AS universidad,
    U.pais,
    S.estado,
    S.prioridad,
    S.fecha_solicitud
FROM solicitudes S
JOIN estudiantes   E ON S.id_estudiante  = E.id_estudiante
JOIN programas     P ON S.id_programa    = P.id_programa
JOIN universidades U ON P.id_universidad = U.id_universidad
ORDER BY S.fecha_solicitud DESC;

-- CO-3: ESTADO DE TRÁMITES DE VISA - control en tiempo real del progreso
SELECT
    CONCAT(E.nombre, ' ', E.apellido)  AS estudiante,
    T.estado_visa,
    T.pais_destino,
    T.fecha_inicio,
    T.fecha_fin_prevista,
    DATEDIFF(T.fecha_fin_prevista, CURDATE()) AS dias_restantes,
    T.numero_expediente
FROM tramites_visa T
JOIN estudiantes E ON T.id_estudiante = E.id_estudiante
WHERE T.estado_visa != 'Aprobada'
ORDER BY T.fecha_fin_prevista;

-- CO-4: ALOJAMIENTOS DISPONIBLES con plazas libres
SELECT
    A.nombre,
    A.tipo,
    A.pais,
    A.ciudad,
    A.precio_mes,
    A.plazas_libres,
    IF(A.incluye_comidas, 'Si', 'No') AS comidas,
    IF(A.incluye_wifi,    'Si', 'No') AS wifi
FROM alojamientos A
WHERE A.plazas_libres > 0
ORDER BY A.pais, A.precio_mes;

-- CO-5: CITAS PENDIENTES con información de contacto completa
SELECT
    C.fecha_hora,
    C.tipo,
    C.modalidad,
    CONCAT(E.nombre, ' ', E.apellido)  AS estudiante,
    E.telefono                          AS tel_estudiante,
    E.email                             AS email_estudiante,
    CONCAT(A.nombre, ' ', A.apellido)  AS asesor,
    C.notas
FROM citas C
JOIN estudiantes E ON C.id_estudiante = E.id_estudiante
JOIN asesores    A ON C.id_asesor     = A.id_asesor
WHERE C.completada = 0
ORDER BY C.fecha_hora;

-- CO-6: EXPEDIENTE COMPLETO POR ESTUDIANTE
--       (admisión + visa + alojamiento + documentos + pagos)
SELECT
    CONCAT(E.nombre, ' ', E.apellido)       AS estudiante,
    U.pais                                   AS pais_destino,
    P.nombre_programa,
    S.estado                                 AS admision,
    COALESCE(V.estado_visa, 'Sin tramite')   AS visa,
    COALESCE(RA.estado, 'Sin reserva')       AS alojamiento,
    COUNT(DISTINCT D.id_documento)           AS documentos_subidos,
    COALESCE(SUM(PG.monto), 0)              AS total_pagado_eur
FROM estudiantes E
LEFT JOIN solicitudes          S  ON E.id_estudiante  = S.id_estudiante
LEFT JOIN programas            P  ON S.id_programa    = P.id_programa
LEFT JOIN universidades        U  ON P.id_universidad = U.id_universidad
LEFT JOIN tramites_visa        V  ON E.id_estudiante  = V.id_estudiante
LEFT JOIN reservas_alojamiento RA ON E.id_estudiante  = RA.id_estudiante
LEFT JOIN documentos           D  ON E.id_estudiante  = D.id_estudiante
LEFT JOIN pagos                PG ON E.id_estudiante  = PG.id_estudiante
                                  AND PG.estado = 'Pagado'
GROUP BY E.id_estudiante, U.pais, P.nombre_programa,
         S.estado, V.estado_visa, RA.estado
ORDER BY E.apellido;

-- ==== CONSULTAS ANALÍTICAS ====

-- CA-1: INGRESOS POR TIPO DE SERVICIO - análisis financiero
SELECT
    tipo_servicio,
    COUNT(*)                   AS cantidad,
    SUM(monto)                 AS ingresos_totales,
    ROUND(AVG(monto), 2)       AS promedio_por_servicio
FROM pagos
WHERE estado = 'Pagado'
GROUP BY tipo_servicio
ORDER BY ingresos_totales DESC;

-- CA-2: RENDIMIENTO DE ASESORES
--       (estudiantes, solicitudes gestionadas, tasa de éxito)
SELECT
    CONCAT(A.nombre, ' ', A.apellido)    AS asesor,
    A.especialidad,
    COUNT(DISTINCT E.id_estudiante)       AS estudiantes_asignados,
    COUNT(DISTINCT S.id_solicitud)        AS solicitudes_gestionadas,
    ROUND(
        AVG(CASE WHEN S.estado = 'Aceptada' THEN 1 ELSE 0 END) * 100
    , 2)                                  AS tasa_exito
FROM asesores A
LEFT JOIN estudiantes  E ON A.id_asesor      = E.id_asesor
LEFT JOIN solicitudes  S ON E.id_estudiante  = S.id_estudiante
GROUP BY A.id_asesor, A.nombre, A.apellido, A.especialidad
ORDER BY estudiantes_asignados DESC;

-- CA-3: TASA DE APROBACIÓN DE VISADOS por país de destino
SELECT
    T.pais_destino,
    COUNT(*)                                                          AS total_tramites,
    SUM(CASE WHEN T.estado_visa = 'Aprobada' THEN 1 ELSE 0 END)      AS aprobados,
    SUM(CASE WHEN T.estado_visa = 'Denegada' THEN 1 ELSE 0 END)      AS denegados,
    ROUND(
        SUM(CASE WHEN T.estado_visa = 'Aprobada' THEN 1 ELSE 0 END)
        / COUNT(*) * 100
    , 2)                                                              AS tasa_aprobacion_porcentaje
FROM tramites_visa T
GROUP BY T.pais_destino
ORDER BY tasa_aprobacion_porcentaje DESC;

-- CA-4: PROGRAMAS MÁS SOLICITADOS - ranking de demanda
SELECT
    P.nombre_programa,
    U.nombre    AS universidad,
    U.pais,
    P.coste_anual,
    COUNT(S.id_solicitud) AS total_solicitudes,
    SUM(CASE WHEN S.estado = 'Aceptada' THEN 1 ELSE 0 END) AS aceptadas
FROM programas P
JOIN universidades U  ON P.id_universidad = U.id_universidad
LEFT JOIN solicitudes S ON P.id_programa  = S.id_programa
GROUP BY P.id_programa, P.nombre_programa, U.nombre, U.pais, P.coste_anual
ORDER BY total_solicitudes DESC;

-- CA-5: ESTUDIANTES CON DOCUMENTACIÓN INCOMPLETA
SELECT
    CONCAT(E.nombre, ' ', E.apellido)  AS estudiante,
    CONCAT(A.nombre, ' ', A.apellido)  AS asesor,
    A.email                             AS email_asesor,
    COUNT(D.id_documento)               AS docs_sin_verificar,
    MAX(S.estado)                       AS estado_solicitud
FROM estudiantes E
LEFT JOIN documentos  D ON E.id_estudiante = D.id_estudiante AND D.verificado = 0
LEFT JOIN asesores    A ON E.id_asesor     = A.id_asesor
LEFT JOIN solicitudes S ON E.id_estudiante = S.id_estudiante
GROUP BY E.id_estudiante, A.id_asesor, A.email
HAVING docs_sin_verificar > 0
ORDER BY docs_sin_verificar DESC;

-- CA-6: DASHBOARD / PANEL EJECUTIVO - resumen global del negocio
SELECT 'Estudiantes registrados'        AS indicador, COUNT(*) AS valor FROM estudiantes
UNION ALL
SELECT 'Solicitudes activas',           COUNT(*) FROM solicitudes
WHERE estado IN ('Pendiente','En_proceso')
UNION ALL
SELECT 'Admisiones aceptadas',          COUNT(*) FROM solicitudes WHERE estado = 'Aceptada'
UNION ALL
SELECT 'Visados aprobados',             COUNT(*) FROM tramites_visa WHERE estado_visa = 'Aprobada'
UNION ALL
SELECT 'Visados en tramite',            COUNT(*) FROM tramites_visa
WHERE estado_visa NOT IN ('Aprobada','Denegada','Cancelada')
UNION ALL
SELECT 'Reservas alojamiento activas',  COUNT(*) FROM reservas_alojamiento
WHERE estado IN ('Pendiente','Confirmada')
UNION ALL
SELECT 'Citas pendientes',              COUNT(*) FROM citas WHERE completada = 0
UNION ALL
SELECT 'Ingresos totales (EUR)',        COALESCE(SUM(monto), 0) FROM pagos WHERE estado = 'Pagado'
UNION ALL
SELECT 'Cobros pendientes (EUR)',       COALESCE(SUM(monto), 0) FROM pagos WHERE estado = 'Pendiente';


-- ============================================================
-- SECCIÓN 4: ADMINISTRACIÓN DE LA BASE DE DATOS
-- ============================================================

-- ---- GESTIÓN DE USUARIOS (3 niveles - principio mínimo privilegio) ----

-- Nivel 1: Lectura (informes, dashboard, consultas de visualización)
CREATE USER IF NOT EXISTS 'espanito_readonly'@'localhost'
    IDENTIFIED BY 'Readonly_2025!';
GRANT SELECT ON espanito_db.* TO 'espanito_readonly'@'localhost';

-- Nivel 2: Aplicación (operación diaria sin modificar estructura)
CREATE USER IF NOT EXISTS 'espanito_app'@'localhost'
    IDENTIFIED BY 'AppEspanito_2025!';
GRANT SELECT, INSERT, UPDATE ON espanito_db.* TO 'espanito_app'@'localhost';

-- Nivel 3: Administrador (acceso completo sobre espanito_db)
CREATE USER IF NOT EXISTS 'espanito_admin'@'localhost'
    IDENTIFIED BY 'Admin_Espanito_2025!';
GRANT ALL PRIVILEGES ON espanito_db.* TO 'espanito_admin'@'localhost';

FLUSH PRIVILEGES;

-- Verificar usuarios creados
SELECT user, host FROM mysql.user WHERE user LIKE 'espanito%';

-- ---- COPIAS DE SEGURIDAD (ejecutar desde terminal del servidor) ----
-- Backup completo estructura + datos:
--   mysqldump -u espanito_admin -p espanito_db > backup_espanito_$(date +%Y%m%d).sql
-- Backup solo estructura:
--   mysqldump -u espanito_admin -p --no-data espanito_db > estructura_espanito.sql
-- Backup tabla concreta:
--   mysqldump -u espanito_admin -p espanito_db solicitudes > backup_solicitudes.sql
-- Restaurar desde backup:
--   mysql -u espanito_admin -p espanito_db < backup_espanito_20250420.sql

-- ---- ÍNDICES para mejorar rendimiento ----
CREATE INDEX idx_est_email       ON estudiantes (email);
CREATE INDEX idx_est_nac         ON estudiantes (nacionalidad);
CREATE INDEX idx_sol_estado      ON solicitudes (estado);
CREATE INDEX idx_visa_estado     ON tramites_visa (estado_visa);
CREATE INDEX idx_visa_pais       ON tramites_visa (pais_destino);
CREATE INDEX idx_res_estado      ON reservas_alojamiento (estado);
CREATE INDEX idx_cita_fecha      ON citas (fecha_hora);
CREATE INDEX idx_pago_estado     ON pagos (estado);
CREATE INDEX idx_pago_servicio   ON pagos (tipo_servicio);

-- Ver índices de la tabla solicitudes
SHOW INDEX FROM solicitudes;

-- ---- MANTENIMIENTO Y COMPROBACIONES ----

-- Pasaportes próximos a vencer (menos de 6 meses)
SELECT
    CONCAT(nombre, ' ', apellido) AS estudiante,
    pasaporte,
    pasaporte_expira,
    DATEDIFF(pasaporte_expira, CURRENT_DATE) AS dias_restantes
FROM estudiantes
WHERE pasaporte_expira < DATE_ADD(CURRENT_DATE, INTERVAL 6 MONTH)
ORDER BY pasaporte_expira;

-- Alojamientos que han alcanzado su capacidad completa
SELECT nombre, tipo, pais, ciudad, plazas_totales
FROM alojamientos
WHERE plazas_libres = 0;

-- Tamaño y crecimiento de cada tabla
SELECT
    table_name                                            AS tabla,
    table_rows                                            AS filas_aprox,
    ROUND((data_length + index_length) / 1024, 2)         AS tamanio_kb
FROM information_schema.tables
WHERE table_schema = 'espanito_db'
ORDER BY tamanio_kb DESC;

-- Mapa de relaciones (claves foráneas) de la base de datos
SELECT
    TABLE_NAME             AS tabla,
    COLUMN_NAME            AS columna,
    REFERENCED_TABLE_NAME  AS referencia_tabla,
    REFERENCED_COLUMN_NAME AS referencia_columna
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'espanito_db'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;
