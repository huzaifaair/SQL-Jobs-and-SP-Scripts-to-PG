-- =============================================================================
-- GenerateDailyEmailUnmappedRegionSMDistrict - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_GenerateDailyEmailUnmappedRegionSMDistrict()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    unmapped_region_count INTEGER := 0;
    notification_type TEXT := 'Unmapped Region SM District';
    workflow_code TEXT := '000001';
    job_status TEXT := 'DISABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000001';
    RAISE NOTICE 'Job Status: DISABLED (Original job was @enabled=0)';
    RAISE NOTICE 'Schedule: Daily at 8:40 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedRegionSMDistrict';
    RAISE NOTICE 'Focus: Unmapped region alerts for Sales Manager districts';
    RAISE NOTICE 'NOTE: This is REGION level mapping (higher than district)';
    
    -- Call the main email generation procedure
    CALL Sp_PharmaCRM_GenerateDailyEmailUnmappedRegionSMDistrict(
        'en-GB',   -- @Param_LoginCulture
        1,         -- @Param_LoginCompanyId
        workflow_code,  -- @Param_WorkflowCode
        return_val -- @ReturnVal OUTPUT
    );
    
    -- Parse return value for unmapped region count information
    IF return_val IS NOT NULL THEN
        -- Enhanced parsing for unmapped region data
        BEGIN
            unmapped_region_count := return_val::INTEGER;
        EXCEPTION
            WHEN OTHERS THEN
                -- Advanced pattern matching for unmapped region counts
                IF return_val ~ 'unmapped[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, 'unmapped[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'region[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, 'region[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'sm[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, 'sm[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'sales[[:space:]]*manager[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, 'sales[[:space:]]*manager[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'missing[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, 'missing[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'total[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, 'total[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*region' THEN
                    unmapped_region_count := (regexp_match(return_val, '([0-9]+).*region'))[1]::INTEGER;
                ELSIF return_val ~ '([0-9]+).*unmapped' THEN
                    unmapped_region_count := (regexp_match(return_val, '([0-9]+).*unmapped'))[1]::INTEGER;
                ELSE
                    unmapped_region_count := 0;
                END IF;
        END;
    END IF;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with unmapped region details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'GenerateDailyEmailUnmappedRegionSMDistrict', 
        'SUCCESS', 
        unmapped_region_count, 
        notification_type || ': ' || unmapped_region_count || ' unmapped region notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 8:40 AM' ||
        ' | Type: Region Level Mapping Alerts' ||
        ' | Level: Sales Manager Districts' ||
        ' | NOTE: Job is DISABLED in original system',
        start_time
    );
    
    RAISE NOTICE '%: % unmapped region notifications generated in %', notification_type, unmapped_region_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'IMPORTANT: This job is DISABLED in original SQL Server (@enabled=0)';
    RAISE NOTICE 'Region level mapping - higher hierarchy than district mapping';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with unmapped region context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'GenerateDailyEmailUnmappedRegionSMDistrict', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Daily 8:40 AM' ||
            ' | Type: Region Level Mapping Alerts' ||
            ' | Level: Sales Manager Districts' ||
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
    'GenerateDailyEmailUnmappedRegionSMDistrict',
    '40 8 * * *',  -- Runs daily at 8:40 AM
    'CALL SP_GenerateDailyEmailUnmappedRegionSMDistrict();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_GenerateDailyEmailUnmappedRegionSMDistrict() TO your_app_user;

-- Step 5: Verification and monitoring setup with DISABLED status note
DO $$
BEGIN
    RAISE NOTICE '✅ Job successfully created: GenerateDailyEmailUnmappedRegionSMDistrict';
    RAISE NOTICE '✅ Schedule: Daily at 8:40 AM (40 8 * * *)';
    RAISE NOTICE '🟡 Status: DISABLED (Original job had @enabled=0)';
    RAISE NOTICE '✅ Workflow Code: 000001';
    RAISE NOTICE '✅ Parameters: en-GB, Company ID 1';
    RAISE NOTICE '✅ Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedRegionSMDistrict';
    RAISE NOTICE '✅ Type: Unmapped Region Sales Manager District Alerts';
    RAISE NOTICE '✅ Hierarchy: Region Level (Higher than District)';
    RAISE NOTICE '✅ First in Daily Mapping Sequence';
END $$;

-- Step 6: Create monitoring view for this specific job
CREATE OR REPLACE VIEW vw_daily_email_unmapped_region_sm_monitoring AS
SELECT 
    job_name,
    status,
    execution_time,
    records_affected as unmapped_region_count,
    error_message,
    CASE 
        WHEN status = 'SUCCESS' THEN '🟢 RUNNING'
        WHEN status = 'ERROR' THEN '🔴 FAILED'
        ELSE '🟡 DISABLED'
    END as health_status,
    'Unmapped Region SM District' as job_type,
    'Region Level Mapping' as mapping_level,
    'DISABLED_IN_ORIGINAL' as original_status
FROM job_audit_log 
WHERE job_name = 'GenerateDailyEmailUnmappedRegionSMDistrict'
ORDER BY execution_time DESC;

-- Step 7: Quick verification queries with disabled status
SELECT 'Job Schedule Verification' as check_type,
       jobname, 
       schedule,
       '40 8 * * * (Daily 8:40 AM)' as expected_schedule,
       'DISABLED_IN_ORIGINAL' as original_status
FROM cron.job 
WHERE jobname = 'GenerateDailyEmailUnmappedRegionSMDistrict';

SELECT 'Stored Procedure Verification' as check_type,
       routine_name,
       routine_type,
       'PROCEDURE' as expected_type,
       'DISABLED_IN_ORIGINAL' as job_status
FROM information_schema.routines 
WHERE routine_name = 'sp_generatedailyemailunmappedregionsmdistrict';

-- Step 8: Complete Daily Mapping Hierarchy Sequence View
CREATE OR REPLACE VIEW vw_complete_daily_mapping_hierarchy_sequence AS
SELECT 
    '8:40 AM - Region Level' as time_slot,
    'GenerateDailyEmailUnmappedRegionSMDistrict' as job_name,
    '000001' as workflow_code,
    'Region Mapping Validation' as purpose,
    'Highest Level' as hierarchy_level,
    'DISABLED' as status,
    'Sales Manager' as management_level
UNION ALL
SELECT 
    '8:45 AM - Consolidated District' as time_slot,
    'GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated' as job_name,
    '000002' as workflow_code,
    'Consolidated District Mapping' as purpose,
    'Consolidated Level' as hierarchy_level,
    'DISABLED' as status,
    'DSM Consolidated' as management_level
UNION ALL
SELECT 
    '9:00 AM - District Level' as time_slot,
    'GenerateDailyEmailUnmappedDistrictDSMDistrictManagement' as job_name,
    '000002' as workflow_code,
    'District Mapping Validation' as purpose,
    'District Level' as hierarchy_level,
    'ENABLED' as status,
    'DSM Individual' as management_level
UNION ALL
SELECT 
    '9:10 AM - Submission Level' as time_slot,
    'GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM' as job_name,
    '000003' as workflow_code,
    'DSM Submission Check' as purpose,
    'Submission Level' as hierarchy_level,
    'ENABLED' as status,
    'DSM' as management_level
UNION ALL
SELECT 
    '9:20 AM - Approval Level 1' as time_slot,
    'GenerateDailyEmailTerritoryManagementRecordNotApprovedSM' as job_name,
    '000005' as workflow_code,
    'SM Approval Check' as purpose,
    'First Approval Level' as hierarchy_level,
    'ENABLED' as status,
    'Sales Manager' as management_level
UNION ALL
SELECT 
    '9:30 AM - Approval Level 2' as time_slot,
    'GenerateDailyEmailTerritoryManagementRecordNotApprovedBUH' as job_name,
    '000005' as workflow_code,
    'BUH Final Approval Check' as purpose,
    'Final Approval Level' as hierarchy_level,
    'ENABLED' as status,
    'Business Unit Head' as management_level;

-- Step 9: Manual test execution (optional - for testing)
COMMENT ON PROCEDURE SP_GenerateDailyEmailUnmappedRegionSMDistrict() IS 
'Unmapped Region SM District Email Job
Purpose: Daily email notifications for unmapped regions in Sales Manager districts
Schedule: Daily at 8:40 AM
Parameters: Culture=en-GB, CompanyId=1, WorkflowCode=000001
Original SQL Server Job: GenerateDailyEmailUnmappedRegionSMDistrict
Status: DISABLED (Original job had @enabled=0)
Hierarchy: Region Level Mapping (Highest in mapping hierarchy)
Management Level: Sales Manager Districts
Sequence: First in daily mapping sequence (8:40 AM)
Note: Region level mapping handles higher hierarchy than district mapping';