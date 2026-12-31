CREATE OR ALTER VIEW [dbo].[v_order_revenue] AS
SELECT
    o.order_id
  , o.customer_id
  , o.order_date
  , SUM(l.quantity * l.unit_price) AS revenue
FROM [dbo].[orders] o
JOIN [dbo].[order_lines] l ON l.order_id = o.order_id
WHERE o.status <> N'cancelled'
GROUP BY o.order_id, o.customer_id, o.order_date;
GO
