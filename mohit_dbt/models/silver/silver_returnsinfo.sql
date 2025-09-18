WITH returns_cte AS (
    SELECT 
        sales_id,
        store_sk,
        product_sk,
        return_reason,
        refund_amount
    FROM {{ ref("bronze_returns") }}
),
products AS (
    SELECT 
        product_sk,
        category
    FROM {{ ref("bronze_dim_product") }}
),
store AS (
    SELECT
        store_sk,
        store_name
    FROM {{ ref("bronze_dim_store") }}
),

joined_query AS (
SELECT 
    r.sales_id,
    r.return_reason,
    r.refund_amount,
    p.category,
    s.store_name
FROM returns_cte AS r
JOIN products AS p 
    ON r.product_sk = p.product_sk
JOIN store AS s
    ON r.store_sk = s.store_sk
)

SELECT 
    category,
    return_reason,
    sum(refund_amount) as total_refund_amount
FROM
    joined_query
GROUP BY
    category,
    return_reason
ORDER BY
    total_refund_amount DESC;

