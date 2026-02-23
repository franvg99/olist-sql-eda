# Esquema de Base de Datos

## Tablas RAW

Tablas originales cargadas desde el dataset de Kaggle sin modificaciones.
```mermaid
erDiagram
    orders {
        STRING order_id PK
        STRING customer_id FK
        STRING order_status
        TIMESTAMP order_purchase_timestamp
        TIMESTAMP order_approved_at
        TIMESTAMP order_delivered_carrier_date
        TIMESTAMP order_delivered_customer_date
        TIMESTAMP order_estimated_delivery_date
    }

    order_items {
        STRING order_id FK
        INTEGER order_item_id
        STRING product_id
        STRING seller_id
        TIMESTAMP shipping_limit_date
        FLOAT price
        FLOAT freight_value
    }

    customers {
        STRING customer_id PK
        STRING customer_unique_id
        INTEGER customer_zip_code_prefix
        STRING customer_city
        STRING customer_state
    }

    reviews {
        STRING review_id PK
        STRING order_id FK
        INTEGER review_score
        STRING review_comment_title
        STRING review_comment_message
        TIMESTAMP review_creation_date
        TIMESTAMP review_answer_timestamp
    }

    orders ||--o{ order_items : "contiene"
    orders ||--|| customers : "pertenece a"
    orders ||--o| reviews : "tiene"
```

## Tablas CLEAN

Tablas generadas en la Fase 2 de limpieza. Son la base de todos los análisis.

| Tabla | Origen | Transformaciones |
|---|---|---|
| `orders_clean` | `orders` | COALESCE en fechas, columna `dias_hasta_entrega` |
| `reviews_clean` | `reviews` | NULLs → 'Sin comentario', texto normalizado |
| `customers_clean` | `customers` | INITCAP en ciudades, UPPER en estados |

## Relaciones Clave

- `orders.order_id` → `order_items.order_id` (1 a muchos)
- `orders.customer_id` → `customers.customer_id` (1 a 1)
- `orders.order_id` → `reviews.order_id` (1 a 0 o 1)