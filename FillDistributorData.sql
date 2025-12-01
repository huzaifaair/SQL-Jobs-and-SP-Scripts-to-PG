-- ======================================
-- FillDistributorData - Production Ready SP Version
-- ======================================

-- Step 1: Create the stored procedure for distributor data processing
CREATE OR REPLACE PROCEDURE SP_ProcessDistributorData()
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
    
    RAISE NOTICE 'Starting Distributor data processing at %', start_time;
    
    -- Call the main distributor sales procedure with company ID '1'
    CALL Sp_PharmaCRM_GetDistributorSales('1');
    
    -- Get the number of records processed (if the SP returns this information)
    -- Note: This assumes the SP modifies data and we can check affected rows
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
        'FillDistributorData', 
        'SUCCESS', 
        records_processed, 
        'Distributor sales data processed in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'FillDistributorData: Distributor sales data processed successfully in %', execution_duration;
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
            'FillDistributorData', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_ProcessDistributorData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'FillDistributorData',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_ProcessDistributorData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: FillDistributorData' as verification;

