-- ******************************************************
-- 02_carga_masiva.sql - CARGA MASIVA FINAL Y ROBUSTA
-- ******************************************************

-- SELECCIÓN DE LA BASE DE DATOS #1
USE tfi_basededatos1;

-- --------------------------------------------------------
-- LIMPIEZA SEGURA DE TABLAS #2
-- --------------------------------------------------------
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE CREDENCIAL_ACCESO;
TRUNCATE TABLE USUARIOS;
SET FOREIGN_KEY_CHECKS = 1;

-- --------------------------------------------------------
-- CREACIÓN DE TABLAS TEMPORALES DE SEMILLAS #3
-- --------------------------------------------------------

-- 3.1. NOMBRES
DROP TEMPORARY TABLE IF EXISTS temp_nombres;
CREATE TEMPORARY TABLE temp_nombres (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre_semilla VARCHAR(50)
);
INSERT INTO temp_nombres (nombre_semilla)
WITH RECURSIVE secuencia (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM secuencia WHERE n < 100
)
SELECT CONCAT('Nombre', n) FROM secuencia;

-- 3.2. APELLIDOS
DROP TEMPORARY TABLE IF EXISTS temp_apellidos;
CREATE TEMPORARY TABLE temp_apellidos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    apellido_semilla VARCHAR(50)
);
INSERT INTO temp_apellidos (apellido_semilla)
WITH RECURSIVE secuencia (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM secuencia WHERE n < 100
)
SELECT CONCAT('Apellido', n) FROM secuencia;

-- 3.3. NÚMEROS (para multiplicar combinaciones)
DROP TEMPORARY TABLE IF EXISTS temp_numeros;
CREATE TEMPORARY TABLE temp_numeros (
    id INT PRIMARY KEY AUTO_INCREMENT,
    numero_semilla INT
);
INSERT INTO temp_numeros (numero_semilla)
WITH RECURSIVE secuencia (n) AS (
    SELECT 1 UNION ALL SELECT n + 1 FROM secuencia WHERE n < 30
)
SELECT n FROM secuencia;

-- --------------------------------------------------------
-- CARGA MASIVA EN USUARIOS #4
-- --------------------------------------------------------
-- Genera 300.000 usuarios (100 x 100 x 30)
INSERT INTO USUARIOS (nombre, apellido, dni, fecha_nacimiento, estado_registro, id_tipo)
SELECT
    T1.nombre_semilla AS nombre,
    T2.apellido_semilla AS apellido,
    LPAD(80000000 + ROW_NUMBER() OVER (ORDER BY T1.id, T2.id, T3.id), 8, '0') AS dni,
    DATE_SUB(NOW(), INTERVAL FLOOR(RAND() * 30 * 365) DAY) AS fecha_nacimiento,
    IF(RAND() < 0.9, 'A', 'I') AS estado_registro,
    IF(RAND() < 0.5, 1, 2) AS id_tipo  -- 1 = Admin, 2 = Cliente
FROM temp_nombres T1
CROSS JOIN temp_apellidos T2
CROSS JOIN temp_numeros T3;

-- --------------------------------------------------------
-- CARGA MASIVA EN CREDENCIAL_ACCESO (1:1 con USUARIOS) #5
-- --------------------------------------------------------
INSERT INTO CREDENCIAL_ACCESO (id_usuario, email, password_hash)
SELECT 
    u.id_usuario,
    CONCAT(
        LOWER(u.nombre), '.', 
        LOWER(u.apellido), '.', 
        u.id_usuario, 
        '@mail.com'
    ) AS email, -- ahora los emails son únicos
    SHA2(CONCAT(u.dni, '_', u.id_usuario), 256) AS password_hash
FROM USUARIOS u;

-- --------------------------------------------------------
-- VERIFICACIONES DE CONSISTENCIA #6
-- --------------------------------------------------------

SELECT '--- RESULTADOS DE VERIFICACIÓN ---' AS Mensaje;

-- 6.1. Conteo total de registros
SELECT 'Usuarios' AS Tabla, COUNT(*) AS Total FROM USUARIOS
UNION ALL
SELECT 'Credenciales', COUNT(*) AS Total FROM CREDENCIAL_ACCESO;

-- 6.2. Verificación de integridad (1:1)
SELECT 
    'Claves huérfanas en CREDENCIAL_ACCESO' AS Prueba,
    COUNT(ca.id_usuario) AS Total
FROM CREDENCIAL_ACCESO ca
LEFT JOIN USUARIOS u ON ca.id_usuario = u.id_usuario
WHERE u.id_usuario IS NULL;

-- 6.3. Distribución por tipo de usuario
SELECT 
    id_tipo,
    COUNT(*) AS Cantidad,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM USUARIOS), 2) AS Porcentaje
FROM USUARIOS
GROUP BY id_tipo;

-- 6.4. Distribución por estado
SELECT 
    estado_registro,
    COUNT(*) AS Cantidad,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM USUARIOS), 2) AS Porcentaje
FROM USUARIOS
GROUP BY estado_registro;

-- --------------------------------------------------------
-- 7VERIFICACIÓN MANUAL DE MUESTRAS ALEATORIAS #7
-- --------------------------------------------------------

-- 7.1. Muestra aleatoria de 10 usuarios
SELECT 
    id_usuario,
    nombre,
    apellido,
    dni,
    fecha_nacimiento,
    estado_registro,
    id_tipo
FROM USUARIOS
ORDER BY RAND()
LIMIT 10;

-- 7.2. Muestra aleatoria de 10 credenciales
SELECT 
    id_usuario,
    email,
    password_hash,
    fecha_creacion
FROM CREDENCIAL_ACCESO
ORDER BY RAND()
LIMIT 10;

-- 7.3. Verificación cruzada (usuario ↔ credencial)
SELECT 
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
    u.dni,
    ca.email,
    u.estado_registro,
    u.id_tipo
FROM USUARIOS u
JOIN CREDENCIAL_ACCESO ca ON u.id_usuario = ca.id_usuario
ORDER BY RAND()
LIMIT 10;

-- 7.4. Verificación de tipos de usuario (distribución por tipo)
SELECT 
    tu.nombre_tipo AS tipo_usuario,
    COUNT(u.id_usuario) AS cantidad
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
GROUP BY tu.nombre_tipo;