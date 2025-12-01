-- =============================================================================
-- UnmappedRegionSM_3S - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_UnmappedRegionSM_3S()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    return_val TEXT;
    unmapped_region_count INTEGER := 0;
    notification_type TEXT := 'Unmapped Region SM 3S';
    workflow_code TEXT := '000001';
    job_status TEXT := 'ENABLED';
    job_variant TEXT := '3S Version';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % email notifications at %', notification_type, start_time;
    RAISE NOTICE 'Parameters: Culture=en-GB, Company=1, Workflow=000001';
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Daily at 9:00 AM';
    RAISE NOTICE 'Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedRegionSMDistrict';
    RAISE NOTICE 'Variant: 3S Version (Enabled variant of region mapping)';
    RAISE NOTICE 'Focus: Unmapped Region alerts for Sales Manager districts - 3S variant';
    RAISE NOTICE 'NOTE: This is the ENABLED 3S variant (original region job was disabled)';
    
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
                ELSIF return_val ~ '3s[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, '3s[^0-9]*([0-9]+)'))[1]::INTEGER;
                ELSIF return_val ~ 'sales[[:space:]]*manager[^0-9]*([0-9]+)' THEN
                    unmapped_region_count := (regexp_match(return_val, 'sales[[:space:]]*manager[^0-9]*([0-9]+)'))[1]::INTEGER;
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
        'UnmappedRegionSM_3S', 
        'SUCCESS', 
        unmapped_region_count, 
        notification_type || ': ' || unmapped_region_count || ' unmapped region notifications' ||
        ' | Workflow: ' || workflow_code ||
        ' | Return: ' || COALESCE(return_val, 'No data') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 9:00 AM' ||
        ' | Type: Region Mapping Alerts - 3S Variant' ||
        ' | Variant: ENABLED 3S Version' ||
        ' | Hierarchy: Region Level (Highest)' ||
        ' | NOTE: This is the active 3S variant (original was disabled)',
        start_time
    );
    
    RAISE NOTICE '%: % unmapped region notifications generated in %', notification_type, unmapped_region_count, execution_duration;
    RAISE NOTICE 'Return value: %', COALESCE(return_val, 'No return value');
    RAISE NOTICE 'Job completed successfully - 3S variant of unmapped region alerts';
    RAISE NOTICE 'Variant Status: ENABLED 3S (Original region job was disabled)';
    RAISE NOTICE 'Hierarchy: Region Level - Highest mapping level';
    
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
            'UnmappedRegionSM_3S', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Workflow: ' || workflow_code ||
            ' | Schedule: Daily 9:00 AM' ||
            ' | Type: Region Mapping Alerts - 3S Variant' ||
            ' | Variant: ENABLED 3S Version' ||
            ' | Hierarchy: Region Level (Highest)' ||
            ' | NOTE: This is the active 3S variant (original was disabled)',
            start_time
        );
        
        RAISE EXCEPTION '% notification generation failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (Original job was ENABLED - @enabled=1)
