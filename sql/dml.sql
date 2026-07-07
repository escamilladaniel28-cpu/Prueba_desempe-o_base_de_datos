USE bd_milton_escamilla_esthercita;


START TRANSACTION;

INSERT INTO eco_clients (client_name) VALUES ('NovaFresh');
SET @new_client_id = LAST_INSERT_ID();

INSERT INTO eco_orders (order_id, client_id, center_id, city_id, order_date)
VALUES ('O1021', @new_client_id, 1, 1, CURDATE());

INSERT INTO eco_order_details (order_id, product_id, quantity, unit_price)
VALUES ('O1021', 1, 8, 2.50);

COMMIT;

UPDATE eco_distribution_centers
SET center_name = 'North Distribution Center - Zone A'
WHERE center_id = 1;


DELETE FROM eco_products
WHERE product_id = (
    SELECT product_id FROM (
        SELECT p.product_id
        FROM eco_products p
        LEFT JOIN eco_order_details d ON d.product_id = p.product_id
        WHERE d.detail_id IS NULL
        LIMIT 1
    ) AS t
);


