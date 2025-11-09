-- ******************************************************
-- 01_esquema.sql - Script de Creación de Esquema, Tablas y Constraints
-- ******************************************************

-- PARTE 1: CREACIÓN DE ESTRUCTURA Y TABLAS
-- ******************************************************

-- 1. CREACIÓN DE LA BASE DE DATOS
DROP DATABASE IF EXISTS tfi_basededatos1;
CREATE DATABASE tfi_basededatos1;
USE tfi_basededatos1;

-- 2. TERCERA ENTIDAD AUXILIAR: TIPO_USUARIO
CREATE TABLE TIPO_USUARIO (
    -- Clave Primaria (PRIMARY KEY)
    id_tipo INT PRIMARY KEY AUTO_INCREMENT,
    
    -- Restricción UNIQUE:
    nombre_tipo VARCHAR(50) NOT NULL UNIQUE
);

-- 3. ENTIDAD USUARIOS
CREATE TABLE USUARIOS (
    -- Clave Primaria (PRIMARY KEY)
    -- CORRECCIÓN CLAVE PRIMARIA: Se añade AUTO_INCREMENT para delegar a la BD
    -- la responsabilidad de generar IDs únicos automáticamente.
    id_usuario BIGINT PRIMARY KEY AUTO_INCREMENT,
    
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    
    -- Restricción UNIQUE: El DNI debe ser único
    dni VARCHAR(20) NOT NULL UNIQUE,
    
    fecha_nacimiento DATE NOT NULL,
    
    -- NUEVA COLUMNA para la restricción CHECK (Paso 1)
    estado_registro CHAR(1) NOT NULL DEFAULT 'A', -- 'A' (Activo) o 'I' (Inactivo)
	
    -- Clave Foránea (FOREIGN KEY) que enlaza a TIPO_USUARIO
    id_tipo INT NOT NULL,
    CONSTRAINT fk_tipo_usuario
        FOREIGN KEY (id_tipo)
        REFERENCES TIPO_USUARIO(id_tipo)
);

-- 4. ENTIDAD CREDENCIAL_ACCESO
CREATE TABLE CREDENCIAL_ACCESO (
    -- Clave Primaria (PRIMARY KEY) y Clave Foránea (FOREIGN KEY) al mismo tiempo (Relación 1:1)
    id_usuario BIGINT PRIMARY KEY,
    CONSTRAINT fk_credencial_usuario
        FOREIGN KEY (id_usuario)
        REFERENCES USUARIOS(id_usuario),
        
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- PARTE 2: VALIDACIÓN DE CONSTRAINTS (Para la Etapa 1)
-- ******************************************************

USE tfi_basededatos1;

-- 5.1. Carga de datos iniciales (necesarios para probar las FKs)

INSERT INTO TIPO_USUARIO (id_tipo, nombre_tipo) VALUES
(1, 'Administrador'),
(2, 'Cliente');

ALTER TABLE USUARIOS AUTO_INCREMENT = 1001;

INSERT INTO USUARIOS (nombre, apellido, dni, fecha_nacimiento, id_tipo) VALUES
('Ana', 'Gomez', '30123456', '1985-05-15', 2);

INSERT INTO CREDENCIAL_ACCESO (id_usuario, email, password_hash) VALUES
(LAST_INSERT_ID(), 'ana.gomez@mail.com', 'hash_ejemplo_1');


-- 5.2. PRUEBAS DE ERROR (Documentación de Constraints)

-- PRUEBA 1: VIOLACIÓN de UNIQUE (DNI duplicado en USUARIOS) FALLA
-- INSERT INTO USUARIOS (nombre, apellido, dni, fecha_nacimiento, id_tipo) VALUES
-- ('Juan', 'Perez', '30123456', '1990-11-20', 2);


-- PRUEBA 2: VIOLACIÓN de UNIQUE (Email duplicado en CREDENCIAL_ACCESO) - FALLA
-- INSERT INTO USUARIOS (nombre, apellido, dni, fecha_nacimiento, id_tipo) VALUES
-- ('Nuevo', 'Usuario', '35000000', '1995-01-01', 2);
-- INSERT INTO CREDENCIAL_ACCESO (id_usuario, email, password_hash) VALUES
-- (LAST_INSERT_ID(), 'ana.gomez@mail.com', 'hash_ejemplo_3');

-- PRUEBA 3: VIOLACIÓN de FOREIGN KEY (El id_usuario 9999 no existe en USUARIOS) - FALLA
-- INSERT INTO CREDENCIAL_ACCESO (id_usuario, email, password_hash) VALUES
-- (9999, 'invalido@mail.com', 'hash_ejemplo_2'); 