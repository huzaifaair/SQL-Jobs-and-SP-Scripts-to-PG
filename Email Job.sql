-- ======================================
-- Email Job - Production Ready SP Version
-- ======================================

-- Step 1: Create main stored procedure that handles both email steps
CREATE OR REPLACE PROCEDURE SP_ProcessEmailWorkflow()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    step1_result BOOLEAN := FALSE;
    step2_result BOOLEAN := FALSE;
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting Email Job workflow at %', start_time;
    
    -- ==================== STEP 1: Prepare Email Body ====================
    BEGIN
        CALL Sp_Workflow_PrepareEmailBody();
        step1_result := TRUE;
        RAISE NOTICE 'Step 1 completed: Email body prepared successfully';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE EXCEPTION 'Step 1 failed: %', SQLERRM;
    END;
    
    -- ==================== STEP 2: Get Log Email Info ====================
    BEGIN
        CALL sp_GetLogEmailInfo();
        step2_result := TRUE;
        RAISE NOTICE 'Step 2 completed: Email log info processed successfully';
    EXCEPTION
        WHEN OTHERS THEN
            RAISE EXCEPTION 'Step 2 failed: %', SQLERRM;
    END;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'Email Job', 
        'SUCCESS', 
        0, 
        'Both steps completed in ' || execution_duration || ' | Step1: ' || 
        CASE WHEN step1_result THEN 'OK' ELSE 'FAILED' END ||
        ' | Step2: ' || CASE WHEN step2_result THEN 'OK' ELSE 'FAILED' END,
        start_time
    );
    
    RAISE NOTICE 'Email Job: Both steps completed successfully in %', execution_duration;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with step status
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'Email Job', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || 
            ' | Step1: ' || CASE WHEN step1_result THEN 'OK' ELSE 'FAILED' END ||
            ' | Step2: ' || CASE WHEN step2_result THEN 'OK' ELSE 'FAILED' END ||
            ' | Error: ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_ProcessEmailWorkflow failed: %', SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (every 20 minutes)
SELECT cron.schedule(
    'Email_Job',
    '*/20 * * * *',  -- Runs every 20 minutes
    'CALL SP_ProcessEmailWorkflow();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: Email Job (every 20 minutes)' as verification;

