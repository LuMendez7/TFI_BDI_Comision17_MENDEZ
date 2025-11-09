USE tfi_basededatos1;
START TRANSACTION;

-- 🟢 1. Sesión A: Bloquea la fila del usuario 1001 en USUARIOS.
UPDATE USUARIOS SET nombre = 'Lock-A' WHERE id_usuario = 1001;

-- ❗ NO HAGAS COMMIT NI CIERRES LA TRANSACCIÓN.

-- 🟡 3. Sesión A: Intenta bloquear la fila del usuario 1002 (retenida por B).
UPDATE USUARIOS SET nombre = 'A-seeking-B' WHERE id_usuario = 1002;