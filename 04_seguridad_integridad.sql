-- ******************************************************
-- ETAPA 4 - SEGURIDAD E INTEGRIDAD - CÓDIGO CORREGIDO Y REORDENADO
-- ******************************************************

USE tfi_basededatos1;

-- ======================================================
-- 1. DISEÑO DE 2 VISTAS QUE OCULTAN INFORMACIÓN SENSIBLE (DEBE IR PRIMERO)
-- ======================================================

-- 1.1. VISTA 1: vista_datos_personales_segura (Oculta: DNI y password_hash)
CREATE OR REPLACE VIEW vista_datos_personales_segura AS
SELECT
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
    u.fecha_nacimiento,
    u.estado_registro,
    tu.nombre_tipo AS tipo_usuario,
    ca.email
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
LEFT JOIN CREDENCIAL_ACCESO ca ON u.id_usuario = ca.id_usuario
ORDER BY u.id_usuario;

-- 1.2. VISTA 2: vista_credenciales_para_gestion (Oculta: Sólo password_hash. Expone: DNI)
CREATE OR REPLACE VIEW vista_credenciales_para_gestion AS
SELECT
    u.id_usuario,
    CONCAT(u.nombre, ' ', u.apellido) AS nombre_completo,
    u.dni, -- DNI Visible para gestión administrativa
    u.estado_registro,
    tu.nombre_tipo AS tipo_usuario,
    ca.email,
    ca.fecha_creacion
FROM USUARIOS u
JOIN TIPO_USUARIO tu ON u.id_tipo = tu.id_tipo
LEFT JOIN CREDENCIAL_ACCESO ca ON u.id_usuario = ca.id_usuario
ORDER BY u.id_usuario;


-- ======================================================
-- 2. IMPLEMENTACIÓN DE CONSULTA SEGURA (PROCEDIMIENTO ALMACENADO)
-- ======================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_autenticar_usuario //

-- Procedimiento Almacenado: Autenticación segura
CREATE PROCEDURE sp_autenticar_usuario(
    IN p_email VARCHAR(255)
)
BEGIN
    SELECT 
        ca.id_usuario,
        ca.password_hash
    FROM CREDENCIAL_ACCESO ca
    WHERE ca.email = p_email;
END //

DELIMITER ;


-- ======================================================
-- 3. CREACIÓN DE USUARIO Y OTORGAR PRIVILEGIOS (DEBE IR AL FINAL)
-- ======================================================

-- 3.1. Limpieza y Creación del Usuario
DROP USER IF EXISTS 'app_user'@'localhost';

CREATE USER 'app_user'@'localhost' IDENTIFIED WITH mysql_native_password BY 'password_segura';

-- 3.2. Otorgar privilegios mínimos:

-- Permisos CRUD sobre Tablas principales
GRANT SELECT, INSERT, UPDATE, DELETE ON tfi_basededatos1.USUARIOS TO 'app_user'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON tfi_basededatos1.CREDENCIAL_ACCESO TO 'app_user'@'localhost';

-- Permisos SELECT sobre Vistas (Ahora existen, el error se corrige)
GRANT SELECT ON tfi_basededatos1.vista_datos_personales_segura TO 'app_user'@'localhost';
GRANT SELECT ON tfi_basededatos1.vista_credenciales_para_gestion TO 'app_user'@'localhost';

-- Permisos SELECT sobre la tabla de referencia
GRANT SELECT ON tfi_basededatos1.TIPO_USUARIO TO 'app_user'@'localhost';

-- Permisos de ejecución sobre el procedimiento almacenado
GRANT EXECUTE ON PROCEDURE tfi_basededatos1.sp_autenticar_usuario TO 'app_user'@'localhost';

FLUSH PRIVILEGES;


-- ======================================================
-- 4. PRUEBAS DE INTEGRIDAD (DOCUMENTACIÓN)
-- ======================================================
SELECT '--- PRUEBAS DE INTEGRIDAD (DEBEN FALLAR) ---' AS Mensaje;

-- PRUEBA 4.1: VIOLACIÓN de UNIQUE (DNI duplicado en USUARIOS)
/*
INSERT INTO USUARIOS (nombre, apellido, dni, fecha_nacimiento, id_tipo) VALUES
('Juan', 'Perez', '80000001', '1990-11-20', 2);
-- RESULTADO ESPERADO: ERROR - Duplicate entry '80000001' for key 'USUARIOS.dni'
*/

-- PRUEBA 4.2: PRUEBA DE USO DEL SP
CALL sp_autenticar_usuario('nombre1.apellido1.1001@mail.com');