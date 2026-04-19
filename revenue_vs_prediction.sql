WITH revenue_and_predict AS (
    -- Combine actual revenue and predicted revenue
    SELECT
        s.date AS date,
        0 AS predict,
        SUM(p.price) AS revenue
    FROM `DA.order` o
    JOIN `DA.product` p
        ON o.item_id = p.item_id
    JOIN `DA.session` s
        ON o.ga_session_id = s.ga_session_id
    GROUP BY s.date

    UNION ALL

    SELECT
        rp.date AS date,
        SUM(rp.predict) AS predict,
        0 AS revenue
    FROM `DA.revenue_predict` rp
    GROUP BY rp.date
),

revenue_predict_sum AS (
    -- Aggregate daily totals
    SELECT
        date,
        SUM(revenue) AS revenue,
        SUM(predict) AS predict
    FROM revenue_and_predict
    GROUP BY date
),

revenue_predict_running_sum AS (
    -- Calculate cumulative sums
    SELECT
        date,
        SUM(revenue) OVER (ORDER BY date) AS running_revenue,
        SUM(predict) OVER (ORDER BY date) AS running_predict
    FROM revenue_predict_sum
)

-- Final calculation: cumulative % of revenue vs goal
SELECT
    date,
    running_revenue / NULLIF(running_predict, 0) * 100
        AS percentage_revenue_to_goals
FROM revenue_predict_running_sum
ORDER BY date;
