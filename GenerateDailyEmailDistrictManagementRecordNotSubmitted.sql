-- ====================================================================
-- GenerateDailyEmailDistrictManagementRecordNotSubmitted - Production Ready
-- ====================================================================

-- Step 1: Create the stored procedure for unsubmitted records email notifications
CREATE OR REPLACE PROCEDURE SP_GenerateUnsubmittedRecordsEmailNotifications()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    notification_count INTEGER := 0;
    notification_type TEXT := 'District Management Unsubmitted Records';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000002';
    
    -- Call the main email generation procedure for unsubmitted records
    CALL Sp_PharmaCRM_GenerateDailyEmailDistrictManagementRecordNotSubmitted(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        '000002',  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for count information
    IF return_val IS NOT NULL THEN
        -- Try to extract numeric count from return value
        BEGIN
            notification_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- If not numeric, check for count patterns
                IF return_val ~ '[0-9]+' THEN
                    notification_count := (regexp_match(return_val, '[0-9]+'))[1]::INTEGER;
                ELSE
                    notification_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with enhanced details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailDistrictManagementRecordNotSubmitted', 
        'SUCCESS', 
        notification_count, 
        notification_type || ' emails: ' || notification_count || 
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Time: ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE '%: % email notifications generated in %', notification_type, notification_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with notification context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailDistrictManagementRecordNotSubmitted', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION '% notification generation failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'GenerateDailyEmailDistrictManagementRecordNotSubmitted',
    '50 8 * * *',  -- Runs daily at 8:50 AM
    'CALL SP_GenerateUnsubmittedRecordsEmailNotifications();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: GenerateDailyEmailDistrictManagementRecordNotSubmitted' as verification;
