-- Proyecto Refined: MySQL 8 / MariaDB 10.5+
-- Incluye estructura corregida, datos de prueba, DML, JOIN, procedimientos,
-- disparadores, DCL y TCL. Ejecute con un usuario con permisos de CREATE.

DROP DATABASE IF EXISTS BD_refined_proyecto_v2;
CREATE DATABASE BD_refined_proyecto_v2 CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE BD_refined_proyecto_v2;

CREATE TABLE inventario (
  id_inv INT AUTO_INCREMENT PRIMARY KEY,
  marca VARCHAR(55) NOT NULL,
  tipo_prod VARCHAR(60) NOT NULL,
  cant_max INT NOT NULL,
  cant_min INT NOT NULL,
  cant_actual INT NOT NULL,
  CONSTRAINT chk_inventario_cantidades CHECK (cant_max >= cant_min AND cant_min >= 0 AND cant_actual >= 0)
);

CREATE TABLE usuario (
  id_usu INT AUTO_INCREMENT PRIMARY KEY,
  nom_usu VARCHAR(55) NOT NULL,
  tipo_usu VARCHAR(65) NOT NULL,
  correo_usu VARCHAR(120) NOT NULL UNIQUE,
  telefono_usu VARCHAR(20) NOT NULL,
  contrasena_hash VARCHAR(255) NOT NULL
);

CREATE TABLE productos (
  id_pro INT AUTO_INCREMENT PRIMARY KEY,
  nom_prod VARCHAR(75) NOT NULL,
  tipo_prod VARCHAR(55) NOT NULL,
  marca_prod VARCHAR(40) NOT NULL,
  caracteristicas VARCHAR(100) NOT NULL,
  precio_prod_venta DECIMAL(12,2) NOT NULL,
  precio_prod_compra DECIMAL(12,2) NOT NULL,
  id_inventario_fk_producto INT NOT NULL,
  CONSTRAINT chk_producto_precios CHECK (precio_prod_venta >= 0 AND precio_prod_compra >= 0),
  CONSTRAINT fk_producto_inventario FOREIGN KEY (id_inventario_fk_producto) REFERENCES inventario(id_inv)
);

CREATE TABLE movimientosdelinv (
  id_mov INT AUTO_INCREMENT PRIMARY KEY,
  tipo_mov ENUM('ENTRADA','SALIDA','AJUSTE') NOT NULL,
  fecha_mov DATE NOT NULL,
  descripcion VARCHAR(100) NOT NULL,
  cantidad INT NOT NULL,
  id_prod_fk_mov_inv INT NOT NULL,
  id_inv_fk_mov_inv INT NOT NULL,
  id_usu_fk_mov_inv INT NOT NULL,
  CONSTRAINT chk_mov_cantidad CHECK (cantidad > 0),
  CONSTRAINT fk_mov_producto FOREIGN KEY (id_prod_fk_mov_inv) REFERENCES productos(id_pro),
  CONSTRAINT fk_mov_inventario FOREIGN KEY (id_inv_fk_mov_inv) REFERENCES inventario(id_inv),
  CONSTRAINT fk_mov_usuario FOREIGN KEY (id_usu_fk_mov_inv) REFERENCES usuario(id_usu)
);

CREATE TABLE pedido (
  id_pedido INT AUTO_INCREMENT PRIMARY KEY,
  fecha_pedido DATE NOT NULL,
  tipo_entrega VARCHAR(65) NOT NULL,
  descuento_porcentual DECIMAL(5,2) NOT NULL DEFAULT 0,
  id_usu_fk_pedido INT NOT NULL,
  CONSTRAINT chk_descuento CHECK (descuento_porcentual BETWEEN 0 AND 100),
  CONSTRAINT fk_pedido_usuario FOREIGN KEY (id_usu_fk_pedido) REFERENCES usuario(id_usu)
);

CREATE TABLE detalle_pedido (
  id_det_pedido INT AUTO_INCREMENT PRIMARY KEY,
  cantidad_articulos INT NOT NULL,
  precio_venta DECIMAL(12,2) NOT NULL,
  id_prod_fk_det_pedido INT NOT NULL,
  id_pedido_fk_det_pedido INT NOT NULL,
  CONSTRAINT chk_det_pedido CHECK (cantidad_articulos > 0 AND precio_venta >= 0),
  CONSTRAINT fk_det_pedido_producto FOREIGN KEY (id_prod_fk_det_pedido) REFERENCES productos(id_pro),
  CONSTRAINT fk_det_pedido_pedido FOREIGN KEY (id_pedido_fk_det_pedido) REFERENCES pedido(id_pedido)
);

