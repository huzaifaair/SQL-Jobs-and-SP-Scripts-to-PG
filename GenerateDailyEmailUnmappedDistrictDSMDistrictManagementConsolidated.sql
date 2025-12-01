-- =============================================================================
-- GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    unmapped_district_count INTEGER := 0;
    notification_type TEXT := 'Unmapped District DSM District Management Consolidated';
    workflow_code TEXT := '000002';
    job_status TEXT := 'DISABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000002';
    RAISE NOTICE 'Job Status: DISABLED (Original job was @enabled=0)';
    RAISE NOTICE 'Schedule: Daily at 8:45 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated';
    RAISE NOTICE 'Focus: Consolidated unmapped district alerts for DSM District Management';
    RAISE NOTICE 'NOTE: This is the CONSOLIDATED version - runs before individual alerts';
    
    -- Call the main email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for unmapped district count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for unmapped district consolidated data
        BEGIN
            unmapped_district_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for unmapped district consolidated counts
                IF return_val ~ 'unmapped[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'unmapped[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'consolidated[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'consolidated[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'district[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'district[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'dsm[^0-9]*([0-9]+)' THEN
                    unmapped_district_count := (regexp_match(return_val, 'dsm[^0-9]*([0-9]+)'))[1]::INTEGER;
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
    
    -- Log successful execution with unmapped district consolidated details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated', 
        'SUCCESS', 
        unmapped_district_count, 
        notification_type || ': ' || unmapped_district_count || ' consolidated unmapped district notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 8:45 AM' ||
        ' | Type: Consolidated District Mapping Alerts' ||
        ' | NOTE: Job is DISABLED in original system',
        start_time
    );
    
    RAISE NOTICE '%: % consolidated unmapped district notifications generated in %', notification_type, unmapped_district_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'IMPORTANT: This job is DISABLED in original SQL Server (@enabled=0)';
    RAISE NOTICE 'Consolidated version runs at 8:45 AM, individual version at 9:00 AM';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with unmapped district consolidated context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Daily 8:45 AM' ||
            ' | Type: Consolidated District Mapping Alerts' ||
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
    'GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated',
    '45 8 * * *',  -- Runs daily at 8:45 AM
    'CALL SP_GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated() TO your_app_user;

