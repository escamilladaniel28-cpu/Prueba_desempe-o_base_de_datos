
USE bd_milton_escamilla_esthercita;

-- Consulta 1: Inventario disponible por producto
-- "Como jefe de abastecimiento necesito conocer las existencias
--  actuales para planificar nuevas compras."

SELECT
    p.product_name,
    dc.center_name,
    i.stock
FROM eco_inventory i
JOIN eco_products p ON p.product_id = i.product_id
JOIN eco_distribution_centers dc ON dc.center_id = i.center_id
ORDER BY p.product_name, dc.center_name;

-- Consulta 2: Historial de pedidos por ciudad
-- "Como director comercial necesito conocer qué ciudades generan
--  mayor volumen de pedidos."

SELECT
    c.city_name,
    COUNT(o.order_id) AS total_orders
FROM eco_orders o
JOIN eco_cities c ON c.city_id = o.city_id
GROUP BY c.city_name
ORDER BY total_orders DESC;



-- Consulta 3: Total vendido por categoría
-- "Como gerente financiero necesito identificar qué categorías
--  generan mayores ingresos."

SELECT
    cat.category_name,
    SUM(d.quantity * d.unit_price) AS total_revenue
FROM eco_order_details d
JOIN eco_products p   ON p.product_id = d.product_id
JOIN eco_categories cat ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY total_revenue DESC;



-- Consulta 4: Productos con menor inventario
-- "Como coordinador logístico necesito conocer los productos
--  próximos a agotarse."

SELECT
    p.product_name,
    dc.center_name,
    i.stock
FROM eco_inventory i
JOIN eco_products p ON p.product_id = i.product_id
JOIN eco_distribution_centers dc ON dc.center_id = i.center_id
ORDER BY i.stock ASC
LIMIT 5;

-- Consulta 5: Clientes con mayor número de pedidos
-- "Como director comercial necesito identificar los clientes
--  más activos."


SELECT
    cl.client_name,
    COUNT(o.order_id) AS total_orders
FROM eco_orders o
JOIN eco_clients cl ON cl.client_id = o.client_id
GROUP BY cl.client_name
ORDER BY total_orders DESC;



-- Consulta 6: Valor económico del inventario por centro de distribución
-- "Como gerente general necesito conocer el valor del inventario
--  almacenado en cada centro logístico."

SELECT
    dc.center_name,
    SUM(i.stock * p.unit_price) AS inventory_value
FROM eco_inventory i
JOIN eco_products p ON p.product_id = i.product_id
JOIN eco_distribution_centers dc ON dc.center_id = i.center_id
GROUP BY dc.center_name
ORDER BY inventory_value DESC;
