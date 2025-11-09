-- ******************************************************
-- ETAPA 3 - CONSULTAS AVANZADAS Y REPORTES
-- ******************************************************

USE tfi_basededatos1;

-- ======================================================
-- CONSULTA CON JOIN #1
-- ======================================================
SELECT 
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
    tu.nombre_tipo AS tipo_usuario,
    u.estado_registro,
    ca.email,
    ca.fecha_creacion
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
JOIN CREDENCIAL_ACCESO ca ON u.id_usuario = ca.id_usuario
ORDER BY u.id_usuario
LIMIT 20;

-- ======================================================
-- CONSULTA CON JOIN #2
-- ======================================================
SELECT 
    tu.nombre_tipo AS tipo_usuario,
    u.estado_registro,
    COUNT(*) AS cantidad
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
GROUP BY tu.nombre_tipo, u.estado_registro
ORDER BY tu.nombre_tipo, u.estado_registro;

-- ======================================================
-- CONSULTA CON GROUP BY + HAVING #3
-- ======================================================
SELECT 
    tu.nombre_tipo AS tipo_usuario,
    COUNT(*) AS total_usuarios
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
WHERE u.estado_registro = 'A'
GROUP BY tu.nombre_tipo
HAVING COUNT(*) > 10000
ORDER BY total_usuarios DESC;

-- ======================================================
-- CONSULTA CON SUBCONSULTA #4
-- ======================================================
SELECT 
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
    ca.fecha_creacion
FROM USUARIOS u
JOIN CREDENCIAL_ACCESO ca ON u.id_usuario = ca.id_usuario
WHERE ca.fecha_creacion > (
    SELECT AVG(fecha_creacion)
    FROM CREDENCIAL_ACCESO
)
ORDER BY ca.fecha_creacion DESC
LIMIT 20;

-- ======================================================
-- CREACIÓN DE VISTA ÚTIL #5
-- ======================================================
CREATE OR REPLACE VIEW vista_usuarios_activos AS
SELECT 
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
    tu.nombre_tipo AS tipo_usuario,
    ca.email
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
JOIN CREDENCIAL_ACCESO ca ON u.id_usuario = ca.id_usuario
WHERE u.estado_registro = 'A';

-- ======================================================
-- CONSULTAS DE COMPARACIÓN DE RENDIMIENTO (ÍNDICES) #6
-- ======================================================

-- 🔸 Crear índices (si no existen)
CREATE INDEX idx_tipo_usuario ON USUARIOS(id_tipo);
CREATE INDEX idx_estado_usuario ON USUARIOS(estado_registro);
CREATE INDEX idx_email ON CREDENCIAL_ACCESO(email);

-- 🔹 Consulta de igualdad (por DNI)
EXPLAIN ANALYZE
SELECT * FROM USUARIOS WHERE dni = '80000015';

-- 🔹 Consulta de rango (por fecha de nacimiento)
EXPLAIN ANALYZE
SELECT * FROM USUARIOS WHERE fecha_nacimiento BETWEEN '1990-01-01' AND '2000-12-31';

-- 🔹 Consulta con JOIN
EXPLAIN ANALYZE
SELECT u.id_usuario, tu.nombre_tipo
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
WHERE u.estado_registro = 'A';