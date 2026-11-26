SET NAMES 'utf8mb4';
CREATE DATABASE IF NOT EXISTS the_motor_face;
  
USE the_motor_face;

CREATE TABLE Cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    correo VARCHAR(100) UNIQUE,
    direccion VARCHAR(150),
    contraseña VARCHAR(256) NOT NULL
);

CREATE TABLE Vehiculo (
    id_vehiculo INT AUTO_INCREMENT PRIMARY KEY,
    placa CHAR(10) NOT NULL UNIQUE,
    marca VARCHAR(50) NOT NULL,
    modelo VARCHAR(50) NOT NULL,
    `Año` INT,
    color VARCHAR(30),
    cilindraje INT,
    id_cliente INT NOT NULL,

    CONSTRAINT fk_vehiculo_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CHECK (`Año` IS NULL OR `Año` BETWEEN 1886 AND 2100),
    CHECK (cilindraje IS NULL OR cilindraje > 0)
);

CREATE TABLE Administrador (
    id_administrador INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    correo VARCHAR(100) NOT NULL UNIQUE,
    contraseña VARCHAR(256) NOT NULL,
    telefono VARCHAR(20)
);

CREATE TABLE Tecnico (
    id_tecnico INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    especialidad VARCHAR(50) NOT NULL,
    telefono VARCHAR(20),
    correo VARCHAR(100) UNIQUE
);

CREATE TABLE Servicio_mecanico (
    id_servicio INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    descripcion TEXT,
    precio DECIMAL(10,2) NOT NULL,
    tiempoEstimado INT NOT NULL,

    CHECK (precio >= 0),
    CHECK (tiempoEstimado > 0)
);

CREATE TABLE Repuesto (
    id_repuesto INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(60) NOT NULL,
    descripcion VARCHAR(150),
    precio DECIMAL(10,2) NOT NULL,
    stockMinimo INT NOT NULL DEFAULT 0,

    CHECK (precio >= 0),
    CHECK (stockMinimo >= 0)
);

CREATE TABLE Proveedor (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    nombreEmpresa VARCHAR(80) NOT NULL,
    nit VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    correo VARCHAR(100),
    direccion VARCHAR(150)
);

CREATE TABLE Orden_servicio (
    id_orden INT AUTO_INCREMENT PRIMARY KEY,
    fechaIngreso DATE NOT NULL,
    fechaEntrega DATE,
    estado VARCHAR(30) NOT NULL DEFAULT 'Pendiente',
    diagnostico TEXT,
    costoManoObra DECIMAL(10,2) NOT NULL DEFAULT 0,
    costoRepuesto DECIMAL(10,2) NOT NULL DEFAULT 0,
    descuento DECIMAL(5,2) NOT NULL DEFAULT 0,
    costoTotal DECIMAL(10,2) NOT NULL DEFAULT 0,

    id_vehiculo INT NOT NULL,
    id_cliente INT NOT NULL,
    id_tecnico INT NOT NULL,
    id_administrador INT NOT NULL,
    id_servicio INT NOT NULL,

    CONSTRAINT fk_orden_vehiculo
        FOREIGN KEY (id_vehiculo)
        REFERENCES Vehiculo(id_vehiculo)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_orden_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_orden_tecnico
        FOREIGN KEY (id_tecnico)
        REFERENCES Tecnico(id_tecnico)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_orden_administrador
        FOREIGN KEY (id_administrador)
        REFERENCES Administrador(id_administrador)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_orden_servicio
        FOREIGN KEY (id_servicio)
        REFERENCES Servicio_mecanico(id_servicio)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CHECK (fechaEntrega IS NULL OR fechaEntrega >= fechaIngreso),
    CHECK (costoManoObra >= 0),
    CHECK (costoRepuesto >= 0),
    CHECK (descuento >= 0 AND descuento <= 100),
    CHECK (costoTotal >= 0)
);