CREATE TABLE venta (
  id_venta INT AUTO_INCREMENT PRIMARY KEY,
  fecha_venta DATE NOT NULL,
  valor_total_venta DECIMAL(12,2) NOT NULL,
  id_usuario_fk_venta INT NOT NULL,
  id_pedido_fk_venta INT NOT NULL UNIQUE,
  CONSTRAINT chk_venta_total CHECK (valor_total_venta >= 0),
  CONSTRAINT fk_venta_usuario FOREIGN KEY (id_usuario_fk_venta) REFERENCES usuario(id_usu),
  CONSTRAINT fk_venta_pedido FOREIGN KEY (id_pedido_fk_venta) REFERENCES pedido(id_pedido)
);

CREATE TABLE detalle_venta (
  id_detalle_venta INT AUTO_INCREMENT PRIMARY KEY,
  cantidad_articulos INT NOT NULL,
  precio_venta DECIMAL(12,2) NOT NULL,
  id_producto_fk_det_venta INT NOT NULL,
  id_venta_fk_det_venta INT NOT NULL,
  CONSTRAINT chk_det_venta CHECK (cantidad_articulos > 0 AND precio_venta >= 0),
  CONSTRAINT fk_det_venta_producto FOREIGN KEY (id_producto_fk_det_venta) REFERENCES productos(id_pro),
  CONSTRAINT fk_det_venta_venta FOREIGN KEY (id_venta_fk_det_venta) REFERENCES venta(id_venta)
);

CREATE TABLE pago (
  id_pago INT AUTO_INCREMENT PRIMARY KEY,
  fecha_pago DATE NOT NULL,
  monto_cancelado DECIMAL(12,2) NOT NULL,
  metodo_pago ENUM('EFECTIVO','CREDITO','DEBITO','TRANSFERENCIA') NOT NULL,
  estado_pago ENUM('PENDIENTE','PAGADO') NOT NULL,
  id_venta_fk_pago INT NOT NULL,
  CONSTRAINT chk_pago_monto CHECK (monto_cancelado >= 0),
  CONSTRAINT fk_pago_venta FOREIGN KEY (id_venta_fk_pago) REFERENCES venta(id_venta)
);

