-- Motor utilizado: Microsoft SQL Server 2016 o posterior (Transact-SQL / SSMS).
-- Coderhouse - Data Analytics - Modulo 3.
-- Checkpoint: Script SQL de Ingenieria de Datos - TechStore.
-- Ejecutar el archivo completo en una instancia de practica.
-- Al repetirlo, se reconstruyen las cuatro tablas y se restauran los 25
-- registros de ejemplo de la consigna. Los datos agregados despues se eliminan.

-- Preparacion: crear la base solo si todavia no existe.
USE master;
GO

IF DB_ID(N'Ventas_Tech_DB') IS NULL
BEGIN
    EXEC(N'CREATE DATABASE [Ventas_Tech_DB];');
END;
GO

-- =============================================================
-- SECCION 1: DROP
-- Primero se eliminan las tablas que dependen de otras tablas.
-- =============================================================
USE [Ventas_Tech_DB];

DROP TABLE IF EXISTS dbo.ventas;
DROP TABLE IF EXISTS dbo.productos;
DROP TABLE IF EXISTS dbo.clientes;
DROP TABLE IF EXISTS dbo.categorias;
GO

-- =============================================================
-- SECCION 2: CREATE
-- Primero se crean categorias y clientes; despues productos y ventas.
-- GO separa DROP y CREATE en lotes distintos para SSMS.
-- =============================================================
USE [Ventas_Tech_DB];

-- Dependencia funcional:
-- id_categoria -> nombre_categoria, descripcion.
CREATE TABLE dbo.categorias
(
    id_categoria     INT          NOT NULL,
    nombre_categoria VARCHAR(50)  NOT NULL,
    descripcion      VARCHAR(200) NULL,
    CONSTRAINT PK_categorias PRIMARY KEY (id_categoria)
);

-- Dependencia funcional:
-- id_cliente -> nombre, email, ciudad, fecha_registro.
CREATE TABLE dbo.clientes
(
    id_cliente     INT          NOT NULL,
    nombre         VARCHAR(100) NOT NULL,
    email          VARCHAR(100) NULL,
    ciudad         VARCHAR(50)  NULL,
    fecha_registro DATE         NOT NULL,
    CONSTRAINT PK_clientes PRIMARY KEY (id_cliente),
    CONSTRAINT UQ_clientes_email UNIQUE (email)
);

-- Dependencia funcional:
-- id_producto -> nombre_producto, id_categoria, precio, stock, activo.
CREATE TABLE dbo.productos
(
    id_producto     INT           NOT NULL,
    nombre_producto VARCHAR(100)  NOT NULL,
    id_categoria    INT           NULL,
    precio          DECIMAL(10,2) NOT NULL,
    stock           INT           NULL CONSTRAINT DF_productos_stock DEFAULT (0),
    activo          BIT           NULL CONSTRAINT DF_productos_activo DEFAULT (1),
    CONSTRAINT PK_productos PRIMARY KEY (id_producto),
    CONSTRAINT FK_productos_categorias FOREIGN KEY (id_categoria)
        REFERENCES dbo.categorias (id_categoria)
);

-- Dependencia funcional:
-- id_venta -> id_cliente, id_producto, cantidad, precio_unitario, fecha_venta.
-- precio_unitario conserva el precio de la operacion, aunque luego cambie
-- el precio del catalogo almacenado en productos.precio.
CREATE TABLE dbo.ventas
(
    id_venta        INT           NOT NULL,
    id_cliente      INT           NULL,
    id_producto     INT           NULL,
    cantidad        INT           NOT NULL,
    precio_unitario DECIMAL(10,2) NOT NULL,
    fecha_venta     DATE          NOT NULL,
    CONSTRAINT PK_ventas PRIMARY KEY (id_venta),
    CONSTRAINT FK_ventas_clientes FOREIGN KEY (id_cliente)
        REFERENCES dbo.clientes (id_cliente),
    CONSTRAINT FK_ventas_productos FOREIGN KEY (id_producto)
        REFERENCES dbo.productos (id_producto)
);
GO

-- =============================================================
-- SECCION 3: INSERT
-- Datos de la consigna: 4 + 5 + 6 + 10 = 25 registros.
-- Las columnas se indican expresamente en cada INSERT.
-- =============================================================
USE [Ventas_Tech_DB];

INSERT INTO dbo.categorias (id_categoria, nombre_categoria, descripcion) VALUES
    (1, 'Computación',    'Laptops, PCs y monitores'),
    (2, 'Accesorios',     'Periféricos y complementos'),
    (3, 'Audio',          'Auriculares y parlantes'),
    (4, 'Almacenamiento', 'Discos y memorias');

INSERT INTO dbo.clientes (id_cliente, nombre, email, ciudad, fecha_registro) VALUES
    (1, 'María López',  'maria@mail.com',  'Buenos Aires', '2024-01-05'),
    (2, 'Carlos Ruiz',  'carlos@mail.com', 'Córdoba',      '2024-01-10'),
    (3, 'Ana Gómez',    'ana@mail.com',    'Rosario',      '2024-02-01'),
    (4, 'Pedro Sanz',   'pedro@mail.com',  'Mendoza',      '2024-02-15'),
    (5, 'Laura Torres', 'laura@mail.com',  'Tucumán',      '2024-03-01');

INSERT INTO dbo.productos (id_producto, nombre_producto, id_categoria, precio, stock, activo) VALUES
    (1, 'Laptop Pro 15',      1, 1200.00, 15, 1),
    (2, 'Mouse Inalámbrico',  2,   28.00, 80, 1),
    (3, 'Monitor 4K 27',      1,  450.00, 12, 1),
    (4, 'Auriculares BT Pro', 3,  120.00, 35, 1),
    (5, 'SSD Externo 1TB',    4,  130.00, 18, 1),
    (6, 'Teclado Mecánico',   2,   95.00, 40, 1);

INSERT INTO dbo.ventas (id_venta, id_cliente, id_producto, cantidad, precio_unitario, fecha_venta) VALUES
    ( 1, 1, 1, 2, 1200.00, '2024-03-05'),
    ( 2, 2, 2, 5,   28.00, '2024-03-06'),
    ( 3, 3, 3, 1,  450.00, '2024-03-07'),
    ( 4, 1, 4, 2,  120.00, '2024-03-08'),
    ( 5, 4, 5, 3,  130.00, '2024-03-10'),
    ( 6, 2, 6, 4,   95.00, '2024-03-11'),
    ( 7, 5, 1, 1, 1200.00, '2024-03-12'),
    ( 8, 3, 2, 8,   28.00, '2024-03-13'),
    ( 9, 4, 4, 1,  120.00, '2024-03-14'),
    (10, 5, 3, 2,  450.00, '2024-03-15');
GO

-- =============================================================
-- SECCION 4: VALIDACION
-- Los resultados esperados son 4, 5, 6 y 10 filas.
-- =============================================================
USE [Ventas_Tech_DB];

SELECT * FROM dbo.categorias;  -- Esperado: 4 filas.
SELECT * FROM dbo.clientes;    -- Esperado: 5 filas.
SELECT * FROM dbo.productos;   -- Esperado: 6 filas.
SELECT * FROM dbo.ventas;      -- Esperado: 10 filas.
GO
