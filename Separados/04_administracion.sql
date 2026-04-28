-- ============================================================
-- PROYECTO INTERMODULAR - ASIR 1º
-- Módulo: Gestión de Bases de Datos (0372)
-- Empresa: Agencia Espanito - Servicios Educativos y Migratorios
-- Estudiante: Yassin Mansouri
-- Archivo: 04_administracion.sql
-- Descripción: Tareas de administración de la base de datos:
--              usuarios, permisos, índices, mantenimiento
-- ============================================================

USE espanito_db;

-- ============================================================
-- 1. GESTIÓN DE USUARIOS Y PERMISOS
--    Principio de mínimo privilegio: 3 niveles de acceso
-- ============================================================

-- NIVEL 1 - Solo lectura
-- Para: informes, dashboard, consultas de visualización
CREATE USER IF NOT EXISTS 'espanito_readonly'@'localhost'
    IDENTIFIED BY 'Readonly_2025!';
GRANT SELECT ON espanito_db.* TO 'espanito_readonly'@'localhost';

-- NIVEL 2 - Aplicación (operación diaria)
-- Para: asesores que registran y actualizan datos
-- Sin acceso a DROP, CREATE, DELETE
CREATE USER IF NOT EXISTS 'espanito_app'@'localhost'
    IDENTIFIED BY 'AppEspanito_2025!';
GRANT SELECT, INSERT, UPDATE ON espanito_db.* TO 'espanito_app'@'localhost';

-- NIVEL 3 - Administrador (acceso completo)
-- Para: administrador del sistema, solo una persona
CREATE USER IF NOT EXISTS 'espanito_admin'@'localhost'
    IDENTIFIED BY 'Admin_Espanito_2025!';
GRANT ALL PRIVILEGES ON espanito_db.* TO 'espanito_admin'@'localhost';

-- Aplicar cambios de privilegios
FLUSH PRIVILEGES;

-- Verificar usuarios creados
SELECT user, host FROM mysql.user WHERE user LIKE 'espanito%';

-- Ver permisos de un usuario concreto
SHOW GRANTS FOR 'espanito_app'@'localhost';


-- ============================================================
-- 2. ÍNDICES PARA MEJORAR EL RENDIMIENTO
--    Se crean en columnas usadas frecuentemente en WHERE y JOIN
-- ============================================================

CREATE INDEX idx_est_email     ON estudiantes (email);
CREATE INDEX idx_est_nac       ON estudiantes (nacionalidad);
CREATE INDEX idx_sol_estado    ON solicitudes (estado);
CREATE INDEX idx_visa_estado   ON tramites_visa (estado_visa);
CREATE INDEX idx_visa_pais     ON tramites_visa (pais_destino);
CREATE INDEX idx_res_estado    ON reservas_alojamiento (estado);
CREATE INDEX idx_cita_fecha    ON citas (fecha_hora);
CREATE INDEX idx_pago_estado   ON pagos (estado);
CREATE INDEX idx_pago_servicio ON pagos (tipo_servicio);

-- Ver índices de la tabla solicitudes
SHOW INDEX FROM solicitudes;


-- ============================================================
-- 3. COPIAS DE SEGURIDAD (ejecutar desde terminal del servidor)
-- ============================================================

-- BACKUP COMPLETO (estructura + datos):
--   mysqldump -u espanito_admin -p espanito_db > backup_espanito_$(date +%Y%m%d).sql

-- BACKUP SOLO ESTRUCTURA (sin datos):
--   mysqldump -u espanito_admin -p --no-data espanito_db > estructura_espanito.sql

-- BACKUP DE UNA TABLA CONCRETA:
--   mysqldump -u espanito_admin -p espanito_db solicitudes > backup_solicitudes.sql

-- RESTAURAR DESDE BACKUP:
--   mysql -u espanito_admin -p espanito_db < backup_espanito_20250420.sql


-- ============================================================
-- 4. CONSULTAS DE MANTENIMIENTO Y MONITORIZACIÓN
-- ============================================================

-- 4.1 Pasaportes próximos a vencer (menos de 6 meses)
--     Para avisar al estudiante con tiempo suficiente
SELECT
    CONCAT(nombre, ' ', apellido) AS estudiante,
    pasaporte,
    pasaporte_expira,
    DATEDIFF(pasaporte_expira, CURRENT_DATE) AS dias_restantes
FROM estudiantes
WHERE pasaporte_expira < DATE_ADD(CURRENT_DATE, INTERVAL 6 MONTH)
ORDER BY pasaporte_expira;

-- 4.2 Alojamientos sin plazas disponibles
SELECT nombre, tipo, pais, ciudad, plazas_totales
FROM alojamientos
WHERE plazas_libres = 0;

-- 4.3 Tamaño y crecimiento de cada tabla
SELECT
    table_name                                          AS tabla,
    table_rows                                          AS filas_aprox,
    ROUND((data_length + index_length) / 1024, 2)       AS tamanio_kb
FROM information_schema.tables
WHERE table_schema = 'espanito_db'
ORDER BY tamanio_kb DESC;

-- 4.4 Mapa de relaciones (claves foráneas) de la base de datos
SELECT
    TABLE_NAME             AS tabla,
    COLUMN_NAME            AS columna,
    REFERENCED_TABLE_NAME  AS referencia_tabla,
    REFERENCED_COLUMN_NAME AS referencia_columna
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'espanito_db'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;

-- ============================================================
-- FIN DEL SCRIPT DE ADMINISTRACIÓN
-- ============================================================
