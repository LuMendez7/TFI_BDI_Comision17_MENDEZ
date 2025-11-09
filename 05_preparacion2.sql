USE tfi_basededatos1;

UPDATE USUARIOS SET nombre = 'ValorOriginal' WHERE id_usuario = 1001;
COMMIT;

SELECT id_usuario, nombre FROM USUARIOS WHERE id_usuario = 1001;
