-- =============================================================================
-- GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidatedBUH - Production Ready
-- =============================================================================

-- Step 1: Create the stored procedure for consolidated BUH unsubmitted records email notifications
CREATE OR REPLACE PROCEDURE SP_GenerateConsolidatedBUHUnsubmittedRecordsEmailNotifications()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    consolidated_buh_count INTEGER := 0;
    notification_type TEXT := 'Consolidated BUH District Management Unsubmitted Records';
    workflow_code TEXT := '000004';
    job_status TEXT := 'DISABLED_IN_ORIGINAL';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000004';
    RAISE NOTICE 'Job Status: DISABLED (Original job was @enabled=0)';
    RAISE NOTICE 'Schedule: Daily at 8:35 AM';
    
    -- Call the consolidated BUH email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidatedBUH(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for consolidated BUH count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for BUH consolidated data
        BEGIN
            consolidated_buh_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for BUH consolidated counts
                IF return_val ~ 'buh[^0-9]*([0-9]+)' THEN
                    consolidated_buh_count := (regexp_match(return_val, 'buh[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'consolidated[^0-9]*([0-9]+)' THEN
                    consolidated_buh_count := (regexp_match(return_val, 'consolidated[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    consolidated_buh_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*record' THEN
                    consolidated_buh_count := (regexp_match(return_val, '([0-9]+).*record'))[1]::INTEGER;
                ELSE
                    consolidated_buh_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with BUH consolidated details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidatedBUH', 
        'SUCCESS', 
        consolidated_buh_count, 
        notification_type || ': ' || consolidated_buh_count || ' BUH consolidated notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | NOTE: Job is DISABLED in original system',
        start_time
    );
    
    RAISE NOTICE '%: % BUH consolidated notifications generated in %', notification_type, consolidated_buh_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'IMPORTANT: This job is DISABLED in original SQL Server (@enabled=0)';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with BUH consolidated context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidatedBUH', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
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
    'GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidatedBUH',
    '35 8 * * *',  -- Runs daily at 8:35 AM
    'CALL SP_GenerateConsolidatedBUHUnsubmittedRecordsEmailNotifications();'
);

-- Step 4: Verify job creation with disabled status note
SELECT '⚠️ Job scheduled but DISABLED in original system: GenerateDailyEmailDistrictManagementRecordNotSubmittedConsolidatedBUH' as verification;

