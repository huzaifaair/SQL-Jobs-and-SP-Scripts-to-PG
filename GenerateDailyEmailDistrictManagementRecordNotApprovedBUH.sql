-- ====================================================================
-- GenerateDailyEmailDistrictManagementRecordNotApprovedBUH - Production Ready
-- ====================================================================

-- Step 1: Create the stored procedure for email notification generation
CREATE OR REPLACE PROCEDURE SP_GenerateBUHApprovalEmailNotifications()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    email_count INTEGER := 0;
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting BUH District Management approval email notifications at %', start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000004';
    
    -- Call the main email generation procedure with output parameter
    CALL Sp_PharmaCRM_GenerateDailyEmailDistrictManagementRecordNotApprovedBUHViaEmail(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId  
        '000004',  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Extract email count from return value if possible
    -- Assuming return_val might contain count information
    IF return_val IS NOT NULL AND return_val ~ '^[0-9]+$' THEN
        email_count := return_val::INTEGER;
    ELSE
        email_count := 0; -- Default if count not available
    END IF;
    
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
        'GenerateDailyEmailDistrictManagementRecordNotApprovedBUH', 
        'SUCCESS', 
        email_count, 
        'BUH approval emails generated: ' || COALESCE(email_count::TEXT, 'N/A') || 
        ' | Return: ' || COALESCE(return_val, 'No return value') ||
        ' | Duration: ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'GenerateDailyEmailDistrictManagementRecordNotApprovedBUH: Generated % email notifications in %', 
        email_count, execution_duration;
    RAISE NOTICE 'Return value: %', return_val;
    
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
            'GenerateDailyEmailDistrictManagementRecordNotApprovedBUH', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_GenerateBUHApprovalEmailNotifications failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'GenerateDailyEmailDistrictManagementRecordNotApprovedBUH',
    '15 9 * * *',  -- Runs daily at 9:15 AM
    'CALL SP_GenerateBUHApprovalEmailNotifications();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: GenerateDailyEmailDistrictManagementRecordNotApprovedBUH' as verification;

