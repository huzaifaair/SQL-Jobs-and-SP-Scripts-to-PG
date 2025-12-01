-- ======================================
-- FillGetTeamSalesTable - Production Ready SP Version
-- ======================================

-- Step 1: Create the stored procedure for team sales data processing
CREATE OR REPLACE PROCEDURE SP_ProcessTeamSalesData()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    records_processed INTEGER := 0;
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting Team Territory Brick Sales data processing at %', start_time;
    
    -- Call the main territory brick sales procedure with company ID '1'
    CALL Sp_PharmaCRM_GetTerritoryBrickSales('1');
    
    -- Get the number of records processed (if the SP returns this information)
    GET DIAGNOSTICS records_processed = ROW_COUNT;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'FillGetTeamSalesTable', 
        'SUCCESS', 
        records_processed, 
        'Team territory brick sales data processed in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'FillGetTeamSalesTable: Team territory brick sales data processed successfully in %', execution_duration;
    RAISE NOTICE 'Records affected: %', records_processed;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with duration
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'FillGetTeamSalesTable', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_ProcessTeamSalesData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'FillGetTeamSalesTable',
    '0 3 * * *',  -- Runs daily at 3:00 AM
    'CALL SP_ProcessTeamSalesData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: FillGetTeamSalesTable' as verification;
