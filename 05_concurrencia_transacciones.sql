USE tfi_basededatos1;

DROP PROCEDURE IF EXISTS sp_actualizar_usuario_con_retry;
DELIMITER //

CREATE PROCEDURE sp_actualizar_usuario_con_retry(
    IN p_id_usuario BIGINT,
    IN p_nuevo_nombre VARCHAR(100),
    IN p_nuevo_email VARCHAR(255)
)
BEGIN
    DECLARE v_retry_count INT DEFAULT 0;
    DECLARE v_max_retries INT DEFAULT 2;
    DECLARE v_deadlock_detected BOOLEAN DEFAULT FALSE;

    -- Handler para Deadlock (Error 1213)
    DECLARE EXIT HANDLER FOR 1213 
    BEGIN
        SET v_deadlock_detected = TRUE;
        ROLLBACK;
    END;

    -- Bucle de reintento con etiqueta
    retry_loop: WHILE v_retry_count <= v_max_retries DO
        SET v_deadlock_detected = FALSE;

        START TRANSACTION;

        -- Actualización en tabla USUARIOS
        UPDATE USUARIOS
        SET nombre = p_nuevo_nombre
        WHERE id_usuario = p_id_usuario;

        -- Actualización en tabla CREDENCIAL_ACCESO
        UPDATE CREDENCIAL_ACCESO
        SET email = p_nuevo_email
        WHERE id_usuario = p_id_usuario;

        -- Confirmar o reintentar
        IF NOT v_deadlock_detected THEN
            COMMIT;
            SELECT CONCAT('Transacción exitosa para el usuario ', p_id_usuario,
                          ' en el intento ', v_retry_count + 1) AS Resultado;
            LEAVE retry_loop;
        ELSE
            SET v_retry_count = v_retry_count + 1;

            IF v_retry_count <= v_max_retries THEN
                SELECT CONCAT('Deadlock detectado. Reintentando... Intento ',
                              v_retry_count, ' de ', v_max_retries) AS LogMessage;
            ELSE
                SELECT CONCAT('Transacción fallida: se superó el máximo de ',
                              v_max_retries, ' reintentos para el usuario ',
                              p_id_usuario, '.') AS Resultado;
            END IF;
        END IF;

    END WHILE retry_loop;

END //

DELIMITER ;