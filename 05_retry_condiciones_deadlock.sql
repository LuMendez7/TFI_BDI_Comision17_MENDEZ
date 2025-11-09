USE tfi_basededatos1;

INSERT INTO TIPO_USUARIO (id_tipo, nombre_tipo) VALUES (1,'Administrador') 
  ON DUPLICATE KEY UPDATE nombre_tipo = VALUES(nombre_tipo);

INSERT INTO USUARIOS (id_usuario, nombre, apellido, dni, fecha_nacimiento, estado_registro, id_tipo)
VALUES (1001,'TestA','Sim','90000001','1990-01-01','A',2),
       (1002,'TestB','Sim','90000002','1990-02-02','A',2)
ON DUPLICATE KEY UPDATE nombre=VALUES(nombre), apellido=VALUES(apellido), dni=VALUES(dni);

INSERT INTO CREDENCIAL_ACCESO (id_usuario, email, password_hash)
VALUES (1001,'testa.sim@demo.com', SHA2(CONCAT('90000001','_',1001),256)),
       (1002,'testb.sim@demo.com', SHA2(CONCAT('90000002','_',1002),256))
ON DUPLICATE KEY UPDATE email=VALUES(email), password_hash=VALUES(password_hash);