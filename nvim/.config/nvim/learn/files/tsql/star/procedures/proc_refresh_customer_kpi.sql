CREATE OR ALTER PROCEDURE [star].[proc_refresh_customer_kpi]
    @as_of DATE
AS
BEGIN
    SET NOCOUNT ON;

    WITH monthly AS (
        SELECT customer_id
             , DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS month_start
             , SUM(revenue) AS revenue
        FROM [dbo].[v_order_revenue]
        WHERE order_date < @as_of
        GROUP BY customer_id, DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
    )
    , ranked AS (
        SELECT m.*
             , ROW_NUMBER() OVER (PARTITION BY m.customer_id ORDER BY m.month_start DESC) AS rn
        FROM monthly m
    )
    INSERT INTO [star].[customer_kpi] (customer_id, last_month, revenue)
    SELECT r.customer_id, r.month_start, r.revenue
    FROM ranked r
    WHERE r.rn = 1;
END
GO
