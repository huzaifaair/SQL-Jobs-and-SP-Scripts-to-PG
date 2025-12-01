-- =============================================================================
-- GenerateDailyEmailTerritoryManagementRecordNotApprovedSM - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_GenerateDailyEmailTerritoryManagementRecordNotApprovedSM()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    not_approved_count INTEGER := 0;
    notification_type TEXT := 'Territory Management Record Not Approved SM';
    workflow_code TEXT := '000005';
    job_status TEXT := 'ENABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000005';
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Daily at 9:20 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_GenerateDailyEmailTerritoryManagementRecordNotApprovedSMViaEmail';
    
    -- Call the main email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailTerritoryManagementRecordNotApprovedSMViaEmail(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for not-approved records count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for not-approved records data
        BEGIN
            not_approved_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for not-approved records counts
                IF return_val ~ 'not[[:space:]]*approved[^0-9]*([0-9]+)' THEN
                    not_approved_count := (regexp_match(return_val, 'not[[:space:]]*approved[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'sm[^0-9]*([0-9]+)' THEN
                    not_approved_count := (regexp_match(return_val, 'sm[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'pending[^0-9]*([0-9]+)' THEN
                    not_approved_count := (regexp_match(return_val, 'pending[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'sales[[:space:]]*manager[^0-9]*([0-9]+)' THEN
                    not_approved_count := (regexp_match(return_val, 'sales[[:space:]]*manager[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    not_approved_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*record' THEN
                    not_approved_count := (regexp_match(return_val, '([0-9]+).*record'))[1]::INTEGER;
                ELSE
                    not_approved_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with not-approved records details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailTerritoryManagementRecordNotApprovedSM', 
        'SUCCESS', 
        not_approved_count, 
        notification_type || ': ' || not_approved_count || ' not-approved SM records notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 9:20 AM',
        start_time
    );
    
    RAISE NOTICE '%: % not-approved SM records notifications generated in %', notification_type, not_approved_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'Job completed successfully';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with not-approved records context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailTerritoryManagementRecordNotApprovedSM', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Daily 9:20 AM',
            start_time
        );
        
        RAISE EXCEPTION '% notification generation failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (Original job was ENABLED - @enabled=1)
SELECT cron.schedule(
    'GenerateDailyEmailTerritoryManagementRecordNotApprovedSM',
    '20 9 * * *',  -- Runs daily at 9:20 AM
    'CALL SP_GenerateDailyEmailTerritoryManagementRecordNotApprovedSM();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_GenerateDailyEmailTerritoryManagementRecordNotApprovedSM() TO your_app_user;

