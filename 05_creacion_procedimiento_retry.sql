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
    DECLARE v_backoff_seconds DOUBLE DEFAULT 0.25; -- backoff inicial en segundos

    -- Handler para Deadlock (ERROR 1213) y SQLSTATE 40001
    DECLARE EXIT HANDLER FOR 1213, SQLSTATE '40001'
    BEGIN
        SET v_deadlock_detected = TRUE;
        ROLLBACK;
    END;

    retry_loop: WHILE v_retry_count <= v_max_retries DO
        SET v_deadlock_detected = FALSE;

        START TRANSACTION;

        -- Intento de actualización en tablas objetivo
        UPDATE USUARIOS
        SET nombre = p_nuevo_nombre
        WHERE id_usuario = p_id_usuario;

        UPDATE CREDENCIAL_ACCESO
        SET email = p_nuevo_email
        WHERE id_usuario = p_id_usuario;

        IF NOT v_deadlock_detected THEN
            COMMIT;
            SELECT CONCAT('Transacción exitosa para el usuario ', p_id_usuario,
                          ' en el intento ', v_retry_count + 1) AS Resultado;
            LEAVE retry_loop;
        ELSE
            -- Marca reintento y aplica backoff antes de reintentar
            SET v_retry_count = v_retry_count + 1;

            IF v_retry_count <= v_max_retries THEN
                SELECT CONCAT('Deadlock detectado. Reintentando... Intento ',
                              v_retry_count, ' de ', v_max_retries) AS LogMessage;
                DO SLEEP(v_backoff_seconds);                 -- <-- PAUSA (backoff)
                SET v_backoff_seconds = v_backoff_seconds * 2; -- backoff exponencial corto
            ELSE
                SELECT CONCAT('Transacción fallida: se superó el máximo de ',
                              v_max_retries, ' reintentos para el usuario ',
                              p_id_usuario, '.') AS Resultado;
            END IF;
        END IF;

    END WHILE retry_loop;

END //

DELIMITER ;
