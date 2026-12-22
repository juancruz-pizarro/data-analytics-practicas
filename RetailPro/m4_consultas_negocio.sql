-- RetailPro | Pre-entrega 4 | Extrayendo métricas clave con SQL
-- Juan Cruz Pizarro | Coderhouse, Data Analytics
-- Motor: Microsoft SQL Server. Datos de práctica del módulo 3.

USE [Ventas_Tech_DB];
GO

-- 1. Resumen ejecutivo mensual
-- En esta base cada fila representa un pedido. El ticket es el importe
-- promedio por pedido, considerando todas las unidades de cada venta.
SELECT
    MONTH(fecha_venta) AS mes,
    SUM(cantidad * precio_unitario) AS total_facturado,
    COUNT(*) AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(18, 2)) AS ticket_promedio
FROM dbo.ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;

-- 2. Los cinco productos que más facturaron
-- En caso de empate, se muestra primero el ID menor.
SELECT TOP 5
    id_producto,
    SUM(cantidad) AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM dbo.ventas
GROUP BY id_producto
ORDER BY total_facturado DESC, id_producto ASC;

-- 3. Clientes recurrentes
-- Se cuentan los pedidos de cada cliente antes de aplicar el filtro.
SELECT
    id_cliente,
    COUNT(*) AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM dbo.ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC, id_cliente ASC;

-- 4. Facturación de cada producto frente al promedio
-- Primero se obtiene un total por producto. Así, cada producto tiene
-- el mismo peso en el promedio, aunque aparezca en varios pedidos.
WITH facturacion_por_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM dbo.ventas
    GROUP BY id_producto
),
comparacion AS (
    SELECT
        id_producto,
        total_facturado,
        (SELECT AVG(total_facturado) FROM facturacion_por_producto) AS promedio
    FROM facturacion_por_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > promedio THEN 'Por encima'
        WHEN total_facturado < promedio THEN 'Por debajo'
        ELSE 'En el promedio'
    END AS posicion_respecto_al_promedio
FROM comparacion
ORDER BY total_facturado DESC, id_producto ASC;

-- Hallazgos de marzo de 2024
-- 1. Los 10 pedidos sumaron 6.444,00 de facturación, con un ticket promedio de 644,40.
-- 2. Los 5 clientes hicieron 2 pedidos cada uno. El cliente 1 lideró el gasto con 2.640,00.
-- 3. Solo los productos 1 y 3 superaron el promedio de 1.074,00 por producto.
--    Juntos generaron 4.950,00, el 76,82 % de la facturación del mes.
