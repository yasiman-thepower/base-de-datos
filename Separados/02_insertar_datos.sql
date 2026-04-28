-- ============================================================
-- PROYECTO INTERMODULAR - ASIR 1º
-- Módulo: Gestión de Bases de Datos (0372)
-- Empresa: Agencia Espanito - Servicios Educativos y Migratorios
-- Estudiante: Yassin Mansouri
-- Archivo: 02_insertar_datos.sql
-- Descripción: Datos de ejemplo para probar el sistema
-- Nota: Ejecutar DESPUÉS de 01_crear_tablas.sql
-- ============================================================

USE espanito_db;

-- ------------------------------------------------------------
-- ASESORES (4 registros)
-- ------------------------------------------------------------
INSERT INTO asesores (nombre, apellido, email, telefono, especialidad) VALUES
('Sara',   'Garcia',    'sara.garcia@espanito.com',    '+34 612 111 001', 'Alemania y Paises Bajos'),
('Ahmed',  'Al-Rashid', 'ahmed.rashid@espanito.com',   '+34 612 111 002', 'Reino Unido'),
('Laura',  'Martinez',  'laura.martinez@espanito.com', '+34 612 111 003', 'Francia y Belgica'),
('Carlos', 'Romero',    'carlos.romero@espanito.com',  '+34 612 111 004', 'España e Italia');

-- ------------------------------------------------------------
-- UNIVERSIDADES (8 registros)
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
-- PROGRAMAS (14 registros)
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
-- ESTUDIANTES (10 registros)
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
-- SOLICITUDES (13 registros)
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
-- TRÁMITES DE VISA (5 registros)
-- ------------------------------------------------------------
INSERT INTO tramites_visa (id_estudiante, id_solicitud, tipo_visa, pais_destino, consulado, fecha_inicio, fecha_cita_consulado, fecha_fin_prevista, estado_visa, numero_expediente) VALUES
(1, 1,  'Estudio_larga_duracion', 'Alemania',    'Embajada Alemana Teheran',  '2025-02-25', '2025-03-10', '2025-04-15', 'Aprobada',       'DE-2025-ALI-001'),
(2, 3,  'Estudio_larga_duracion', 'Alemania',    'Embajada Alemana Teheran',  '2025-03-01', '2025-03-15', '2025-04-20', 'En_revision',    'DE-2025-REZ-002'),
(3, 4,  'Student_visa_UK',        'Reino Unido', 'Centro Visa UK Teheran',    '2025-03-10', NULL,         '2025-05-01', 'Documentacion',  NULL),
(5, 8,  'Estudio_larga_duracion', 'Francia',     'Embajada Francesa Teheran', '2025-03-12', '2025-03-20', '2025-04-25', 'Cita_pendiente', 'FR-2025-SHI-003'),
(9, 12, 'Estudio_larga_duracion', 'Alemania',    'Embajada Alemana Teheran',  '2025-03-18', '2025-03-25', '2025-04-30', 'En_revision',    'DE-2025-ARA-004');

-- ------------------------------------------------------------
-- ALOJAMIENTOS (8 registros)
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
-- RESERVAS DE ALOJAMIENTO (5 registros)
-- ------------------------------------------------------------
INSERT INTO reservas_alojamiento (id_estudiante, id_alojamiento, fecha_entrada, fecha_salida, estado, precio_total, notas) VALUES
(1, 1, '2025-09-28', '2026-07-31', 'Confirmada',  6500.00, 'Curso academico completo 2025-26'),
(2, 2, '2025-09-28', '2026-07-31', 'Confirmada',  5500.00, 'Habitacion doble con companero'),
(5, 5, '2025-09-07', '2026-06-30', 'Pendiente',   5850.00, 'Pendiente de aprobar visa'),
(9, 1, '2025-09-28', '2027-09-30', 'Confirmada', 19500.00, 'Reserva para todo el master (2 anios)'),
(3, 3, '2025-09-20', '2026-06-30', 'Pendiente',   8100.00, 'Pendiente resultado admision');

-- ------------------------------------------------------------
-- DOCUMENTOS (20 registros)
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
-- CITAS (13 registros)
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
-- PAGOS (15 registros)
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
-- RESUMEN DE DATOS INSERTADOS
-- ============================================================
-- Asesores:              4
-- Universidades:         8  (Alemania, UK, Francia, Paises Bajos, España)
-- Programas:            14  (licenciaturas y maestrias)
-- Estudiantes:          10  (todos de nacionalidad irani)
-- Solicitudes:          13  (Aceptada x4, En_proceso x6, Pendiente x2, Rechazada x1)
-- Tramites de visa:      5  (1 Aprobada, 2 En_revision, 1 Documentacion, 1 Cita_pendiente)
-- Alojamientos:          8  (en 5 países)
-- Reservas:              5  (3 Confirmada, 2 Pendiente)
-- Documentos:           21
-- Citas:                13  (10 completadas, 3 pendientes)
-- Pagos:                15  (13 Pagado, 2 Pendiente)
-- ============================================================
