-- RetailPro | Pre-entrega 5 | Cruzando tablas para enriquecer el análisis
-- Juan Cruz Pizarro | Coderhouse, Data Analytics | Microsoft SQL Server
-- Requiere las cuatro tablas de M3. Si ya existen, ejecutar solo este archivo.
-- Los hallazgos corresponden a las ventas de ejemplo de marzo de 2024.

USE [Ventas_Tech_DB];
GO

-- Consulta 1: Detalle de ventas para Power BI (INNER JOIN)
-- Propósito: ver qué compró cada cliente y analizar la facturación por ciudad y categoría.
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre AS nombre_cliente,
    c.ciudad AS ciudad_cliente,
    p.id_producto,
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM dbo.ventas AS v
INNER JOIN dbo.clientes AS c ON c.id_cliente = v.id_cliente
INNER JOIN dbo.productos AS p ON p.id_producto = v.id_producto
INNER JOIN dbo.categorias AS cat ON cat.id_categoria = p.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: Computación aportó 4.950,00 de los 6.444,00 facturados en las 10 ventas.
-- Las laptops y los monitores concentraron el 76,82 % de la facturación.


-- Preparación de los casos sin ventas solicitados en M5.
-- Cada alta se comprueba por separado para poder volver a ejecutar el archivo.
INSERT INTO dbo.clientes (id_cliente, nombre, email, ciudad, fecha_registro)
SELECT 6, N'Julián Ortiz', 'julian@mail.com', 'Salta', '2024-03-20'
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.clientes WHERE id_cliente = 6 OR email = 'julian@mail.com'
);

INSERT INTO dbo.clientes (id_cliente, nombre, email, ciudad, fecha_registro)
SELECT 7, N'Sofía Paz', 'sofia@mail.com', N'Neuquén', '2024-03-22'
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.clientes WHERE id_cliente = 7 OR email = 'sofia@mail.com'
);

INSERT INTO dbo.productos (id_producto, nombre_producto, id_categoria, precio, stock, activo)
SELECT 7, 'Webcam HD', 2, 65.00, 25, 1
WHERE NOT EXISTS (
    SELECT 1 FROM dbo.productos WHERE id_producto = 7
);


-- Consulta 2: Clientes sin compras (LEFT JOIN)
-- Propósito: identificar a quiénes puede contactar CRM para incentivar la primera compra.
SELECT
    c.nombre AS nombre_cliente,
    c.email,
    c.fecha_registro
FROM dbo.clientes AS c
LEFT JOIN dbo.ventas AS v ON v.id_cliente = c.id_cliente
WHERE v.id_venta IS NULL
ORDER BY c.fecha_registro, c.id_cliente;
-- Hallazgo: 2 de los 7 clientes, Julián Ortiz y Sofía Paz, aún no tienen compras registradas.
-- Ambos se registraron después de la última venta del 15/03. CRM puede enviarles una bienvenida.


-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: detectar artículos del catálogo cuya oferta conviene revisar antes de reponerlos.
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM dbo.productos AS p
LEFT JOIN dbo.categorias AS cat ON cat.id_categoria = p.id_categoria
LEFT JOIN dbo.ventas AS v ON v.id_producto = p.id_producto
WHERE v.id_venta IS NULL
ORDER BY p.nombre_producto, p.id_producto;
-- Hallazgo: 1 de los 7 productos no registró ventas, la Webcam HD de Accesorios (65,00).
-- El equipo de Producto puede revisar su visibilidad en el catálogo antes de reponerla.


-- Consulta 4: Facturación por período (UNION ALL)
-- Propósito: comparar dos períodos con cinco ventas cada uno sin perder operaciones repetidas.
-- La columna canal identifica el período de origen. El corte es el 11/03/2024.
SELECT
    canal,
    SUM(total) AS total_canal
FROM (
    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Hasta el 10/03/2024' AS canal
    FROM dbo.ventas
    WHERE fecha_venta < '2024-03-11'

    UNION ALL

    SELECT
        fecha_venta,
        cantidad * precio_unitario AS total,
        'Desde el 11/03/2024' AS canal
    FROM dbo.ventas
    WHERE fecha_venta >= '2024-03-11'
) AS consolidado
GROUP BY canal
ORDER BY MIN(fecha_venta);
-- Hallazgo: hasta el 10/03 se facturaron 3.620,00 y desde el 11/03, 2.824,00.
-- Con cinco ventas por período, el ticket promedio bajó de 724,00 a 564,80.
