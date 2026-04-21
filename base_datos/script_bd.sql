create database `bd_tienda_mascotas`;
use `bd_tienda_mascotas`;

-- tablas sin FK

create table `roles`(
	`id_rol` int not null auto_increment,
    `nombre_rol` varchar(50) not null,
    primary key (`id_rol`)
);

create table `categorias`(
	`id_categoria` int not null auto_increment,
    `nombre_categoria` varchar(50) not null,
    primary key (`id_categoria`)
);

create table `metodos_pago`(
	`id_metodo_pago` int not null auto_increment,
    `nombre_metodo` varchar(50) not null,
    primary key (`id_metodo_pago`)
);

create table `descuentos`(
	`id_descuento` int not null auto_increment,
    `nombre_descuento` varchar (50) not null,
    `descripcion_descuento` varchar (100) default null,
    `tipo_descuento` enum('porcentaje', 'valor_fijo') not null,
    `valor`decimal (10,2) not null,
    `fecha_inicio` date not null,
    `fecha_fin` date not null,
    `estado` enum ('activo', 'inactivo'),
    primary key (`id_descuento`)
);

create table `servicios`(
	`id_servicio` int not null auto_increment,
    `nombre_servicio` varchar(50) not null,
    `descripcion_servicio` varchar(100) default null,
    `precio_servicio` decimal(10,2) not null,
    primary key (`id_servicio`)
);

create table `proveedores`(
	`id_proveedor` int not null auto_increment,
    `nombre_empresa` varchar (50) not null,
    `nombre_contacto` varchar (50) not null,
    `telefono` varchar (20) not null,
    `email` varchar (100) default null,
    `direccion` varchar (45) default null,
    primary key (`id_proveedor`)
);

create table `clientes` (
	`id_cliente` int not null auto_increment,
    `nombre_cliente` varchar (50) not null,
    `apellido_cliente` varchar (50) not null,
    `direccion_cliente` varchar (45) default null,
    `telefono_cliente` varchar (20) default null,
    `email_cliente` varchar (100) default null,
    primary key (`id_cliente`)
);

-- tablas con solo un FK

create table `empleados`(
	`id_empleado` int not null auto_increment,
    `nombre_empleado` varchar (50) not null,
    `apellido_empleado` varchar (50) not null,
    `password_hash` varchar (100) not null,
    `rol` int not null,
    primary key (`id_empleado`),
    key `fk_empleados_roles_id` (`rol`),
	constraint `fk_empleados_roles`
		foreign key (`rol`) references `roles` (`id_rol`)
        on delete no action on update no action
);

create table `productos` (
	`id_producto` int not null auto_increment,
    `nombre_producto` varchar (50) not null,
    `descripcion_producto` varchar (50) not null,
    `precio_compra` decimal (10,2) not null,
    `precio_venta` decimal (10,2) not null,
    `stock` int not null,
    `stock_minimo` int not null,
    `categoria` int not null,
    `fecha_creacion` date not null,
    `estado_producto` enum('activo', 'inactivo'),
    primary key (`id_producto`),
    key `fk_productos_categorias_id` (`categoria`),
    constraint `fk_productos_categorias`
		foreign key (categoria) references `categorias` (`id_categoria`)
        on delete no action on update no action
);

create table `mascotas`(
	`id_mascota` int not null auto_increment,
    `dueno` int not null,
    `nombre_mascota` varchar (50) not null,
    `especie` varchar (50) NOT NULL,
    `raza_mascota` varchar (50) default null,
    `fecha_nacimiento` date default null,
    `peso` decimal (10,2) default null,
    `observaciones` varchar (100) default null,
    primary key (`id_mascota`),
    key `fk_mascotas_cliente_id` (`dueno`),
    constraint `fk_mascotas_cliente`
		foreign key (`dueno`) references `clientes` (`id_cliente`)
        on delete no action on update no action
);

