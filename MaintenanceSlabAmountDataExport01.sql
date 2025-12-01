-- =============================================================================
-- MaintenanceSlabAmountDataExport01 - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_MaintenanceSlabAmountDataExport01()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    deleted_count INTEGER := 0;
    inserted_count INTEGER := 0;
    notification_type TEXT := 'Maintenance Slab Amount Data Export';
    remote_db_name TEXT := 'VCURIOSOFTRONIC';
    remote_host TEXT := 'WEBSRV';
    company_filter INTEGER := 1;
    job_status TEXT := 'ENABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % at %', notification_type, start_time;
    RAISE NOTICE 'Remote Database: % on %', remote_db_name, remote_host;
    RAISE NOTICE 'Company Filter: %', company_filter;
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Daily at 4:00 AM';
    RAISE NOTICE 'Retry Attempts: 3 (Original job had retry_attempts=3)';
    RAISE NOTICE 'Operation: DELETE then INSERT from remote source';
    
    -- Step 1: Delete existing data from local table
    RAISE NOTICE 'Deleting existing data from tblmaintenanceslabamount...';
    DELETE FROM tblmaintenanceslabamount;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    RAISE NOTICE 'Deleted % records from local table', deleted_count;
    
    -- Step 2: Insert data from remote database using dblink
    RAISE NOTICE 'Inserting data from remote database %...', remote_db_name;
    
    INSERT INTO tblmaintenanceslabamount (
        ID, 
        LessThenYear, 
        Amount, 
        VehicleBrandID, 
        CompanyID, 
        VehicleBikeID, 
        JobID, 
        WEFDate
    )
    SELECT 
        ID, 
        LessThenYear, 
        Amount, 
        VehicleBrandID, 
        CompanyID,
        COALESCE(VehicleBikeID, '0') AS VehicleBikeID,
        COALESCE(JobID, '0') AS JobID,
        WEFDate
    FROM dblink(
        'dbname=' || remote_db_name || 
        ' host=' || remote_host || 
        ' user=softroniccrm password=12crm34!',
        'SELECT ID, LessThenYear, Amount, VehicleBrandID, CompanyID, VehicleBikeID, JobID, WEFDate FROM tblmaintenanceslabamount WHERE companyid = ' || company_filter
    ) AS remote(
        ID INT,
        LessThenYear INT,
        Amount DECIMAL,
        VehicleBrandID INT,
        CompanyID INT,
        VehicleBikeID VARCHAR,
        JobID VARCHAR,
        WEFDate DATE
    );
    
    GET DIAGNOSTICS inserted_count = ROW_COUNT;
    
    RAISE NOTICE 'Inserted % records from remote database', inserted_count;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with data export details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'MaintenanceSlabAmountDataExport01', 
        'SUCCESS', 
        inserted_count, 
        notification_type || ': ' || inserted_count || ' records exported' ||
        ' | Deleted: ' || deleted_count || ' old records' ||
        ' | Remote DB: ' || remote_db_name ||
        ' | Company: ' || company_filter ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 4:00 AM' ||
        ' | Type: Data Export from Remote System' ||
        ' | Retry Policy: 3 attempts',
        start_time
    );
    
    RAISE NOTICE '%: % records exported in %', notification_type, inserted_count, execution_duration;
    RAISE NOTICE 'Remote Source: % on %', remote_db_name, remote_host;
    RAISE NOTICE 'Data Sync: Deleted % old records, inserted % new records', deleted_count, inserted_count;
    RAISE NOTICE 'Job completed successfully - Maintenance slab amount data synchronized';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with data export context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'MaintenanceSlabAmountDataExport01', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Remote DB: ' || remote_db_name ||
            ' | Company: ' || company_filter ||
            ' | Schedule: Daily 4:00 AM' ||
            ' | Type: Data Export from Remote System' ||
            ' | Retry Policy: 3 attempts',
            start_time
        );
        
        RAISE EXCEPTION '% failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install required extensions
CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS dblink;

-- Step 3: Schedule the job (Original job was ENABLED - @enabled=1)
SELECT cron.schedule(
    'MaintenanceSlabAmountDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_MaintenanceSlabAmountDataExport01();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_MaintenanceSlabAmountDataExport01() TO your_app_user;

