-- ============================================================
-- PROYECTO INTERMODULAR - ASIR 1º
-- Módulo: Gestión de Bases de Datos (0372)
-- Empresa: Agencia Espanito - Servicios Educativos y Migratorios
-- Estudiante: Yassin Mansouri
-- Archivo: 03_consultas.sql
-- Descripción: 12 consultas útiles para el sistema
--              6 Operativas + 6 Analíticas
-- Nota: Ejecutar DESPUÉS de 02_insertar_datos.sql
-- ============================================================

USE espanito_db;

-- ============================================================
-- CONSULTAS OPERATIVAS (uso diario de la agencia)
-- ============================================================

-- CO-1: LISTADO COMPLETO DE ESTUDIANTES
--       con asesor asignado y datos de contacto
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

-- CO-2: SEGUIMIENTO DE SOLICITUDES
--       estado actual de todas las candidaturas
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

-- CO-3: ESTADO DE TRÁMITES DE VISA
--       control en tiempo real del progreso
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

-- CO-4: ALOJAMIENTOS DISPONIBLES
--       con plazas libres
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

-- CO-5: CITAS PENDIENTES
--       con información de contacto completa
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
--       admisión + visa + alojamiento + documentos + pagos totales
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


-- ============================================================
-- CONSULTAS ANALÍTICAS (informes y toma de decisiones)
-- ============================================================

-- CA-1: INGRESOS POR TIPO DE SERVICIO
--       análisis financiero de la agencia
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
--       estudiantes gestionados y tasa de éxito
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

-- CA-3: TASA DE APROBACIÓN DE VISADOS
--       por país de destino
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

-- CA-4: PROGRAMAS MÁS SOLICITADOS
--       ranking de demanda por programa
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
--       para seguimiento por parte del asesor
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

-- CA-6: PANEL EJECUTIVO - resumen global del negocio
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
-- FIN DEL SCRIPT - 12 consultas (6 operativas + 6 analíticas)
-- ============================================================
