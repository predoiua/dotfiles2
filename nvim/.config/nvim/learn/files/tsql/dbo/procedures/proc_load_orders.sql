CREATE OR ALTER PROCEDURE [dbo].[proc_load_orders]
    @from_date DATE
  , @batch_id  INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @loaded INT = 0;

    MERGE [dbo].[orders] AS target
    USING (
        SELECT s.order_id, s.customer_id, s.order_date, s.status
        FROM [staging].[orders] s
        WHERE s.order_date >= @from_date
    ) AS source ON source.order_id = target.order_id
    WHEN MATCHED THEN
        UPDATE SET status = source.status
    WHEN NOT MATCHED THEN
        INSERT (order_id, customer_id, order_date, status)
        VALUES (source.order_id, source.customer_id, source.order_date, source.status);

    SET @loaded = @@ROWCOUNT;
    EXEC [dbo].[proc_log] @message = N'orders loaded', @row_count = @loaded, @batch_id = @batch_id;
    EXEC [star].[proc_refresh_customer_kpi] @as_of = @from_date;
END
GO
