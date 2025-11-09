USE tfi_basededatos1;
START TRANSACTION;

-- 🔵 2. Sesión B: Bloquea la fila del usuario 1002 en USUARIOS.
UPDATE USUARIOS SET nombre = 'Lock-B' WHERE id_usuario = 1002;

-- ❗ NO HAGAS COMMIT NI CIERRES LA TRANSACCIÓN.

-- 🔴 4. Sesión B: Intenta bloquear la fila del usuario 1001 (retenida por A).
UPDATE USUARIOS SET nombre = 'B-seeking-A' WHERE id_usuario = 1001;

SHOW ENGINE INNODB STATUS;