CREATE TABLE `compras` (
    `id_compra`    INT  NOT NULL AUTO_INCREMENT,
    `proveedor`  INT  NOT NULL,
    `fecha_compra`  DATE     NOT NULL,
    `total_compra`  DECIMAL(10,2) NOT NULL,
    `estado_compra` ENUM('en proceso', 'entregado', 'retrasado', 'cancelado') NOT NULL,
    PRIMARY KEY (`id_compra`),
    KEY `fk_compras_proveedor_id` (`proveedor`),
    CONSTRAINT `fk_compras_proveedor`
        FOREIGN KEY (`proveedor`) REFERENCES `proveedores` (`id_proveedor`)
        ON DELETE NO ACTION ON UPDATE NO ACTION
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci
  COMMENT='Registro de compras a proveedores';

-- tablas con dos FK

create table `ventas` (
	`id_venta` int not null auto_increment,
    `comprador` int not null,
    `cajero` int not null,
    `fecha_venta` date not null,
    `total_venta` decimal (10,2) not null,
    primary key (`id_venta`),
    key `fk_ventas_clientes_id` (`comprador`),
    key `fk_ventas_cajero_id` (`cajero`),
    constraint `fk_ventas_clientes`
		foreign key (`comprador`) references `clientes` (`id_cliente`)
        on delete no action on update no action,
	constraint `fk_ventas_empleados`
		foreign key (`cajero`) references `empleados` (`id_empleado`)
        on delete no action on update no action
);

create table `detalles_compras`(
	`id_detalles_compra` int not null auto_increment,
    `encabezado_compra` int not null,
    `producto_comprado` int not null,
    `cantidad` int not null,
    `precio_uni_compra` decimal(10,2) not null,
    `subtotal` decimal(10,2) not null,
    primary key (`id_detalles_compra`),
    key `fk_detallesc_compras_id` (`encabezado_compra`),
    key `fk_detalles_productos_id` (`producto_comprado`),
    constraint `fk_detallesc_compras`
		foreign key (`encabezado_compra`) references `compras` (`id_compra`)
		on delete no action on update no action,
    constraint `fk_detalles_productos`
		foreign key (`producto_comprado`) references `productos` (`id_producto`)
		on delete no action on update no action
);

create table `pago_ventas` (
	`id_pago` int not null auto_increment,
    `referencia_venta` int not null,
    `metodo_pago` int not null,
    `monto_pagado` decimal (10, 2) not null,
    primary key (`id_pago`),
    key `fk_pagosv_ventas_id` (`referencia_venta`),
    key `fk_pagosv_metodosp_id` (`metodo_pago`),
    constraint `fk_pagosv_ventas`
		foreign key (`referencia_venta`) references `ventas` (`id_venta`)
        on delete no action on update no action,
    constraint `fk_pagosv_metodosp`
		foreign key (`metodo_pago`) references `metodos_pago` (`id_metodo_pago`)
        on delete no action on update no action
);

-- talbas con cuatro FK

CREATE TABLE `detalles_venta` (
    `id_detalles_venta` INT NOT NULL AUTO_INCREMENT,
    `encabezado_venta` INT NOT NULL,
    `producto` INT DEFAULT NULL,
    `servicio` INT DEFAULT NULL,
    `descuento` INT DEFAULT NULL,
    `cantidad` INT NOT NULL,
    `precio_uni_venta` DECIMAL(10,2) NOT NULL,
    `subtotal` DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (`id_detalles_venta`),
    KEY `fk_detallesv_venta_id`     (`encabezado_venta`),
    KEY `fk_detallesv_producto_id`  (`producto`),
    KEY `fk_detallesv_servicio_id`  (`servicio`),
    KEY `fk_detallesv_descuento_id` (`descuento`),
    CONSTRAINT `fk_detallesv_venta`
        FOREIGN KEY (`encabezado_venta`) REFERENCES `ventas` (`id_venta`)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT `fk_detallesv_producto`
        FOREIGN KEY (`producto`) REFERENCES `productos` (`id_producto`)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT `fk_detallesv_servicio`
        FOREIGN KEY (`servicio`) REFERENCES `servicios` (`id_servicio`)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT `fk_detallesv_descuento`
        FOREIGN KEY (`descuento`) REFERENCES `descuentos` (`id_descuento`)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);

CREATE TABLE `citas` (
    `id_citas`        INT  NOT NULL AUTO_INCREMENT,
    `servicio_cita`     INT  NOT NULL,
    `especialista`     INT  NOT NULL,
    `mascota_cita`      INT  NOT NULL,
    `comprobante`        INT  DEFAULT NULL COMMENT 'NULL hasta que la cita sea atendida y cobrada',
    `fecha_cita`      DATETIME NOT NULL,
    `estado_cita`     ENUM('pendiente', 'atendido', 'cancelado') NOT NULL DEFAULT 'pendiente',
    PRIMARY KEY (`id_citas`),
    KEY `fk_citas_servicios_id` (`servicio_cita`),
    KEY `fk_citas_empleados_id` (`especialista`),
    KEY `fk_citas_mascotas_id`  (`mascota_cita`),
    KEY `fk_citas_ventas_id`    (`comprobante`),
    CONSTRAINT `fk_citas_servicios`
        FOREIGN KEY (`servicio_cita`) REFERENCES `servicios` (`id_servicio`)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT `fk_citas_empleados`
        FOREIGN KEY (`especialista`) REFERENCES `empleados` (`id_empleado`)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT `fk_citas_mascotas`
        FOREIGN KEY (`mascota_cita`) REFERENCES `mascotas` (`id_mascota`)
        ON DELETE NO ACTION ON UPDATE NO ACTION,
    CONSTRAINT `fk_citas_ventas`
        FOREIGN KEY (`comprobante`) REFERENCES `ventas` (`id_venta`)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);