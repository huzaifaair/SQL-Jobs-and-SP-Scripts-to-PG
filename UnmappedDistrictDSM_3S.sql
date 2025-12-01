-- =============================================================================
-- UnmappedDistrictDSM_3S - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_UnmappedDistrictDSM_3S()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    unmapped_district_count INTEGER := 0;
    notification_type TEXT := 'Unmapped District DSM 3S';
    workflow_code TEXT := '000002';
    job_status TEXT := 'ENABLED';
    job_variant TEXT := '3S Version';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000002';
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Daily at 9:05 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedDistrictDSMDistrictManagement';
    RAISE NOTICE 'Variant: 3S Version (Different timing from main job)';
    RAISE NOTICE 'Focus: Unmapped District alerts for DSM District Management - 3S variant';
    
    -- Call the main email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailUnmappedDistrictDSMDistrictManagement(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for unmapped district count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for unmapped district data
        BEGIN
            unmapped_district_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for unmapped district counts
                IF return_val ~ 'unmapped[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'unmapped[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'district[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'district[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'dsm[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'dsm[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '3s[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, '3s[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*district' THEN
                    unmapped_district_count := (regexp_match(return_val, '([0-9]+).*district'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*unmapped' THEN
                    unmapped_district_count := (regexp_match(return_val, '([0-9]+).*unmapped'))[1]::INTEGER;
                ELSE
                    unmapped_district_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with unmapped district details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'UnmappedDistrictDSM_3S', 
        'SUCCESS', 
        unmapped_district_count, 
        notification_type || ': ' || unmapped_district_count || ' unmapped district notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 9:05 AM' ||
        ' | Type: District Mapping Alerts - 3S Variant' ||
        ' | Variant: Secondary timing (9:05 AM vs 9:00 AM)',
        start_time
    );
    
    RAISE NOTICE '%: % unmapped district notifications generated in %', notification_type, unmapped_district_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'Job completed successfully - 3S variant of unmapped district alerts';
    RAISE NOTICE 'Variant Note: Runs at 9:05 AM (5 minutes after main 9:00 AM job)';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with unmapped district context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'UnmappedDistrictDSM_3S', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Daily 9:05 AM' ||
            ' | Type: District Mapping Alerts - 3S Variant' ||
            ' | Variant: Secondary timing (9:05 AM vs 9:00 AM)',
            start_time
        );
        
        RAISE EXCEPTION '% notification generation failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (Original job was ENABLED - @enabled=1)
SELECT cron.schedule(
    'UnmappedDistrictDSM_3S',
    '5 9 * * *',  -- Runs daily at 9:05 AM
    'CALL SP_UnmappedDistrictDSM_3S();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_UnmappedDistrictDSM_3S() TO your_app_user;

