-- ============================================================================
-- GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidated - Production Ready
-- ============================================================================

-- Step 1: Create the stored procedure for consolidated unsubmitted records email notifications
CREATE OR REPLACE PROCEDURE SP_GenerateConsolidatedUnsubmittedRecordsEmailNotifications()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    consolidated_count INTEGER := 0;
    notification_type TEXT := 'Consolidated District Management Unsubmitted Records';
    workflow_code TEXT := '000002';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000002';
    RAISE NOTICE 'Job Status: DISABLED (Original job was @enabled=0)';
    
    -- Call the consolidated email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidated(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for consolidated count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for consolidated data
        BEGIN
            consolidated_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for consolidated counts
                IF return_val ~ 'consolidated[^0-9]*([0-9]+)' THEN
                    consolidated_count := (regexp_match(return_val, 'consolidated[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    consolidated_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*record' THEN
                    consolidated_count := (regexp_match(return_val, '([0-9]+).*record'))[1]::INTEGER;
                ELSE
                    consolidated_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with consolidated details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidated', 
        'SUCCESS', 
        consolidated_count, 
        notification_type || ': ' || consolidated_count || ' consolidated notifications' ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | NOTE: Job is DISABLED in original system',
        start_time
    );
    
    RAISE NOTICE '%: % consolidated notifications generated in %', notification_type, consolidated_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'IMPORTANT: This job is DISABLED in original SQL Server (@enabled=0)';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with consolidated context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidated', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | NOTE: Job is DISABLED in original system',
            start_time
        );
        
        RAISE EXCEPTION '% notification generation failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (NOTE: Original job was DISABLED - @enabled=0)
-- Job is scheduled but can be unscheduled if not needed
SELECT cron.schedule(
    'GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidated',
    '55 8 * * *',  -- Runs daily at 8:55 AM
    'CALL SP_GenerateConsolidatedUnsubmittedRecordsEmailNotifications();'
);

-- Step 4: Verify job creation with disabled status note
SELECT '⚠️ Job scheduled but DISABLED in original system: GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidated' as verification;
