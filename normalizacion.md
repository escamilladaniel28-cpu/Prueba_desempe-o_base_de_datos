# Proceso de Normalización — EcoMarket Riwi S.A.S.

## 1. Estado inicial

El archivo `Dataset_EcoMarketRiwi_Jornada_Tarde.xlsx` contiene una única tabla plana
con 20 filas y 10 columnas:

```
ClientName | City | Product | Category | DistributionCenter | OrderID | OrderDate | Quantity | UnitPrice | Stock
```

Cada fila mezcla información de cinco entidades distintas del negocio (cliente,
ciudad, producto, categoría, centro de distribución) junto con los datos propios
de un pedido (cantidad, precio, fecha) y del inventario (stock).

## 2. Problemas encontrados

| Problema | Ejemplo detectado |
|---|---|
| Clientes duplicados con distinta escritura | `SuperMax` / `super max` / `SuperMax ` |
| Ciudades inconsistentes (tildes, mayúsculas, abreviaturas) | `Bogotá` / `Bogota`, `Bucaramanga` / `B/manga` |
| Categorías en singular/plural sin estandarizar | `Fruits` / `Fruit`, `Meat` / `Meats` |
| Centros de distribución con nombres invertidos | `Center North` / `North Center` |
| Productos con nombres diferentes para el mismo ítem | `Apple Gala` / `Gala Apple`, `Eggs x12` / `Dozen Eggs` |
| Repetición de `UnitPrice` en cada fila que contiene el mismo producto | `Apple Gala` siempre a 2.5 |
| Repetición de `Category` ligada al producto, no al pedido | Cada vez que aparece `Banana`, `Category` es la misma |
| Un mismo cliente (`SuperMax`) genera pedidos desde dos ciudades distintas | Filas O1001 (Bogotá) y O1007 (Barranquilla) |

Este último punto fue clave para una decisión de diseño: la ciudad **no** es un
atributo estable del cliente (un cliente puede tener sucursales / despachos en
más de una ciudad), así que la ciudad se modela a nivel de **pedido**
(ciudad de entrega), no de cliente.

## 3. Primera Forma Normal (1FN)

- Todos los valores de la tabla original ya son atómicos (no hay listas ni
  valores compuestos en una misma celda), así que el requisito de atomicidad
  se cumple.
- Se estandarizaron los valores de texto (trim de espacios, normalización de
  tildes y mayúsculas) para que representen realmente el mismo dato atómico
  (ej. `"Bogota"` y `"Bogotá"` deben ser el mismo valor atómico de ciudad).
- Se asignó una clave primaria explícita: `OrderID` ya existía como
  identificador natural del pedido, pero no había clave para cliente,
  producto, categoría, ciudad ni centro — se crearon identificadores
  sustitutos (`*_id`) para cada uno.

## 4. Segunda Forma Normal (2FN)

La tabla original tiene una clave compuesta implícita (`OrderID` + `Product`,
ya que cada fila es en realidad una línea de pedido). Se detectaron
dependencias parciales:

- `UnitPrice` depende únicamente de `Product`, no de la combinación
  (`OrderID`, `Product`) → **dependencia parcial**. Se comprobó en los datos
  que el precio de cada producto es constante en todas sus apariciones
  (ej. `Rice` siempre a 2.0), confirmando que es un atributo del producto,
  no del pedido.
- `Category` depende únicamente de `Product`, no del pedido →
  **dependencia parcial**. Se movió a la tabla de productos.
- `ClientName` y `City` no dependían de forma parcial del `Product`, pero sí
  se repetían en cada línea del mismo pedido → se separaron en sus propias
  entidades (`eco_clients`, `eco_cities`).

**Acción tomada:** se crearon las tablas `eco_products` (con `unit_price` y
`category_id`), `eco_categories`, `eco_clients` y `eco_cities`, eliminando
toda dependencia parcial de la clave.

## 5. Tercera Forma Normal (3FN)

Se revisaron dependencias transitivas (atributo no clave que depende de otro
atributo no clave):

- `Category` dependía transitivamente de `Product` a través de la fila
  original (`OrderID → Product → Category`). Al mover `Category` a
  `eco_products` y crear `eco_categories` como tabla independiente,
  `category_id` pasa a ser una FK directa y `category_name` solo depende de
  `category_id` (su propia PK) → sin transitividad.
- `DistributionCenter` no dependía de otro atributo no clave, se modeló como
  entidad independiente (`eco_distribution_centers`) referenciada tanto por
  `eco_orders` como por `eco_inventory`.
- `Stock` es un valor que cambia con cada pedido para la misma combinación
  producto/centro (ej. `Apple Gala` en `North Center` pasa de 100 a 95 entre
  dos pedidos consecutivos). No es un atributo fijo del producto ni del
  centro por separado, sino del **par (producto, centro)** en un momento
  dado. Se modeló en una tabla independiente `eco_inventory` con
  `UNIQUE(product_id, center_id)`, representando el nivel de inventario
  *actual*; el histórico de pedidos (`eco_order_details`) preserva el detalle
  transaccional.

**Resultado:** ninguna tabla final tiene dependencias parciales ni
transitivas; todo atributo no clave depende exclusivamente de la clave
primaria completa de su tabla.

## 6. Modelo normalizado final (3FN)

| Tabla | Clave primaria | Claves foráneas |
|---|---|---|
| `eco_cities` | `city_id` | — |
| `eco_clients` | `client_id` | — |
| `eco_categories` | `category_id` | — |
| `eco_distribution_centers` | `center_id` | — |
| `eco_products` | `product_id` | `category_id` → `eco_categories` |
| `eco_orders` | `order_id` | `client_id`, `center_id`, `city_id` |
| `eco_order_details` | `detail_id` | `order_id`, `product_id` |
| `eco_inventory` | `inventory_id` | `product_id`, `center_id` |

Ver el diagrama entidad-relación completo en `er_diagram.png`

