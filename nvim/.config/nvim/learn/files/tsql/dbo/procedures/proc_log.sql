CREATE OR ALTER PROCEDURE [dbo].[proc_log]
    @message   NVARCHAR(400)
  , @row_count INT = NULL
  , @batch_id  INT = NULL
AS
BEGIN
    INSERT INTO [dbo].[etl_log] (message, row_count, batch_id, created_at)
    VALUES (@message, @row_count, @batch_id, SYSUTCDATETIME());
END
GO
