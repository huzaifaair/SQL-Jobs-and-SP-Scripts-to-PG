-- =============================================================================
-- GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    not_submitted_count INTEGER := 0;
    notification_type TEXT := 'Territory Management Record Not Submitted DSM';
    workflow_code TEXT := '000003';
    job_status TEXT := 'ENABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000003';
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Daily at 9:10 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM';
    RAISE NOTICE 'Approval Flow: DSM (District Sales Manager) → SM → BUH';
    
    -- Call the main email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for not-submitted records count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for not-submitted records data
        BEGIN
            not_submitted_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for not-submitted records counts
                IF return_val ~ 'not[[:space:]]*submitted[^0-9]*([0-9]+)' THEN
                    not_submitted_count := (regexp_match(return_val, 'not[[:space:]]*submitted[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'dsm[^0-9]*([0-9]+)' THEN
                    not_submitted_count := (regexp_match(return_val, 'dsm[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'district[[:space:]]*sales[[:space:]]*manager[^0-9]*([0-9]+)' THEN
                    not_submitted_count := (regexp_match(return_val, 'district[[:space:]]*sales[[:space:]]*manager[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'pending[^0-9]*([0-9]+)' THEN
                    not_submitted_count := (regexp_match(return_val, 'pending[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'missing[^0-9]*([0-9]+)' THEN
                    not_submitted_count := (regexp_match(return_val, 'missing[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    not_submitted_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*record' THEN
                    not_submitted_count := (regexp_match(return_val, '([0-9]+).*record'))[1]::INTEGER;
                ELSE
                    not_submitted_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with not-submitted records details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM', 
        'SUCCESS', 
        not_submitted_count, 
        notification_type || ': ' || not_submitted_count || ' not-submitted DSM records notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 9:10 AM' ||
        ' | Level: First in approval hierarchy',
        start_time
    );
    
    RAISE NOTICE '%: % not-submitted DSM records notifications generated in %', notification_type, not_submitted_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'Job completed successfully - DSM level (first in approval chain)';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with not-submitted records context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Daily 9:10 AM' ||
            ' | Level: DSM (First approval)',
            start_time
        );
        
        RAISE EXCEPTION '% notification generation failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (Original job was ENABLED - @enabled=1)
SELECT cron.schedule(
    'GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM',
    '10 9 * * *',  -- Runs daily at 9:10 AM
    'CALL SP_GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM() TO your_app_user;
