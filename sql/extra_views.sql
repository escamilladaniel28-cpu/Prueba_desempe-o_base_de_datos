USE bd_milton_escamilla_esthercita;


-- VIEW 1: Sales by City and Client

CREATE OR REPLACE VIEW eco_vw_sales_by_city_client AS
SELECT
    ci.city_name,
    cl.client_name,
    COUNT(DISTINCT o.order_id)              AS total_orders,
    SUM(d.quantity)                         AS total_units,
    ROUND(SUM(d.quantity * d.unit_price), 2) AS total_revenue -- Formato monetario seguro
FROM eco_orders o
JOIN eco_clients cl ON cl.client_id = o.client_id
JOIN eco_cities   ci ON ci.city_id   = o.city_id
JOIN eco_order_details d ON d.order_id = o.order_id
GROUP BY ci.city_id, ci.city_name, cl.client_id, cl.client_name -- Agrupación robusta por IDs
ORDER BY total_revenue DESC;



-- VIEW 2: Product performance — units sold, revenue, and remaining stock


CREATE OR REPLACE VIEW eco_vw_product_performance AS
SELECT
    p.product_name,
    cat.category_name,
    COALESCE(SUM(d.quantity), 0) AS units_sold,
    ROUND(COALESCE(SUM(d.quantity * d.unit_price), 0), 2) AS revenue,
    -- Subconsulta segura para traer el stock real sin duplicarlo por las ventas
    COALESCE((
        SELECT SUM(i.stock) 
        FROM eco_inventory i 
        WHERE i.product_id = p.product_id
    ), 0) AS total_stock_remaining
FROM eco_products p
JOIN eco_categories cat ON cat.category_id = p.category_id
LEFT JOIN eco_order_details d ON d.product_id = p.product_id
GROUP BY p.product_id, p.product_name, cat.category_name
ORDER BY revenue DESC;



-- STORED PROCEDURE: eco_get_clients(p_client_id)

DROP PROCEDURE IF EXISTS eco_get_clients;

DELIMITER $$

CREATE PROCEDURE eco_get_clients(IN p_client_id INT)
BEGIN
    IF p_client_id IS NULL THEN
        SELECT client_id, client_name
        FROM eco_clients
        ORDER BY client_id;
    ELSE
        SELECT client_id, client_name
        FROM eco_clients
        WHERE client_id = p_client_id;
    END IF;
END$$

DELIMITER ;
