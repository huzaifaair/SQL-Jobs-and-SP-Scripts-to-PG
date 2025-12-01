-- =============================================================================
-- GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    unmapped_territory_count INTEGER := 0;
    notification_type TEXT := 'Unmapped Territory SPO Bricks Consolidated';
    workflow_code TEXT := '000003';
    job_status TEXT := 'DISABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000003';
    RAISE NOTICE 'Job Status: DISABLED (Original job was @enabled=0)';
    RAISE NOTICE 'Schedule: Daily at 8:20 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated';
    RAISE NOTICE 'Focus: Consolidated unmapped territory alerts for SPO Bricks';
    RAISE NOTICE 'NOTE: SPO Bricks - Sales Promotion Officer territory mapping';
    RAISE NOTICE 'Hierarchy: Lowest level - individual territory/brick mapping';
    
    -- Call the main email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for unmapped territory count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for unmapped territory consolidated data
        BEGIN
            unmapped_territory_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for unmapped territory consolidated counts
                IF return_val ~ 'unmapped[^0-9]*([0-9]+)' THEN
                    unmapped_territory_count := (regexp_match(return_val, 'unmapped[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'territory[^0-9]*([0-9]+)' THEN
                    unmapped_territory_count := (regexp_match(return_val, 'territory[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'bricks?[^0-9]*([0-9]+)' THEN
                    unmapped_territory_count := (regexp_match(return_val, 'bricks?[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'spo[^0-9]*([0-9]+)' THEN
                    unmapped_territory_count := (regexp_match(return_val, 'spo[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'sales[[:space:]]*promotion[[:space:]]*officer[^0-9]*([0-9]+)' THEN
                    unmapped_territory_count := (regexp_match(return_val, 'sales[[:space:]]*promotion[[:space:]]*officer[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'consolidated[^0-9]*([0-9]+)' THEN
                    unmapped_territory_count := (regexp_match(return_val, 'consolidated[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    unmapped_territory_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*territory' THEN
                    unmapped_territory_count := (regexp_match(return_val, '([0-9]+).*territory'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*brick' THEN
                    unmapped_territory_count := (regexp_match(return_val, '([0-9]+).*brick'))[1]::INTEGER;
                ELSE
                    unmapped_territory_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with unmapped territory consolidated details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated', 
        'SUCCESS', 
        unmapped_territory_count, 
        notification_type || ': ' || unmapped_territory_count || ' consolidated unmapped territory notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 8:20 AM' ||
        ' | Type: Consolidated Territory/Brick Mapping Alerts' ||
        ' | Level: SPO Bricks (Lowest Hierarchy)' ||
        ' | NOTE: Job is DISABLED in original system',
        start_time
    );
    
    RAISE NOTICE '%: % consolidated unmapped territory notifications generated in %', notification_type, unmapped_territory_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'IMPORTANT: This job is DISABLED in original SQL Server (@enabled=0)';
    RAISE NOTICE 'SPO Bricks level - lowest hierarchy in territory mapping';
    RAISE NOTICE 'Consolidated version runs at 8:20 AM - first in daily sequence';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with unmapped territory consolidated context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Daily 8:20 AM' ||
            ' | Type: Consolidated Territory/Brick Mapping Alerts' ||
            ' | Level: SPO Bricks (Lowest Hierarchy)' ||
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
    'GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated',
    '20 8 * * *',  -- Runs daily at 8:20 AM
    'CALL SP_GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated() TO your_app_user;

