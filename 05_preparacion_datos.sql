USE tfi_basededatos1;

-- Aseguramos que existan los registros que se usarán
UPDATE USUARIOS SET nombre = 'UsuarioDeadlock1' WHERE id_usuario = 1001;
UPDATE USUARIOS SET nombre = 'UsuarioDeadlock2' WHERE id_usuario = 1002;

UPDATE CREDENCIAL_ACCESO SET email = 'deadlock1@mail.com' WHERE id_usuario = 1001;
UPDATE CREDENCIAL_ACCESO SET email = 'deadlock2@mail.com' WHERE id_usuario = 1002;
