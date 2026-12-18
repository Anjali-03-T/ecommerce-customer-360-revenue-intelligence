-- RFM ANALYSIS: CUSTOMER-LEVEL METRICS

WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,

        MAX(o.order_purchase_timestamp) AS last_purchase_date,

        COUNT(DISTINCT o.order_id) AS frequency,

        ROUND(SUM(oi.price)::NUMERIC, 2) AS monetary

    FROM customers c

    JOIN orders o
        ON c.customer_id = o.customer_id

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id
)

SELECT
    customer_unique_id,

    last_purchase_date,

    frequency,

    monetary,

    DATE '2018-10-18' - last_purchase_date::DATE AS recency_days

FROM customer_rfm

ORDER BY monetary DESC

LIMIT 20;


-- ADVANCED ANALYSIS 2: RFM CUSTOMER SCORING

WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

rfm_scores AS (
    SELECT
        customer_unique_id,
        DATE '2018-10-18' - last_purchase_date::DATE AS recency_days,
        frequency,
        ROUND(monetary::NUMERIC, 2) AS monetary,

        NTILE(5) OVER (
            ORDER BY last_purchase_date ASC
        ) AS r_score,

        NTILE(5) OVER (
            ORDER BY frequency ASC
        ) AS f_score,

        NTILE(5) OVER (
            ORDER BY monetary ASC
        ) AS m_score

    FROM customer_rfm
)

SELECT
    customer_unique_id,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) AS rfm_total_score

FROM rfm_scores
ORDER BY rfm_total_score DESC
LIMIT 20;

-- ADVANCED ANALYSIS 3: CUSTOMER SEGMENTATION

WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

rfm_percentiles AS (
    SELECT
        *,
        PERCENT_RANK() OVER (
            ORDER BY last_purchase_date DESC
        ) AS r_percentile,
        PERCENT_RANK() OVER (
            ORDER BY frequency ASC
        ) AS f_percentile,
        PERCENT_RANK() OVER (
            ORDER BY monetary ASC
        ) AS m_percentile
    FROM customer_rfm
),

rfm_scores AS (
    SELECT
        customer_unique_id,
        DATE '2018-10-18' - last_purchase_date::DATE AS recency_days,
        frequency,
        ROUND(monetary::NUMERIC, 2) AS monetary,

        CASE
            WHEN r_percentile <= 0.20 THEN 5
            WHEN r_percentile <= 0.40 THEN 4
            WHEN r_percentile <= 0.60 THEN 3
            WHEN r_percentile <= 0.80 THEN 2
            ELSE 1
        END AS r_score,

        CASE
            WHEN f_percentile <= 0.20 THEN 1
            WHEN f_percentile <= 0.40 THEN 2
            WHEN f_percentile <= 0.60 THEN 3
            WHEN f_percentile <= 0.80 THEN 4
            ELSE 5
        END AS f_score,

        CASE
            WHEN m_percentile <= 0.20 THEN 1
            WHEN m_percentile <= 0.40 THEN 2
            WHEN m_percentile <= 0.60 THEN 3
            WHEN m_percentile <= 0.80 THEN 4
            ELSE 5
        END AS m_score

    FROM rfm_percentiles
),

customer_segments AS (
    SELECT
        *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
                THEN 'Champions'

            WHEN r_score >= 3 AND f_score >= 4
                THEN 'Loyal Customers'

            WHEN r_score >= 4 AND f_score BETWEEN 2 AND 3
                THEN 'Potential Loyalists'

            WHEN r_score <= 2 AND f_score >= 3
                THEN 'At Risk'

            WHEN r_score <= 2 AND f_score <= 2
                THEN 'Lost Customers'

            ELSE 'Needs Attention'
        END AS customer_segment

    FROM rfm_scores
)

SELECT *
FROM customer_segments
ORDER BY r_score + f_score + m_score DESC
LIMIT 50;

-- ADVANCED ANALYSIS 4: CUSTOMER SEGMENT DISTRIBUTION

WITH customer_rfm AS (
    SELECT
        c.customer_unique_id,
        MAX(o.order_purchase_timestamp) AS last_purchase_date,
        COUNT(DISTINCT o.order_id) AS frequency,
        SUM(oi.price) AS monetary
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

rfm_percentiles AS (
    SELECT
        *,
        PERCENT_RANK() OVER (ORDER BY last_purchase_date DESC) AS r_percentile,
        PERCENT_RANK() OVER (ORDER BY frequency ASC) AS f_percentile,
        PERCENT_RANK() OVER (ORDER BY monetary ASC) AS m_percentile
    FROM customer_rfm
),

rfm_scores AS (
    SELECT
        customer_unique_id,

        CASE
            WHEN r_percentile <= 0.20 THEN 5
            WHEN r_percentile <= 0.40 THEN 4
            WHEN r_percentile <= 0.60 THEN 3
            WHEN r_percentile <= 0.80 THEN 2
            ELSE 1
        END AS r_score,

        CASE
            WHEN f_percentile <= 0.20 THEN 1
            WHEN f_percentile <= 0.40 THEN 2
            WHEN f_percentile <= 0.60 THEN 3
            WHEN f_percentile <= 0.80 THEN 4
            ELSE 5
        END AS f_score,

        CASE
            WHEN m_percentile <= 0.20 THEN 1
            WHEN m_percentile <= 0.40 THEN 2
            WHEN m_percentile <= 0.60 THEN 3
            WHEN m_percentile <= 0.80 THEN 4
            ELSE 5
        END AS m_score

    FROM rfm_percentiles
),

customer_segments AS (
    SELECT
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4
                THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 4
                THEN 'Loyal Customers'
            WHEN r_score >= 4 AND f_score BETWEEN 2 AND 3
                THEN 'Potential Loyalists'
            WHEN r_score <= 2 AND f_score >= 3
                THEN 'At Risk'
            WHEN r_score <= 2 AND f_score <= 2
                THEN 'Lost Customers'
            ELSE 'Needs Attention'
        END AS customer_segment
    FROM rfm_scores
)

SELECT
    customer_segment,
    COUNT(*) AS total_customers,
    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (),
        2
    ) AS percentage
