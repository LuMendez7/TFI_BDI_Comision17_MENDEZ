USE tfi_basededatos1;
START TRANSACTION;
-- 1) Bloquea fila USUARIOS(1001)
UPDATE USUARIOS SET nombre = 'Lock-A' WHERE id_usuario = 1001;
-- Ahora espera (no hagas COMMIT)

-- 3) Desde A intenta actualizar CREDENCIAL_ACCESO(1002) — quedará bloqueado esperando B
UPDATE CREDENCIAL_ACCESO SET email = 'a@deadlock.test' WHERE id_usuario = 1002;
-- NO hagas COMMIT; espera