SELECT cron.schedule(
    'UnmappedRegionSM_3S',
    '0 9 * * *',  -- Runs daily at 9:00 AM
    'CALL SP_UnmappedRegionSM_3S();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_UnmappedRegionSM_3S() TO your_app_user;

-- Step 5: Verification and monitoring setup
DO $$
BEGIN
    RAISE NOTICE '✅ Job successfully created: UnmappedRegionSM_3S';
    RAISE NOTICE '✅ Schedule: Daily at 9:00 AM (0 9 * * *)';
    RAISE NOTICE '✅ Status: ENABLED';
    RAISE NOTICE '✅ Workflow Code: 000001';
    RAISE NOTICE '✅ Parameters: en-GB, Company ID 1';
    RAISE NOTICE '✅ Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedRegionSMDistrict';
    RAISE NOTICE '✅ Type: Unmapped Region SM 3S Alerts';
    RAISE NOTICE '✅ Variant: ENABLED 3S Version';
    RAISE NOTICE '✅ Hierarchy: Region Level (Highest)';
    RAISE NOTICE '✅ Note: Active variant (original region job was disabled)';
END $$;

-- Step 6: Create monitoring view for this specific job
CREATE OR REPLACE VIEW vw_unmapped_region_sm_3s_monitoring AS
SELECT 
    job_name,
    status,
    execution_time,
    records_affected as unmapped_region_count,
    error_message,
    CASE 
        WHEN status = 'SUCCESS' THEN '🟢 RUNNING'
        WHEN status = 'ERROR' THEN '🔴 FAILED'
        ELSE '🟡 UNKNOWN'
    END as health_status,
    'Unmapped Region SM 3S' as job_type,
    'ENABLED 3S Variant' as job_variant,
    'Region Level (Highest)' as hierarchy_level,
    '9:00 AM Timing' as schedule_type
FROM job_audit_log 
WHERE job_name = 'UnmappedRegionSM_3S'
ORDER BY execution_time DESC;

-- Step 7: Quick verification queries
SELECT 'Job Schedule Verification' as check_type,
       jobname, 
       schedule,
       '0 9 * * * (Daily 9:00 AM)' as expected_schedule
FROM cron.job 
WHERE jobname = 'UnmappedRegionSM_3S';

SELECT 'Stored Procedure Verification' as check_type,
       routine_name,
       routine_type,
       'PROCEDURE' as expected_type
FROM information_schema.routines 
WHERE routine_name = 'sp_unmappedregionsm_3s';

-- Step 8: Complete Region Mapping Job Variants View
CREATE OR REPLACE VIEW vw_region_mapping_job_variants AS
SELECT 
    '8:40 AM - Original' as time_slot,
    'GenerateDailyEmailUnmappedRegionSMDistrict' as job_name,
    '000001' as workflow_code,
    'Primary Region Mapping Alerts' as purpose,
    'Original' as variant_type,
    'DISABLED' as status,
    'Region Level' as hierarchy
UNION ALL
SELECT 
    '9:00 AM - 3S' as time_slot,
    'UnmappedRegionSM_3S' as job_name,
    '000001' as workflow_code,
    'Region Mapping - 3S Variant' as purpose,
    '3S Variant' as variant_type,
    'ENABLED' as status,
    'Region Level' as hierarchy;

-- Step 9: 3S Variants Comparison View
CREATE OR REPLACE VIEW vw_3s_variants_comparison AS
SELECT 
    'Region 3S' as variant_type,
    job_name,
    COUNT(*) as total_runs,
    SUM(CASE WHEN status = 'SUCCESS' THEN 1 ELSE 0 END) as successful_runs,
    SUM(CASE WHEN status = 'ERROR' THEN 1 ELSE 0 END) as failed_runs,
    ROUND(AVG(records_affected)::numeric, 2) as avg_unmapped_records,
    MAX(execution_time) as last_run
FROM job_audit_log 
WHERE job_name = 'UnmappedRegionSM_3S'
AND execution_time >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY job_name
UNION ALL
SELECT 
    'District 3S' as variant_type,
    job_name,
    COUNT(*) as total_runs,
    SUM(CASE WHEN status = 'SUCCESS' THEN 1 ELSE 0 END) as successful_runs,
    SUM(CASE WHEN status = 'ERROR' THEN 1 ELSE 0 END) as failed_runs,
    ROUND(AVG(records_affected)::numeric, 2) as avg_unmapped_records,
    MAX(execution_time) as last_run
FROM job_audit_log 
WHERE job_name = 'UnmappedDistrictDSM_3S'
AND execution_time >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY job_name;

-- Step 10: Complete Daily Territory Management with All 3S Variants
CREATE OR REPLACE VIEW vw_complete_territory_management_with_3s_variants AS
SELECT 
    '8:20 AM - SPO Bricks Consolidated' as time_slot,
    'GenerateDailyEmailUnmappedTerritorySPOBricksConsolidated' as job_name,
    'Consolidated Territory/Brick Mapping' as purpose,
    'DISABLED' as status,
    'Lowest Level' as hierarchy,
    'Original' as variant
UNION ALL
SELECT 
    '8:40 AM - Region Original' as time_slot,
    'GenerateDailyEmailUnmappedRegionSMDistrict' as job_name,
    'Region Mapping Validation' as purpose,
    'DISABLED' as status,
    'Highest Level' as hierarchy,
    'Original' as variant
UNION ALL
SELECT 
    '8:45 AM - District Consolidated' as time_slot,
    'GenerateDailyEmailUnmappedDistrictDSMDistrictManagementConsolidated' as job_name,
    'Consolidated District Mapping' as purpose,
    'DISABLED' as status,
    'Consolidated' as hierarchy,
    'Original' as variant
UNION ALL
SELECT 
    '9:00 AM - Region 3S' as time_slot,
    'UnmappedRegionSM_3S' as job_name,
    'Region Mapping - 3S Variant' as purpose,
    'ENABLED' as status,
    'Highest Level' as hierarchy,
    '3S Variant' as variant
UNION ALL
SELECT 
    '9:00 AM - District Main' as time_slot,
    'GenerateDailyEmailUnmappedDistrictDSMDistrictManagement' as job_name,
    'District Mapping Validation' as purpose,
    'ENABLED' as status,
    'District Level' as hierarchy,
    'Main' as variant
UNION ALL
SELECT 
    '9:05 AM - District 3S' as time_slot,
    'UnmappedDistrictDSM_3S' as job_name,
    'District Mapping - 3S Variant' as purpose,
    'ENABLED' as status,
    'District Level' as hierarchy,
    '3S Variant' as variant
UNION ALL
SELECT 
    '9:10 AM - DSM Not Submitted' as time_slot,
    'GenerateDailyEmailTerritoryManagementRecordNotSubmittedDSM' as job_name,
    'DSM Submission Check' as purpose,
    'ENABLED' as status,
    'Submission' as hierarchy,
    'Main' as variant
UNION ALL
SELECT 
    '9:20 AM - SM Not Approved' as time_slot,
    'GenerateDailyEmailTerritoryManagementRecordNotApprovedSM' as job_name,
    'SM Approval Check' as purpose,
    'ENABLED' as status,
    'Approval 1' as hierarchy,
    'Main' as variant
UNION ALL
SELECT 
    '9:30 AM - BUH Not Approved' as time_slot,
    'GenerateDailyEmailTerritoryManagementRecordNotApprovedBUH' as job_name,
    'BUH Final Approval Check' as purpose,
    'ENABLED' as status,
    'Approval 2' as hierarchy,
    'Main' as variant;

-- Step 11: Manual test execution (optional - for testing)
COMMENT ON PROCEDURE SP_UnmappedRegionSM_3S() IS 
'Unmapped Region SM 3S Email Job
Purpose: Daily email notifications for unmapped regions in Sales Manager districts - 3S variant
Schedule: Daily at 9:00 AM
Parameters: Culture=en-GB, CompanyId=1, WorkflowCode=000001
Original SQL Server Job: UnmappedRegionSM_3S
Procedure: Sp_PharmaCRM_GenerateDailyEmailUnmappedRegionSMDistrict
Variant: 3S Version (ENABLED variant - original region job was disabled)
Hierarchy: Region Level (Highest mapping level)
Purpose: Active region mapping notifications through 3S variant
Note: This is the enabled version that replaces the original disabled region job';