CREATE TABLE Detalle_repuesto (
    id_detalle INT AUTO_INCREMENT PRIMARY KEY,
    cantidad INT NOT NULL,
    precioUnitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    id_orden INT NOT NULL,
    id_repuesto INT NOT NULL,

    CONSTRAINT fk_detalle_orden
        FOREIGN KEY (id_orden)
        REFERENCES Orden_servicio(id_orden)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_detalle_repuesto
        FOREIGN KEY (id_repuesto)
        REFERENCES Repuesto(id_repuesto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CHECK (cantidad > 0),
    CHECK (precioUnitario >= 0),
    CHECK (subtotal >= 0)
);

CREATE TABLE Inventario (
    id_inventario INT AUTO_INCREMENT PRIMARY KEY,
    cantidadDisponibilidad INT NOT NULL,
    fechaMovimiento DATE NOT NULL,
    tipoMovimiento VARCHAR(30) NOT NULL,
    id_repuesto INT NOT NULL,

    CONSTRAINT fk_inventario_repuesto
        FOREIGN KEY (id_repuesto)
        REFERENCES Repuesto(id_repuesto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CHECK (cantidadDisponibilidad >= 0),
    CHECK (tipoMovimiento IN ('Entrada', 'Salida', 'Ajuste'))
);

CREATE TABLE Reporte (
    id_reporte INT AUTO_INCREMENT PRIMARY KEY,
    fecha DATE NOT NULL,
    contenido TEXT,
    totalManoObra DECIMAL(10,2) NOT NULL DEFAULT 0,
    totalRepuestos DECIMAL(10,2) NOT NULL DEFAULT 0,
    descuento DECIMAL(5,2) NOT NULL DEFAULT 0,
    totalPagar DECIMAL(10,2) NOT NULL DEFAULT 0,
    id_orden INT NOT NULL,

    CONSTRAINT fk_reporte_orden
        FOREIGN KEY (id_orden)
        REFERENCES Orden_servicio(id_orden)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CHECK (totalManoObra >= 0),
    CHECK (totalRepuestos >= 0),
    CHECK (descuento >= 0 AND descuento <= 100),
    CHECK (totalPagar >= 0)
);
INSERT INTO Cliente (nombre, apellido, documento, telefono, correo, direccion, contraseña) 
VALUES 
('David', 'Pérez', '90807060', '3001234567', 'david@email.com', 'Calle 123 #45-67', 'secreta123'),
('Juan', 'Pérez', '2131415161', '3001234568', 'juan@email.com', 'Calle 45 #12-34', 'secreta123'),
('Andrés', 'Rodríguez', '11223344', '3209876543', 'andres@email.com', 'Avenida 68 #10-20', 'clave789'),
('Valentina', 'Gómez', '98765432', '3109876543', 'valentina@email.com', 'Carrera 45 #12-34', 'clave456'),
('Mateo', 'Silva', '55443322', '3151234569', 'mateo@email.com', 'Calle 80 #15-90', 'mateo2026'),
('Sofía', 'Torres', '66778899', '3169876540', 'sofia@email.com', 'Transversal 32 #45-12', 'sofiapass'),
('Alejandro', 'Ruiz', '44332211', '3174561230', 'alejandro@email.com', 'Diagonal 23 #56-78', 'ruiz2026'),
('Mariana', 'López', '99887766', '3187894561', 'mariana@email.com', 'Calle 10 #5-20', 'marianapass'),
('Daniel', 'Morales', '33221100', '3193216549', 'daniel@email.com', 'Carrera 7 #72-10', 'daniel123'),
('Laura', 'Castro', '22110099', '3206549870', 'laura@email.com', 'Avenida Chile #65-43', 'lauracastro'),
('Santiago', 'Vargas', '77665544', '3217891234', 'santiago@email.com', 'Calle 53 #20-15', 'vargaspass'),
('Camila', 'Jiménez', '88552211', '3224567890', 'camila@email.com', 'Carrera 15 #88-25', 'camilajs');

INSERT INTO Vehiculo (placa, marca, modelo,  `Año`, cilindraje, id_cliente) 
VALUES 
('WPL712', 'Chevrolet', 'Spark', 2018, 1200, 1),
('XYZ789', 'Renault', 'Logan', 2018, 1600, 2),
('MNO456', 'Mazda', '3', 2020, 2000, 3),
('JKL321', 'Kia', 'Picanto', 2019, 1000, 4),
('QWE654', 'Toyota', 'Corolla', 2021, 1800, 5),
('RTY987', 'Chevrolet', 'Onix', 2022, 1400, 6),
('UIO159', 'Renault', 'Sandero', 2017, 1600, 7),
('PAS753', 'Ford', 'Fiesta', 2016, 1600, 8),
('FGH852', 'Nissan', 'March', 2018, 1600, 9),
('CVB951', 'Hyundai', 'Accent', 2019, 1400, 10),
('ZXC357', 'Volkswagen', 'Gol', 2017, 1600, 11),
('BNM951', 'Suzuki', 'Swift', 2021, 1200, 12);


INSERT INTO Administrador (nombre, correo, contraseña) 
VALUES 
('Claudia', 'claudia.admin@themotorsface.com', 'admin123'),
('Esteban', 'esteban.admin@themotorsface.com', 'admin456'),
('Marcela', 'marcela.admin@themotorsface.com', 'admin789'),
('Ricardo', 'ricardo.admin@themotorsface.com', 'pass123'),
('Lucía',  'lucia.admin@themotorsface.com', 'pass456'),
('Héctor',  'hector.admin@themotorsface.com', 'pass789'),
('Andrea', 'andrea.admin@themotorsface.com', 'secure123'),
('Gabriel', 'gabriel.admin@themotorsface.com', 'secure456'),
('Natalia', 'natalia.admin@themotorsface.com', 'secure789'),
('Mauricio','mauricio.admin@themotorsface.com', 'motor2026'),
('Tatiana', 'tatiana.admin@themotorsface.com', 'face2026'),
('Julián', 'julian.admin@themotorsface.com', 'admin2026');

INSERT INTO Tecnico (nombre, especialidad, telefono, correo) 
VALUES 
('Felipe Rojas', 'Motor y Transmision', '3101112233', 'felipe.rojas@email.com'),
('Julian Giraldo', 'Frenos y Suspension', '3112223344', 'julian.giraldo@email.com'),
('Diana Medina', 'Electricidad Automotriz', '3123334455', 'diana.medina@email.com'),
('Samuel Perez', 'Inyeccion Electronica', '3134445566', 'samuel.perez@email.com'),
('Valeria Londono', 'Aire Acondicionado', '3145556677', 'valeria.londono@email.com'),
('Mateo Orozco', 'Caja de Cambios', '3156667788', 'mateo.orozco@email.com'),
('Camila Bedoya', 'Alineacion y Ejes', '3167778899', 'camila.bedoya@email.com'),
('David Cardona', 'Frenos ABS', '3178889900', 'david.cardona@email.com'),
('Sara Quintero', 'Sistemas de Escape', '3189990011', 'sara.quintero@email.com'),
('Tomas Valencia', 'Pintura y Estetica', '3190001122', 'tomas.valencia@email.com'),
('Isabella Restrepo', 'Diagnostico por Escaner', '3201112233', 'isabella.restrepo@email.com'),
('Lucas Echeverri', 'Suspension Avanzada', '3212223344', 'lucas.echeverri@email.com');

INSERT INTO Servicio_mecanico (nombre, descripcion, precio, tiempoEstimado) 
VALUES 
('Mantenimiento preventivo', 'Cambio de aceite, filtros y revision general', 80000.00, 2),
('Sincronizacion de motor', 'Limpieza de inyectores y cambio de bujias', 120000.00, 4),
('Reparacion de frenos', 'Rectificacion de discos y cambio de pastillas', 110000.00, 3),
('Alineacion y balanceo', 'Alineacion computarizada y tramado de rines', 60000.00, 1),
('Cambio de embrague', 'Sustitucion de disco, prensa y balinera', 200000.00, 5),
('Revision del sistema electrico', 'Escaneo general y revision de fusibles', 90000.00, 2),
('Carga de aire acondicionado', 'Recarga de gas refrigerante y limpieza de conductos', 95000.00, 2),
('Cambio de amortiguadores', 'Sustitucion de suspension delantera o trasera', 150000.00, 4),
('Cambio de correa de reparticion', 'Sustitucion de kit de correa y tensores', 180000.00, 4),
('Lavado de motor', 'Limpieza especializada de compartimiento de motor', 50000.00, 1),
('Reparacion de arranque', 'Mantenimiento y cambio de carbones de arranque', 130000.00, 3),
('Revision tecnomecanica previa', 'Inspeccion de 40 puntos clave para viaje o revision', 70000.00, 2);

INSERT INTO Repuesto (nombre, descripcion, precio, stockMinimo) 
VALUES 
('Pastillas de freno delanteras', 'Juego de pastillas ceramicas', 120000.00, 5),
('Aceite sintetico 5W-30', 'Lubricante de alta durabilidad', 45000.00, 10),
('Filtro de aceite', 'Filtro de alta eficiencia para motor', 25000.00, 8),
('Bateria 12V 60Ah', 'Bateria libre de mantenimiento', 350000.00, 3),
('Bujias de encendido', 'Bujias de iridio', 90000.00, 6),
('Amortiguadores delanteros', 'Suspension hidraulica reforzada', 280000.00, 2),
('Kit de embrague', 'Disco, prensa y balinera', 450000.00, 2),
('Filtro de aire', 'Filtro de aire lavable', 35000.00, 7),
('Correa de reparticion', 'Correa dentada de sincronizacion', 110000.00, 4),
('Llantas 185/65 R15', 'Llanta radial para terreno seco y mojado', 220000.00, 4),
('Refrigerante para radiador', 'Liquido refrigerante anticorrosivo', 38000.00, 10),
('Kit de bujes de tijera', 'Bujes en poliuretano', 85000.00, 5);

INSERT INTO Proveedor (nombreEmpresa, nit, telefono, correo, direccion) 
VALUES 
('Repuestos y Mas S.A.S.', '900123456-1', '3011111111', 'ventas@repuestosymas.com', 'Calle 100 #15-20'),
('Lubricantes del Norte', '900234567-2', '3022222222', 'contacto@lubricantesnorte.com', 'Carrera 30 #45-10'),
('Frenos y Partes Colombia', '900345678-3', '3033333333', 'info@frenoscolombia.com', 'Avenida 68 #22-30'),
('Baterias y Accesorios S.A.', '900456789-4', '3044444444', 'ventas@bateriasaccesorios.com', 'Calle 13 #68-50'),
('Autopartes Globales', '900567890-5', '3055555555', 'soporte@autopartesglobal.com', 'Carrera 7 #127-40'),
('Distribuidora Electrica Motor', '900678901-6', '3066666666', 'contacto@electricamotor.com', 'Calle 80 #20-15'),
('Suspensiones y Transmisiones', '900789012-7', '3077777777', 'ventas@suspensionesymas.com', 'Transversal 25 #50-10'),
('Filtros y Correas Ltda', '900890123-8', '3088888888', 'info@filtroscorreas.com', 'Diagonal 45 #10-30'),
('Llantas y Rines del Centro', '900901234-9', '3099999999', 'contacto@llantasyrines.com', 'Calle 63 #30-40'),
('Importadora MotorExpress', '901012345-0', '3101010101', 'ventas@motorexpress.com', 'Carrera 15 #100-12'),
('Comercializadora de Autopartes J&R', '901123456-1', '3112020202', 'info@jyrpartes.com', 'Calle 53 #14-25'),
('Tecnologia Automotriz Avanzada', '901234567-2', '3123030303', 'soporte@tecnoauto.com', 'Avenida Caracas #72-50');

INSERT INTO Orden_servicio (fechaIngreso, fechaEntrega, estado, diagnostico, costoManoObra, costoRepuesto, descuento, costoTotal, id_vehiculo, id_cliente, id_tecnico, id_administrador, id_servicio) 
VALUES 
('2026-03-01', '2026-03-01', 'Finalizado', 'Mantenimiento preventivo de 20.000 km y cambio de aceite', 80000.00, 70000.00, 0.00, 150000.00, 1, 1, 1, 1, 1),
('2026-03-02', NULL, 'En Proceso', 'Ruido extrano al frenar en pendientes, desgaste en pastillas', 120000.00, 120000.00, 5.00, 228000.00, 2, 2, 2, 2, 3),
('2026-03-02', NULL, 'Pendiente', 'Cambio de bateria y revision general del sistema electrico', 50000.00, 350000.00, 0.00, 400000.00, 3, 3, 3, 1, 6),
('2026-03-03', '2026-03-03', 'Finalizado', 'Vibracion en el volante al superar los 80 km/h', 90000.00, 440000.00, 10.00, 477000.00, 4, 4, 7, 2, 4),
('2026-03-03', NULL, 'En Proceso', 'Revision por fugas de liquido refrigerante en el radiador', 150000.00, 76000.00, 0.00, 226000.00, 5, 5, 4, 1, 1),
('2026-03-04', NULL, 'Pendiente', 'Cambio de kit de embrague y ajustes de transmision', 250000.00, 450000.00, 0.00, 700000.00, 6, 6, 6, 2, 5),
('2026-03-04', '2026-03-04', 'Finalizado', 'Sustitucion de pastillas y rectificacion de discos de freno', 110000.00, 120000.00, 0.00, 230000.00, 7, 7, 8, 1, 3),
('2026-03-05', NULL, 'En Proceso', 'Cambio de filtros y afinacion de motor por kilometraje', 70000.00, 60000.00, 0.00, 130000.00, 8, 8, 4, 2, 2),
('2026-03-05', NULL, 'Pendiente', 'Vehiculo no enciende en las mananas, fallo en arranque', 60000.00, 90000.00, 0.00, 150000.00, 9, 9, 3, 1, 11),
('2026-03-06', '2026-03-06', 'Finalizado', 'Cambio de las cuatro llantas y alineacion computarizada', 100000.00, 880000.00, 5.00, 931000.00, 10, 10, 7, 2, 4),
('2026-03-06', NULL, 'En Proceso', 'Reemplazo de amortiguadores delanteros gastados', 180000.00, 280000.00, 0.00, 460000.00, 11, 11, 12, 1, 8),
('2026-03-07', NULL, 'Pendiente', 'Instalacion de bujias nuevas y escaneo general de sensores', 75000.00, 90000.00, 0.00, 165000.00, 12, 12, 11, 2, 2);

INSERT INTO Detalle_repuesto (cantidad, precioUnitario, subtotal, id_orden, id_repuesto) 
VALUES 
(1, 120000.00, 120000.00, 1, 1),
(2, 45000.00, 90000.00, 2, 2),
(1, 25000.00, 25000.00, 3, 3),
(1, 350000.00, 350000.00, 4, 4),
(2, 90000.00, 180000.00, 5, 5),
(1, 280000.00, 280000.00, 6, 6),
(1, 450000.00, 450000.00, 7, 7),
(2, 35000.00, 70000.00, 8, 8),
(1, 110000.00, 110000.00, 9, 9),
(4, 220000.00, 880000.00, 10, 10),
(2, 38000.00, 76000.00, 11, 11),
(1, 85000.00, 85000.00, 12, 12);

INSERT INTO Inventario (cantidadDisponibilidad, fechaMovimiento, tipoMovimiento, id_repuesto) 
VALUES 
(25, '2026-03-01', 'Entrada', 1),
(10, '2026-03-02', 'Salida', 2),
(40, '2026-03-02', 'Entrada', 3),
(15, '2026-03-03', 'Ajuste', 4),
(30, '2026-03-03', 'Entrada', 5),
(5, '2026-03-04', 'Salida', 6),
(8, '2026-03-04', 'Entrada', 7),
(35, '2026-03-05', 'Ajuste', 8),
(20, '2026-03-05', 'Salida', 9),
(12, '2026-03-06', 'Entrada', 10),
(45, '2026-03-06', 'Entrada', 11),
(18, '2026-03-07', 'Ajuste', 12);

INSERT INTO Reporte (fecha, contenido, totalManoObra, totalRepuestos, descuento, totalPagar, id_orden) 
VALUES 
('2026-03-01', 'Reporte de cierre de orden 1: Mantenimiento preventivo completado con éxito.', 80000.00, 70000.00, 0.00, 150000.00, 1),
('2026-03-02', 'Reporte parcial de orden 2: En proceso de revisión de frenos.', 120000.00, 120000.00, 5.00, 228000.00, 2),
('2026-03-02', 'Reporte inicial de orden 3: Pendiente por repuesto de batería.', 50000.00, 350000.00, 0.00, 400000.00, 3),
('2026-03-03', 'Reporte de cierre de orden 4: Alineación y balanceo finalizados.', 90000.00, 440000.00, 10.00, 477000.00, 4),
('2026-03-03', 'Reporte parcial de orden 5: Revisión de refrigerante en curso.', 150000.00, 76000.00, 0.00, 226000.00, 5),
('2026-03-04', 'Reporte inicial de orden 6: Esperando autorización para cambio de embrague.', 250000.00, 450000.00, 0.00, 700000.00, 6),
('2026-03-04', 'Reporte de cierre de orden 7: Frenos reparados y probados en pista.', 110000.00, 120000.00, 0.00, 230000.00, 7),
('2026-03-05', 'Reporte parcial de orden 8: Afinación de motor adelantada.', 70000.00, 60000.00, 0.00, 130000.00, 8),
('2026-03-05', 'Reporte inicial de orden 9: Diagnóstico eléctrico en espera.', 60000.00, 90000.00, 0.00, 150000.00, 9),
('2026-03-06', 'Reporte de cierre de orden 10: Cambio de llantas y alineación completado.', 100000.00, 880000.00, 5.00, 931000.00, 10),
('2026-03-06', 'Reporte parcial de orden 11: Desmonte de suspensión delantera.', 180000.00, 280000.00, 0.00, 460000.00, 11),
('2026-03-07', 'Reporte inicial de orden 12: Escaneo de sensores programado.', 75000.00, 90000.00, 0.00, 165000.00, 12);

-- SENTENCIAS UPDATE 

-- Actualizar el teléfono de un cliente
UPDATE Cliente 
SET telefono = '3009998877' 
WHERE id_cliente = 1;

-- Actualizar el estado de una orden de servicio a 'Finalizado' y colocar fecha de entrega
UPDATE Orden_servicio 
SET estado = 'Finalizado', fechaEntrega = '2026-03-02' 
WHERE id_orden = 2;

-- Actualizar el precio de un servicio mecánico específico
UPDATE Servicio_mecanico 
SET precio = 85000.00 
WHERE id_servicio = 1;

-- SENTENCIAS DELETE (Requisito de Eliminación Controlada)

-- Creamos un registro temporal exclusivamente para demostrar la eliminación y luego lo borramos
INSERT INTO Cliente (nombre, apellido, documento, telefono, correo, direccion, contraseña) 
VALUES ('Prueba', 'Eliminar', '99999999', '3000000000', 'prueba.temp@email.com', 'Calle Falsa 123', SHA2('temp', 256));

-- Eliminamos el registro temporal usando DELETE con WHERE
DELETE FROM Cliente 
WHERE documento = '99999999';


-- CONSULTAS WHERE

-- 1. Buscar clientes por nombre
SELECT *
FROM Cliente
WHERE nombre = 'David';

-- 2. Consultar vehículos de una marca
SELECT *
FROM Vehiculo
WHERE marca = 'Chevrolet';

-- 3. Consultar órdenes pendientes
SELECT *
FROM Orden_servicio
WHERE estado = 'Pendiente';

-- 4. Buscar repuestos por precio
SELECT *
FROM Repuesto
WHERE precio > 100000;

-- 5. Consultar técnicos por especialidad
SELECT *
FROM Tecnico
WHERE especialidad = 'Motor y Transmision';


-- CONSULTAS AND

-- 1. Clientes con nombre y apellido específicos
SELECT *
FROM Cliente
WHERE nombre = 'David'
AND apellido = 'Pérez';

-- 2. Vehículos de una marca y año específico
SELECT *
FROM Vehiculo
WHERE marca = 'Chevrolet'
AND `Año` = 2018;

-- 3. Órdenes pendientes con costo superior a 200000
SELECT *
FROM Orden_servicio
WHERE estado = 'Pendiente'
AND costoTotal > 200000;

-- 4. Repuestos con precio superior a 50000 y stock mínimo igual o superior a 5
SELECT *
FROM Repuesto
WHERE precio > 50000
AND stockMinimo >= 5;

-- 5. Servicios mecánicos con precio mínimo y tiempo estimado máximo
SELECT *
FROM Servicio_mecanico
WHERE precio >= 80000
AND tiempoEstimado <= 3;


-- Consultas con join
-- 1. Relación de Vehículos y sus Propietarios (INNER JOIN)
SELECT 
    v.placa, 
    v.marca, 
    v.modelo, 
    CONCAT(c.nombre, ' ', c.apellido) AS propietario, 
    c.telefono 
FROM Vehiculo v
INNER JOIN Cliente c ON v.id_cliente = c.id_cliente;

-- 2. Órdenes de Servicio con Datos del Cliente y del Vehículo (INNER JOIN)
SELECT 
    o.id_orden, 
    o.fechaIngreso, 
    o.estado, 
    CONCAT(c.nombre, ' ', c.apellido) AS cliente, 
    v.placa, 
    v.marca 
FROM Orden_servicio o
INNER JOIN Cliente c ON o.id_cliente = c.id_cliente
INNER JOIN Vehiculo v ON o.id_vehiculo = v.id_vehiculo;

-- 3. Órdenes de Servicio con el Técnico y el Servicio Aplicado (INNER JOIN)
SELECT 
    o.id_orden, 
    o.estado, 
    t.nombre AS tecnico, 
    t.especialidad, 
    s.nombre AS servicio_aplicado, 
    s.precio AS precio_base_servicio 
FROM Orden_servicio o
INNER JOIN Tecnico t ON o.id_tecnico = t.id_tecnico
INNER JOIN Servicio_mecanico s ON o.id_servicio = s.id_servicio;

-- 4. Detalle de Repuestos Utilizados por Orden (INNER JOIN)
SELECT 
    o.id_orden, 
    r.nombre AS repuesto, 
    d.cantidad, 
    d.precioUnitario, 
    d.subtotal 
FROM Detalle_repuesto d
INNER JOIN Orden_servicio o ON d.id_orden = o.id_orden
INNER JOIN Repuesto r ON d.id_repuesto = r.id_repuesto;

-- 5. Historial de Movimientos de Inventario con Nombre del Repuesto
SELECT 
    i.id_inventario, 
    r.nombre AS repuesto, 
    i.tipoMovimiento, 
    i.cantidadDisponibilidad, 
    i.fechaMovimiento 
FROM Inventario i
INNER JOIN Repuesto r ON i.id_repuesto = r.id_repuesto;

-- 6. Reportes de Cierre vinculados a su Orden de Servicio (INNER JOIN)
SELECT 
    rp.id_reporte, 
    rp.fecha AS fecha_reporte, 
    o.id_orden, 
    o.estado AS estado_orden, 
    rp.totalPagar, 
    rp.contenido 
FROM Reporte rp
INNER JOIN Orden_servicio o ON rp.id_orden = o.id_orden;

-- 7. Control Administrativo de las Órdenes (INNER JOIN)
SELECT 
    o.id_orden, 
    a.nombre AS administrador, 
    o.fechaIngreso, 
    o.costoTotal, 
    o.estado 
FROM Orden_servicio o
INNER JOIN Administrador a ON o.id_administrador = a.id_administrador;

-- 8. Vehículos que NO tienen Órdenes de Servicio registradas (Left join)
SELECT 
    CONCAT(c.nombre, ' ', c.apellido) AS cliente, 
    v.placa, 
    v.marca, 
    o.id_orden 
FROM Cliente c
INNER JOIN Vehiculo v ON c.id_cliente = v.id_cliente
LEFT JOIN Orden_servicio o ON v.id_vehiculo = o.id_vehiculo
WHERE o.id_orden IS NULL;

-- 9. Vista Global / Maestra de la Orden de Servicio (INNER JOIN)
SELECT 
    o.id_orden, 
    o.fechaIngreso, 
    CONCAT(c.nombre, ' ', c.apellido) AS cliente, 
    CONCAT(v.marca, ' ', v.modelo, ' (', v.placa, ')') AS vehiculo, 
    t.nombre AS tecnico, 
    a.nombre AS administrador, 
    o.costoTotal 
FROM Orden_servicio o
INNER JOIN Cliente c ON o.id_cliente = c.id_cliente
INNER JOIN Vehiculo v ON o.id_vehiculo = v.id_vehiculo
INNER JOIN Tecnico t ON o.id_tecnico = t.id_tecnico
INNER JOIN Administrador a ON o.id_administrador = a.id_administrador;

-- 10. Consolidado de Costos de Repuestos por Orden (INNER JOIN)
SELECT 
    o.id_orden, 
    CONCAT(c.nombre, ' ', c.apellido) AS cliente, 
    COUNT(d.id_detalle) AS total_items_repuestos, 
    SUM(d.subtotal) AS costo_total_repuestos_calculado 
FROM Orden_servicio o
INNER JOIN Cliente c ON o.id_cliente = c.id_cliente
INNER JOIN Detalle_repuesto d ON o.id_orden = d.id_orden
GROUP BY o.id_orden, c.nombre, c.apellido;

-- 11. Técnicos y el total de órdenes atendidas (Incluyendo técnicos sin órdenes - LEFT JOIN)
SELECT 
    t.id_tecnico,
    t.nombre AS tecnico,
    t.especialidad,
    COUNT(o.id_orden) AS total_ordenes_atendidas
FROM Tecnico t
LEFT JOIN Orden_servicio o ON t.id_tecnico = o.id_tecnico
GROUP BY t.id_tecnico, t.nombre, t.especialidad;

-- 12. Trazabilidad completa: ¿Quién compró qué repuesto? (INNER JOIN de 4 tablas)
SELECT 
    o.id_orden,
    CONCAT(c.nombre, ' ', c.apellido) AS cliente,
    v.placa,
    r.nombre AS repuesto_utilizado,
    d.cantidad,
    d.subtotal
FROM Detalle_repuesto d
INNER JOIN Orden_servicio o ON d.id_orden = o.id_orden
INNER JOIN Cliente c ON o.id_cliente = c.id_cliente
INNER JOIN Vehiculo v ON o.id_vehiculo = v.id_vehiculo
INNER JOIN Repuesto r ON d.id_repuesto = r.id_repuesto;

-- 13. Reportes de caja/servicio vinculados al Administrador responsable (INNER JOIN)
SELECT 
    rep.id_reporte,
    rep.fecha AS fecha_reporte,
    o.id_orden,
    a.nombre AS administrador_responsable,
    rep.totalPagar
FROM Reporte rep
INNER JOIN Orden_servicio o ON rep.id_orden = o.id_orden
INNER JOIN Administrador a ON o.id_administrador = a.id_administrador;

-- 14. Estado actual del Inventario y datos del Repuesto (INNER JOIN)
SELECT 
    r.nombre AS repuesto,
    r.precio AS precio_unitario,
    i.cantidadDisponibilidad,
    i.tipoMovimiento,
    i.fechaMovimiento
FROM Inventario i
INNER JOIN Repuesto r ON i.id_repuesto = r.id_repuesto;

-- 15. Ranking de Servicios Mecánicos más solicitados (LEFT JOIN con Agrupación)
SELECT 
    s.id_servicio,
    s.nombre AS servicio_mecanico,
    s.precio AS precio_base,
    COUNT(o.id_orden) AS veces_solicitado
FROM Servicio_mecanico s
LEFT JOIN Orden_servicio o ON s.id_servicio = o.id_servicio
GROUP BY s.id_servicio, s.nombre, s.precio
ORDER BY veces_solicitado DESC;

-- VISTAS
-- 1. Vista de clientes registrados
CREATE OR REPLACE VIEW vista_clientes AS
SELECT
    id_cliente,
    nombre,
    apellido,
    documento,
    telefono,
    correo,
    direccion
FROM Cliente;

-- 2. Vista de vehículos con sus propietarios
CREATE OR REPLACE VIEW vista_vehiculos_clientes AS
SELECT
    v.id_vehiculo,
    v.placa,
    v.marca,
    v.modelo,
    v.`Año`,
    v.color,
    v.cilindraje,
    CONCAT(c.nombre, ' ', c.apellido) AS propietario
FROM Vehiculo v
INNER JOIN Cliente c ON v.id_cliente = c.id_cliente;

-- 3. Vista de técnicos del taller
CREATE OR REPLACE VIEW vista_tecnicos AS
SELECT
    id_tecnico,
    nombre,
    especialidad,
    telefono,
    correo
FROM Tecnico;

-- 4. Vista de servicios mecánicos disponibles
CREATE OR REPLACE VIEW vista_servicios AS
SELECT
    id_servicio,
    nombre,
    descripcion,
    precio,
    tiempoEstimado
FROM Servicio_mecanico;

-- 5. Vista de repuestos registrados
CREATE OR REPLACE VIEW vista_repuestos AS
SELECT
    id_repuesto,
    nombre,
    descripcion,
    precio,
    stockMinimo
FROM Repuesto;

-- 6. Vista de proveedores
CREATE OR REPLACE VIEW vista_proveedores AS
SELECT
    id_proveedor,
    nombreEmpresa,
    nit,
    telefono,
    correo,
    direccion
FROM Proveedor;

-- 7. Vista de órdenes con información del cliente
CREATE OR REPLACE VIEW vista_ordenes_clientes AS
SELECT
    o.id_orden,
    o.fechaIngreso,
    o.fechaEntrega,
    o.estado,
    CONCAT(c.nombre, ' ', c.apellido) AS cliente,
    o.costoTotal
FROM Orden_servicio o
INNER JOIN Cliente c ON o.id_cliente = c.id_cliente;

-- 8. Vista de órdenes con información del vehículo
CREATE OR REPLACE VIEW vista_ordenes_vehiculos AS
SELECT
    o.id_orden,
    o.fechaIngreso,
    o.estado,
    v.placa,
    v.marca,
    v.modelo,
    o.diagnostico
FROM Orden_servicio o
INNER JOIN Vehiculo v ON o.id_vehiculo = v.id_vehiculo;

-- 9. Vista de órdenes asignadas a técnicos
CREATE OR REPLACE VIEW vista_ordenes_tecnicos AS
SELECT
    o.id_orden,
    t.nombre AS tecnico,
    t.especialidad,
    o.fechaIngreso,
    o.estado,
    o.diagnostico
FROM Orden_servicio o
INNER JOIN Tecnico t ON o.id_tecnico = t.id_tecnico;

-- 10. Vista de órdenes con servicios mecánicos
CREATE OR REPLACE VIEW vista_ordenes_servicios AS
SELECT
    o.id_orden,
    s.nombre AS servicio,
    s.precio AS precio_servicio,
    s.tiempoEstimado,
    o.estado,
    o.costoTotal
FROM Orden_servicio o
INNER JOIN Servicio_mecanico s ON o.id_servicio = s.id_servicio;

-- 11. Vista de detalle de repuestos utilizados
CREATE OR REPLACE VIEW vista_detalle_repuestos AS
SELECT
    d.id_detalle,
    d.id_orden,
    r.nombre AS repuesto,
    d.cantidad,
    d.precioUnitario,
    d.subtotal
FROM Detalle_repuesto d
INNER JOIN Repuesto r ON d.id_repuesto = r.id_repuesto;

-- 12. Vista de movimientos del inventario
CREATE OR REPLACE VIEW vista_inventario AS
SELECT
    i.id_inventario,
    r.nombre AS repuesto,
    i.cantidadDisponibilidad,
    i.fechaMovimiento,
    i.tipoMovimiento
FROM Inventario i
INNER JOIN Repuesto r ON i.id_repuesto = r.id_repuesto;

-- 13. Vista de reportes de servicio
CREATE OR REPLACE VIEW vista_reportes AS
SELECT
    rp.id_reporte,
    rp.fecha,
    rp.contenido,
    rp.totalManoObra,
    rp.totalRepuestos,
    rp.descuento,
    rp.totalPagar,
    rp.id_orden
FROM Reporte rp;

-- 14. Vista de órdenes con administrador responsable
CREATE OR REPLACE VIEW vista_ordenes_administradores AS
SELECT
    o.id_orden,
    a.nombre AS administrador,
    a.correo,
    o.fechaIngreso,
    o.estado,
    o.costoTotal
FROM Orden_servicio o
INNER JOIN Administrador a
    ON o.id_administrador = a.id_administrador;

-- 15. Vista general de las órdenes de servicio
CREATE OR REPLACE VIEW vista_general_ordenes AS
SELECT
    o.id_orden,
    o.fechaIngreso,
    o.fechaEntrega,
    o.estado,
    CONCAT(c.nombre, ' ', c.apellido) AS cliente,
    CONCAT(v.marca, ' ', v.modelo) AS vehiculo,
    v.placa,
    t.nombre AS tecnico,
    a.nombre AS administrador,
    s.nombre AS servicio,
    o.costoManoObra,
    o.costoRepuesto,
    o.descuento,
    o.costoTotal
FROM Orden_servicio o
INNER JOIN Cliente c
    ON o.id_cliente = c.id_cliente
INNER JOIN Vehiculo v
    ON o.id_vehiculo = v.id_vehiculo
INNER JOIN Tecnico t
    ON o.id_tecnico = t.id_tecnico
INNER JOIN Administrador a
    ON o.id_administrador = a.id_administrador
INNER JOIN Servicio_mecanico s
    ON o.id_servicio = s.id_servicio;
    
-- CONSULTA DE VISTAS

SELECT * FROM vista_clientes;

SELECT * FROM vista_vehiculos_clientes;

SELECT * FROM vista_tecnicos;

SELECT * FROM vista_servicios;

SELECT * FROM vista_repuestos;

SELECT * FROM vista_proveedores;

SELECT * FROM vista_ordenes_clientes;

SELECT * FROM vista_ordenes_vehiculos;

SELECT * FROM vista_ordenes_tecnicos;

SELECT * FROM vista_ordenes_servicios;

SELECT * FROM vista_detalle_repuestos;

SELECT * FROM vista_inventario;

SELECT * FROM vista_reportes;

SELECT * FROM vista_ordenes_administradores;

SELECT * FROM vista_general_ordenes;