FROM customer_segments
GROUP BY customer_segment
ORDER BY total_customers DESC;

-- ADVANCED ANALYSIS 5: CUSTOMER COHORT ANALYSIS

WITH customer_first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_TRUNC('month', o.order_purchase_timestamp)) AS cohort_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

customer_orders AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
),

cohort_data AS (
    SELECT
        fp.cohort_month,
        co.order_month,
        (
            EXTRACT(YEAR FROM co.order_month) * 12
            + EXTRACT(MONTH FROM co.order_month)
        ) - (
            EXTRACT(YEAR FROM fp.cohort_month) * 12
            + EXTRACT(MONTH FROM fp.cohort_month)
        ) AS cohort_index,
        co.customer_unique_id
    FROM customer_first_purchase fp
    JOIN customer_orders co
        ON fp.customer_unique_id = co.customer_unique_id
)

SELECT
    cohort_month,
    cohort_index,
    COUNT(DISTINCT customer_unique_id) AS active_customers
FROM cohort_data
GROUP BY cohort_month, cohort_index
ORDER BY cohort_month, cohort_index;

-- ADVANCED ANALYSIS 6: COHORT RETENTION RATE

WITH customer_first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_TRUNC('month', o.order_purchase_timestamp)) AS cohort_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

customer_orders AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
),

cohort_data AS (
    SELECT
        fp.cohort_month,
        co.order_month,

        (
            EXTRACT(YEAR FROM co.order_month) * 12
            + EXTRACT(MONTH FROM co.order_month)
        ) - (
            EXTRACT(YEAR FROM fp.cohort_month) * 12
            + EXTRACT(MONTH FROM fp.cohort_month)
        ) AS cohort_index,

        co.customer_unique_id

    FROM customer_first_purchase fp
    JOIN customer_orders co
        ON fp.customer_unique_id = co.customer_unique_id
),

cohort_size AS (
    SELECT
        cohort_month,
        COUNT(DISTINCT customer_unique_id) AS total_customers
    FROM customer_first_purchase
    GROUP BY cohort_month
),

retention AS (
    SELECT
        cohort_month,
        cohort_index,
        COUNT(DISTINCT customer_unique_id) AS active_customers
    FROM cohort_data
    GROUP BY cohort_month, cohort_index
)

SELECT
    r.cohort_month,
    r.cohort_index,
    s.total_customers,
    r.active_customers,

    ROUND(
        r.active_customers * 100.0
        / s.total_customers,
        2
    ) AS retention_percentage

FROM retention r

JOIN cohort_size s
    ON r.cohort_month = s.cohort_month

ORDER BY r.cohort_month, r.cohort_index;

-- ADVANCED ANALYSIS 7: OVERALL COHORT RETENTION

WITH customer_first_purchase AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_TRUNC('month', o.order_purchase_timestamp)) AS cohort_month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),

customer_orders AS (
    SELECT DISTINCT
        c.customer_unique_id,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month
    FROM customers c
    JOIN orders o ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
),

cohort_activity AS (
    SELECT
        fp.cohort_month,
        (
            EXTRACT(YEAR FROM co.order_month) * 12
            + EXTRACT(MONTH FROM co.order_month)
        ) - (
            EXTRACT(YEAR FROM fp.cohort_month) * 12
            + EXTRACT(MONTH FROM fp.cohort_month)
        ) AS cohort_index,
        COUNT(DISTINCT co.customer_unique_id) AS active_customers,
        COUNT(DISTINCT fp.customer_unique_id) AS cohort_customers
    FROM customer_first_purchase fp
    JOIN customer_orders co
        ON fp.customer_unique_id = co.customer_unique_id
    GROUP BY fp.cohort_month, cohort_index
),

retention AS (
    SELECT
        cohort_month,
        cohort_index,
        active_customers,
        (
            SELECT COUNT(*)
            FROM customer_first_purchase fp
            WHERE fp.cohort_month = ca.cohort_month
        ) AS cohort_size
    FROM cohort_activity ca
)

SELECT
    cohort_index,
    COUNT(*) AS number_of_cohorts,
    ROUND(
        AVG(active_customers * 100.0 / cohort_size)::NUMERIC,
        2
    ) AS average_retention_percentage
FROM retention
GROUP BY cohort_index
ORDER BY cohort_index;