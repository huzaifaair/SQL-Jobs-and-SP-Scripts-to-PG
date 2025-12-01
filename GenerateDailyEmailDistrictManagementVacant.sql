-- =============================================================================
-- GenerateDailyEmailDistrictManagementVacant - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_GenerateDailyEmailDistrictManagementVacant()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    vacant_count INTEGER := 0;
    notification_type TEXT := 'District Management Vacant Positions';
    workflow_code TEXT := '000970';
    job_status TEXT := 'ENABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000970';
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Every Monday at 8:30 AM';
    
    -- Call the main email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailDistrictManagementVacant(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for vacant positions count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for vacant positions data
        BEGIN
            vacant_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for vacant position counts
                IF return_val ~ 'vacant[^0-9]*([0-9]+)' THEN
                    vacant_count := (regexp_match(return_val, 'vacant[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'position[^0-9]*([0-9]+)' THEN
                    vacant_count := (regexp_match(return_val, 'position[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    vacant_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*vacant' THEN
                    vacant_count := (regexp_match(return_val, '([0-9]+).*vacant'))[1]::INTEGER;
                ELSE
                    vacant_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with vacant positions details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailDistrictManagementVacant', 
        'SUCCESS', 
        vacant_count, 
        notification_type || ': ' || vacant_count || ' vacant position notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Every Monday 8:30 AM',
        start_time
    );
    
    RAISE NOTICE '%: % vacant position notifications generated in %', notification_type, vacant_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'Job completed successfully';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with vacant positions context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailDistrictManagementVacant', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Every Monday 8:30 AM',
            start_time
        );
        
        RAISE EXCEPTION '% notification generation failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (Original job was ENABLED - @enabled=1)
SELECT cron.schedule(
    'GenerateDailyEmailDistrictManagementVacant',
    '30 8 * * 1',  -- Runs every Monday at 8:30 AM
    'CALL SP_GenerateDailyEmailDistrictManagementVacant();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_GenerateDailyEmailDistrictManagementVacant() TO your_app_user;

