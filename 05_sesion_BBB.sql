USE tfi_basededatos1;

START TRANSACTION;
UPDATE USUARIOS SET nombre = 'Cambio_Consolidado_RC' WHERE id_usuario = 1001;
COMMIT;

SELECT nombre FROM USUARIOS WHERE id_usuario = 1001;
