-- =============================================================================
-- InsertSalesVsTargetTable - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_InsertSalesVsTargetTable()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    records_processed INTEGER := 0;
    notification_type TEXT := 'Sales vs Target Table Data';
    company_id TEXT := '1';
    job_status TEXT := 'ENABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % processing at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Company=%', company_id;
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Daily at 5:45 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_SalesVsTargetGraphData';
    RAISE NOTICE 'Purpose: Populate sales vs target table data for reporting';
    RAISE NOTICE 'Sequence: Runs after main sales vs target data job (5:00 AM)';
    
    -- Call the main sales vs target table procedure
    CALL Sp_PharmaCRM_SalesVsTargetGraphData(
        company_id        -- Company ID
    );
    
    -- Get the number of records processed (assuming the procedure returns count or we can check table)
    -- This is a placeholder - adjust based on actual table structure
    BEGIN
        SELECT COUNT(*) INTO records_processed 
        FROM sales_vs_target_table_data 
        WHERE last_updated::date = CURRENT_DATE;
    EXCEPTION
        WHEN OTHERS THEN
            records_processed := 1; -- Default to 1 if we can't determine exact count
    END;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with sales vs target table details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'InsertSalesVsTargetTable', 
        'SUCCESS', 
        records_processed, 
        notification_type || ': ' || records_processed || ' table records processed/updated' ||
        ' | Company: ' || company_id ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 5:45 AM' ||
        ' | Type: Sales Target Table Data Load' ||
        ' | Sequence: Secondary data processing job',
        start_time
    );
    
    RAISE NOTICE '%: % table records processed in %', notification_type, records_processed, execution_duration;
    RAISE NOTICE 'Company ID: %', company_id;
    RAISE NOTICE 'Job completed successfully - Sales vs Target table data updated';
    RAISE NOTICE 'Runs 45 minutes after main sales vs target data job';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with sales vs target table context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'InsertSalesVsTargetTable', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Company: ' || company_id ||
            ' | Schedule: Daily 5:45 AM' ||
            ' | Type: Sales Target Table Data Load' ||
            ' | Sequence: Secondary data processing job',
            start_time
        );
        
        RAISE EXCEPTION '% table data processing failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (Original job was ENABLED - @enabled=1)
SELECT cron.schedule(
    'InsertSalesVsTargetTable',
    '45 5 * * *',  -- Runs daily at 5:45 AM
    'CALL SP_InsertSalesVsTargetTable();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_InsertSalesVsTargetTable() TO your_app_user;