CREATE TABLE entrega (
  id_entrega INT AUTO_INCREMENT PRIMARY KEY,
  id_venta_fk_entrega INT NOT NULL UNIQUE,
  estado_entrega ENUM('PENDIENTE','PROGRAMADA','EN_CAMINO','ENTREGADA','CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
  FOREIGN KEY (id_venta_fk_entrega) REFERENCES venta(id_venta)
);

-- Las tres tablas siguientes representan alternativas de entrega. Para que cada
-- tabla tenga 10 filas de práctica, los mismos envíos se usan en cada modalidad.
-- En producción se debe elegir una sola modalidad por entrega, preferiblemente
-- con una columna tipo_modalidad y un trigger de validación.
CREATE TABLE contraentrega (
  id_contraentrega INT AUTO_INCREMENT PRIMARY KEY,
  id_entrega_fk_contraentrega INT NOT NULL UNIQUE,
  nombre_recibe VARCHAR(120) NOT NULL,
  direccion_entrega VARCHAR(250) NOT NULL,
  id_repartidor_fk_contraentrega INT,
  evidencia_entrega VARCHAR(500),
  FOREIGN KEY (id_entrega_fk_contraentrega) REFERENCES entrega(id_entrega),
  FOREIGN KEY (id_repartidor_fk_contraentrega) REFERENCES usuario(id_usu)
);
CREATE TABLE cita_previa (
  id_cita_previa INT AUTO_INCREMENT PRIMARY KEY,
  id_entrega_fk_cita INT NOT NULL UNIQUE,
  lugar_cita VARCHAR(200) NOT NULL,
  fecha_hora_cita DATETIME NOT NULL,
  nombre_asistente VARCHAR(120) NOT NULL,
  FOREIGN KEY (id_entrega_fk_cita) REFERENCES entrega(id_entrega)
);
CREATE TABLE retiro_tienda (
  id_retiro INT AUTO_INCREMENT PRIMARY KEY,
  id_entrega_fk_retiro INT NOT NULL UNIQUE,
  nombre_persona_retiro VARCHAR(120) NOT NULL,
  fecha_hora_retiro DATETIME NOT NULL,
  FOREIGN KEY (id_entrega_fk_retiro) REFERENCES entrega(id_entrega)
);

CREATE TABLE proveedor (
  id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
  nombre_proveedor VARCHAR(120) NOT NULL,
  tipo_documento VARCHAR(30), numero_documento VARCHAR(40) UNIQUE,
  telefono_proveedor VARCHAR(20), correo_proveedor VARCHAR(120) UNIQUE,
  direccion_proveedor VARCHAR(200),
  estado_proveedor ENUM('ACTIVO','INACTIVO') NOT NULL DEFAULT 'ACTIVO'
);
CREATE TABLE compra (
  id_compra INT AUTO_INCREMENT PRIMARY KEY,
  fecha_compra DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_proveedor_fk_compra INT NOT NULL,
  id_usuario_fk_compra INT NOT NULL,
  valor_total_compra DECIMAL(12,2) NOT NULL,
  estado_compra ENUM('PENDIENTE','RECIBIDA','CANCELADA') NOT NULL DEFAULT 'PENDIENTE',
  numero_comprobante VARCHAR(80) NOT NULL UNIQUE,
  CONSTRAINT chk_compra_total CHECK (valor_total_compra >= 0),
  FOREIGN KEY (id_proveedor_fk_compra) REFERENCES proveedor(id_proveedor),
  FOREIGN KEY (id_usuario_fk_compra) REFERENCES usuario(id_usu)
);
CREATE TABLE detalle_compra (
  id_detalle_compra INT AUTO_INCREMENT PRIMARY KEY,
  id_compra_fk_detalle INT NOT NULL, id_producto_fk_detalle INT NOT NULL,
  cantidad_comprada INT NOT NULL, costo_unitario DECIMAL(12,2) NOT NULL,
  subtotal_compra DECIMAL(12,2) NOT NULL,
  CONSTRAINT chk_det_compra CHECK (cantidad_comprada > 0 AND costo_unitario >= 0 AND subtotal_compra >= 0),
  FOREIGN KEY (id_compra_fk_detalle) REFERENCES compra(id_compra),
  FOREIGN KEY (id_producto_fk_detalle) REFERENCES productos(id_pro)
);
CREATE TABLE inversion (
  id_inversion INT AUTO_INCREMENT PRIMARY KEY,
  fecha_inversion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  concepto_inversion VARCHAR(120) NOT NULL, descripcion_inversion TEXT,
  valor_inversion DECIMAL(12,2) NOT NULL, metodo_pago VARCHAR(50),
  id_usuario_fk_inversion INT NOT NULL,
  CONSTRAINT chk_inversion_valor CHECK (valor_inversion >= 0),
  FOREIGN KEY (id_usuario_fk_inversion) REFERENCES usuario(id_usu)
);

-- DML: 10 registros por tabla
INSERT INTO inventario (marca,tipo_prod,cant_max,cant_min,cant_actual) VALUES
('Samsung','Celular',100,10,45),('Apple','Celular',80,8,30),('Xiaomi','Celular',90,10,50),('Lenovo','Portatil',50,5,20),('HP','Portatil',50,5,18),('Logitech','Accesorio',200,20,100),('Sony','Audio',120,12,55),('LG','Monitor',60,6,25),('Asus','Portatil',45,5,19),('JBL','Audio',150,15,70);
INSERT INTO usuario (nom_usu,tipo_usu,correo_usu,telefono_usu,contrasena_hash) VALUES
('Ana Torres','ADMIN','ana@refined.co','3000000001','$2y$hash_ana'),('Luis Gomez','VENDEDOR','luis@refined.co','3000000002','$2y$hash_luis'),('Sara Diaz','CLIENTE','sara@correo.co','3000000003','$2y$hash_sara'),('Carlos Ruiz','CLIENTE','carlos@correo.co','3000000004','$2y$hash_carlos'),('Marta Leon','REPARTIDOR','marta@refined.co','3000000005','$2y$hash_marta'),('Diego Rios','CLIENTE','diego@correo.co','3000000006','$2y$hash_diego'),('Laura Paz','CLIENTE','laura@correo.co','3000000007','$2y$hash_laura'),('Juan Soto','VENDEDOR','juan@refined.co','3000000008','$2y$hash_juan'),('Elena Mora','CLIENTE','elena@correo.co','3000000009','$2y$hash_elena'),('Pedro Gil','REPARTIDOR','pedro@refined.co','3000000010','$2y$hash_pedro');
INSERT INTO productos (nom_prod,tipo_prod,marca_prod,caracteristicas,precio_prod_venta,precio_prod_compra,id_inventario_fk_producto) VALUES
('Galaxy A55','Celular','Samsung','256GB 5G',1500000,1100000,1),('iPhone 15','Celular','Apple','128GB',3800000,3200000,2),('Redmi Note 13','Celular','Xiaomi','256GB',950000,700000,3),('ThinkPad E14','Portatil','Lenovo','16GB RAM',3200000,2600000,4),('Pavilion 15','Portatil','HP','8GB RAM',2800000,2200000,5),('Mouse MX','Accesorio','Logitech','Inalambrico',280000,180000,6),('WH-CH520','Audio','Sony','Bluetooth',220000,140000,7),('UltraGear 24','Monitor','LG','144Hz',850000,650000,8),('Vivobook 15','Portatil','Asus','512GB SSD',3000000,2400000,9),('Tune 510BT','Audio','JBL','Bluetooth',180000,110000,10);
INSERT INTO pedido (fecha_pedido,tipo_entrega,descuento_porcentual,id_usu_fk_pedido) VALUES
('2026-11-01','DOMICILIO',0,3),('2026-11-02','RETIRO',5,4),('2026-11-03','CITA',0,6),('2026-11-04','DOMICILIO',10,7),('2026-11-05','RETIRO',0,9),('2026-11-06','CITA',0,3),('2026-11-07','DOMICILIO',5,4),('2026-11-08','RETIRO',0,6),('2026-11-09','CITA',0,7),('2026-11-10','DOMICILIO',0,9);
INSERT INTO detalle_pedido (cantidad_articulos,precio_venta,id_prod_fk_det_pedido,id_pedido_fk_det_pedido) VALUES
(1,1500000,1,1),(1,3800000,2,2),(2,950000,3,3),(1,3200000,4,4),(1,2800000,5,5),(3,280000,6,6),(2,220000,7,7),(1,850000,8,8),(1,3000000,9,9),(2,180000,10,10);
INSERT INTO venta (fecha_venta,valor_total_venta,id_usuario_fk_venta,id_pedido_fk_venta) VALUES
('2026-11-01',1500000,2,1),('2026-11-02',3610000,8,2),('2026-11-03',1900000,2,3),('2026-11-04',2880000,8,4),('2026-11-05',2800000,2,5),('2026-11-06',840000,8,6),('2026-11-07',440000,2,7),('2026-11-08',850000,8,8),('2026-11-09',3000000,2,9),('2026-11-10',360000,8,10);
INSERT INTO detalle_venta (cantidad_articulos,precio_venta,id_producto_fk_det_venta,id_venta_fk_det_venta) VALUES
(1,1500000,1,1),(1,3800000,2,2),(2,950000,3,3),(1,3200000,4,4),(1,2800000,5,5),(3,280000,6,6),(2,220000,7,7),(1,850000,8,8),(1,3000000,9,9),(2,180000,10,10);
INSERT INTO pago (fecha_pago,monto_cancelado,metodo_pago,estado_pago,id_venta_fk_pago) VALUES
('2026-11-01',1500000,'DEBITO','PAGADO',1),('2026-11-02',3610000,'CREDITO','PAGADO',2),('2026-11-03',1900000,'TRANSFERENCIA','PAGADO',3),('2026-11-04',2880000,'CREDITO','PAGADO',4),('2026-11-05',2800000,'EFECTIVO','PAGADO',5),('2026-11-06',840000,'DEBITO','PAGADO',6),('2026-11-07',440000,'TRANSFERENCIA','PAGADO',7),('2026-11-08',850000,'EFECTIVO','PAGADO',8),('2026-11-09',3000000,'CREDITO','PENDIENTE',9),('2026-11-10',360000,'DEBITO','PAGADO',10);
INSERT INTO entrega (id_venta_fk_entrega,estado_entrega) VALUES (1,'ENTREGADA'),(2,'ENTREGADA'),(3,'EN_CAMINO'),(4,'PROGRAMADA'),(5,'PENDIENTE'),(6,'ENTREGADA'),(7,'EN_CAMINO'),(8,'PROGRAMADA'),(9,'PENDIENTE'),(10,'CANCELADA');
INSERT INTO contraentrega (id_entrega_fk_contraentrega,nombre_recibe,direccion_entrega,id_repartidor_fk_contraentrega,evidencia_entrega) VALUES
(1,'Sara Diaz','Calle 1 # 10-20',5,'foto_01.jpg'),(2,'Carlos Ruiz','Calle 2 # 10-20',10,'foto_02.jpg'),(3,'Diego Rios','Calle 3 # 10-20',5,'foto_03.jpg'),(4,'Laura Paz','Calle 4 # 10-20',10,'foto_04.jpg'),(5,'Elena Mora','Calle 5 # 10-20',5,'foto_05.jpg'),(6,'Sara Diaz','Calle 6 # 10-20',10,'foto_06.jpg'),(7,'Carlos Ruiz','Calle 7 # 10-20',5,'foto_07.jpg'),(8,'Diego Rios','Calle 8 # 10-20',10,'foto_08.jpg'),(9,'Laura Paz','Calle 9 # 10-20',5,'foto_09.jpg'),(10,'Elena Mora','Calle 10 # 10-20',10,'foto_10.jpg');
INSERT INTO cita_previa (id_entrega_fk_cita,lugar_cita,fecha_hora_cita,nombre_asistente) VALUES
(1,'Centro Comercial','2026-11-12 10:00:00','Sara Diaz'),(2,'Plaza Central','2026-11-12 11:00:00','Carlos Ruiz'),(3,'Parque Norte','2026-11-12 12:00:00','Diego Rios'),(4,'Cafeteria Uno','2026-11-13 10:00:00','Laura Paz'),(5,'Estacion Sur','2026-11-13 11:00:00','Elena Mora'),(6,'Centro Comercial','2026-11-13 12:00:00','Sara Diaz'),(7,'Plaza Central','2026-11-14 10:00:00','Carlos Ruiz'),(8,'Parque Norte','2026-11-14 11:00:00','Diego Rios'),(9,'Cafeteria Uno','2026-11-14 12:00:00','Laura Paz'),(10,'Estacion Sur','2026-11-15 10:00:00','Elena Mora');
INSERT INTO retiro_tienda (id_entrega_fk_retiro,nombre_persona_retiro,fecha_hora_retiro) VALUES
(1,'Sara Diaz','2026-11-12 09:00:00'),(2,'Carlos Ruiz','2026-11-12 09:30:00'),(3,'Diego Rios','2026-11-12 10:00:00'),(4,'Laura Paz','2026-11-12 10:30:00'),(5,'Elena Mora','2026-11-12 11:00:00'),(6,'Sara Diaz','2026-11-13 09:00:00'),(7,'Carlos Ruiz','2026-11-13 09:30:00'),(8,'Diego Rios','2026-11-13 10:00:00'),(9,'Laura Paz','2026-11-13 10:30:00'),(10,'Elena Mora','2026-11-13 11:00:00');
INSERT INTO proveedor (nombre_proveedor,tipo_documento,numero_documento,telefono_proveedor,correo_proveedor,direccion_proveedor,estado_proveedor) VALUES
('Tecno Uno','NIT','900000001','601000001','ventas@tecno1.co','Bogota','ACTIVO'),('Digital Dos','NIT','900000002','601000002','ventas@digital2.co','Medellin','ACTIVO'),('Movil Tres','NIT','900000003','601000003','ventas@movil3.co','Cali','ACTIVO'),('Computo Cuatro','NIT','900000004','601000004','ventas@computo4.co','Bogota','ACTIVO'),('Audio Cinco','NIT','900000005','601000005','ventas@audio5.co','Barranquilla','ACTIVO'),('Vision Seis','NIT','900000006','601000006','ventas@vision6.co','Bucaramanga','ACTIVO'),('Red Siete','NIT','900000007','601000007','ventas@red7.co','Pereira','ACTIVO'),('Gadget Ocho','NIT','900000008','601000008','ventas@gadget8.co','Manizales','ACTIVO'),('Electron Nueve','NIT','900000009','601000009','ventas@electron9.co','Tunja','INACTIVO'),('Tech Diez','NIT','900000010','601000010','ventas@tech10.co','Ibague','ACTIVO');
INSERT INTO compra (fecha_compra,id_proveedor_fk_compra,id_usuario_fk_compra,valor_total_compra,estado_compra,numero_comprobante) VALUES
('2026-10-01 08:00:00',1,1,1100000,'RECIBIDA','FC-001'),('2026-10-02 08:00:00',2,1,3200000,'RECIBIDA','FC-002'),('2026-10-03 08:00:00',3,1,700000,'RECIBIDA','FC-003'),('2026-10-04 08:00:00',4,1,2600000,'RECIBIDA','FC-004'),('2026-10-05 08:00:00',5,1,2200000,'RECIBIDA','FC-005'),('2026-10-06 08:00:00',6,1,180000,'RECIBIDA','FC-006'),('2026-10-07 08:00:00',7,1,140000,'RECIBIDA','FC-007'),('2026-10-08 08:00:00',8,1,650000,'RECIBIDA','FC-008'),('2026-10-09 08:00:00',10,1,2400000,'RECIBIDA','FC-009'),('2026-10-10 08:00:00',9,1,110000,'RECIBIDA','FC-010');
INSERT INTO detalle_compra (id_compra_fk_detalle,id_producto_fk_detalle,cantidad_comprada,costo_unitario,subtotal_compra) VALUES
(1,1,1,1100000,1100000),(2,2,1,3200000,3200000),(3,3,1,700000,700000),(4,4,1,2600000,2600000),(5,5,1,2200000,2200000),(6,6,1,180000,180000),(7,7,1,140000,140000),(8,8,1,650000,650000),(9,9,1,2400000,2400000),(10,10,1,110000,110000);
INSERT INTO inversion (fecha_inversion,concepto_inversion,descripcion_inversion,valor_inversion,metodo_pago,id_usuario_fk_inversion) VALUES
('2026-01-01 09:00:00','Publicidad','Campana digital',500000,'TRANSFERENCIA',1),('2026-02-01 09:00:00','Software','Licencias',350000,'TARJETA',1),('2026-03-01 09:00:00','Mobiliario','Escritorio',700000,'TRANSFERENCIA',1),('2026-04-01 09:00:00','Publicidad','Redes sociales',450000,'TARJETA',1),('2026-05-01 09:00:00','Capacitacion','Curso ventas',300000,'EFECTIVO',1),('2026-06-01 09:00:00','Empaque','Material empaque',250000,'TRANSFERENCIA',1),('2026-07-01 09:00:00','Software','Hosting',200000,'TARJETA',1),('2026-08-01 09:00:00','Publicidad','Impresos',180000,'EFECTIVO',1),('2026-09-01 09:00:00','Equipo','Impresora',900000,'TRANSFERENCIA',1),('2026-10-01 09:00:00','Mantenimiento','Soporte tecnico',150000,'EFECTIVO',1);

-- Movimientos después de cargar inventario. Los triggers actualizan las existencias.
DELIMITER //
CREATE TRIGGER tr_movimiento_entrada AFTER INSERT ON movimientosdelinv FOR EACH ROW
BEGIN
  IF NEW.tipo_mov = 'ENTRADA' THEN UPDATE inventario SET cant_actual = cant_actual + NEW.cantidad WHERE id_inv = NEW.id_inv_fk_mov_inv;
  ELSEIF NEW.tipo_mov = 'SALIDA' THEN
    IF (SELECT cant_actual FROM inventario WHERE id_inv = NEW.id_inv_fk_mov_inv) < NEW.cantidad THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Stock insuficiente'; END IF;
    UPDATE inventario SET cant_actual = cant_actual - NEW.cantidad WHERE id_inv = NEW.id_inv_fk_mov_inv;
  END IF;
END//
CREATE PROCEDURE sp_registrar_pedido(IN p_usuario INT, IN p_producto INT, IN p_cantidad INT, IN p_entrega VARCHAR(65))
BEGIN
  DECLARE v_precio DECIMAL(12,2);
  SELECT precio_prod_venta INTO v_precio FROM productos WHERE id_pro = p_producto;
  INSERT INTO pedido(fecha_pedido,tipo_entrega,descuento_porcentual,id_usu_fk_pedido) VALUES (CURDATE(),p_entrega,0,p_usuario);
  INSERT INTO detalle_pedido(cantidad_articulos,precio_venta,id_prod_fk_det_pedido,id_pedido_fk_det_pedido) VALUES (p_cantidad,v_precio,p_producto,LAST_INSERT_ID());
END//
CREATE PROCEDURE sp_ventas_por_cliente(IN p_usuario INT)
BEGIN
  SELECT v.id_venta,v.fecha_venta,v.valor_total_venta,p.estado_pago FROM venta v JOIN pago p ON p.id_venta_fk_pago=v.id_venta WHERE v.id_usuario_fk_venta=p_usuario;
END//
DELIMITER ;
INSERT INTO movimientosdelinv (tipo_mov,fecha_mov,descripcion,cantidad,id_prod_fk_mov_inv,id_inv_fk_mov_inv,id_usu_fk_mov_inv) VALUES
('ENTRADA','2026-11-01','Recepcion inicial',5,1,1,1),('SALIDA','2026-11-02','Venta producto',1,2,2,2),('ENTRADA','2026-11-03','Recepcion inicial',4,3,3,1),('SALIDA','2026-11-04','Venta producto',1,4,4,8),('ENTRADA','2026-11-05','Recepcion inicial',3,5,5,1),('SALIDA','2026-11-06','Venta producto',2,6,6,2),('ENTRADA','2026-11-07','Recepcion inicial',6,7,7,1),('SALIDA','2026-11-08','Venta producto',1,8,8,8),('ENTRADA','2026-11-09','Recepcion inicial',2,9,9,1),('SALIDA','2026-11-10','Venta producto',2,10,10,2);

-- SELECT y JOIN
SELECT pr.nom_prod, i.marca, i.cant_actual, pr.precio_prod_venta FROM productos pr JOIN inventario i ON i.id_inv=pr.id_inventario_fk_producto;
SELECT v.id_venta, u.nom_usu AS cliente, p.nom_prod, dv.cantidad_articulos, v.valor_total_venta FROM venta v JOIN pedido pe ON pe.id_pedido=v.id_pedido_fk_venta JOIN usuario u ON u.id_usu=pe.id_usu_fk_pedido JOIN detalle_venta dv ON dv.id_venta_fk_det_venta=v.id_venta JOIN productos p ON p.id_pro=dv.id_producto_fk_det_venta;
SELECT c.id_compra, pv.nombre_proveedor, u.nom_usu AS responsable, c.valor_total_compra FROM compra c JOIN proveedor pv ON pv.id_proveedor=c.id_proveedor_fk_compra JOIN usuario u ON u.id_usu=c.id_usuario_fk_compra;

-- UPDATE, DELETE y TCL: la eliminación se revierte para mantener los 10 registros.
START TRANSACTION;
UPDATE productos SET precio_prod_venta = 1550000 WHERE id_pro = 1;
SAVEPOINT antes_de_eliminar;
DELETE FROM detalle_venta WHERE id_detalle_venta = 10;
ROLLBACK TO SAVEPOINT antes_de_eliminar;
COMMIT;

-- DCL: ejecútelo solo con un usuario administrador y adapte host/clave.
-- CREATE USER 'consulta_refined'@'localhost' IDENTIFIED BY 'ClaveSegura_2026!';
-- GRANT SELECT ON BD_refined_proyecto_v2.* TO 'consulta_refined'@'localhost';
-- REVOKE INSERT, UPDATE, DELETE ON BD_refined_proyecto_v2.* FROM 'consulta_refined'@'localhost';
-- FLUSH PRIVILEGES;
