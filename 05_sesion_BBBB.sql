USE tfi_basededatos1;
START TRANSACTION;
UPDATE USUARIOS SET nombre = 'Cambio_Hecho_RCY_RR' WHERE id_usuario = 1001;
COMMIT;