USE tfi_basededatos1;
START TRANSACTION;
-- 2) Bloquea fila CREDENCIAL_ACCESO(1002)
UPDATE CREDENCIAL_ACCESO SET email = 'lock-b@mail.com' WHERE id_usuario = 1002;
-- Ahora espera (no hagas COMMIT)

-- 4) Desde B intenta actualizar USUARIOS(1001) — ahora se detectará el deadlock
UPDATE USUARIOS SET nombre = 'Lock-B-conflict' WHERE id_usuario = 1001;
-- MySQL detectará deadlock y abortará una transacción con ERROR 1213.
-- Copiá/guardá ese mensaje (evidencia).
