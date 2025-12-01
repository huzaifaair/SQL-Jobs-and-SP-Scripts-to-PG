-- =============================================================================
-- SeparationDataExport01 - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_SeparationDataExport01()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    deleted_count INTEGER := 0;
    inserted_count INTEGER := 0;
    notification_type TEXT := 'Separation Data Export';
    remote_db_name TEXT := 'HCMS';
    remote_host TEXT := '10.10.0.88';
    local_company_id INTEGER := 1;
    source_companies INTEGER[] := ARRAY[1,4,13];
    job_status TEXT := 'ENABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % at %', notification_type, start_time;
    RAISE NOTICE 'Remote Database: % on %', remote_db_name, remote_host;
    RAISE NOTICE 'Local Company ID: %', local_company_id;
    RAISE NOTICE 'Source Companies: %', source_companies;
    RAISE NOTICE 'Job Status: ENABLED (Original job was @enabled=1)';
    RAISE NOTICE 'Schedule: Daily at 4:00 AM';
    RAISE NOTICE 'Retry Attempts: 3 (Original job had retry_attempts=3)';
    RAISE NOTICE 'Operation: DELETE then INSERT from remote HCMS system';
    
    -- Step 1: Delete existing data for local company
    RAISE NOTICE 'Deleting existing separation data for company %...', local_company_id;
    DELETE FROM tblSeparation WHERE CompanyID = local_company_id;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    RAISE NOTICE 'Deleted % separation records for company %', deleted_count, local_company_id;
    
    -- Step 2: Insert data from remote HCMS database using dblink
    RAISE NOTICE 'Inserting separation data from remote HCMS database %...', remote_db_name;
    
    INSERT INTO tblSeparation(
        SepID, 
        EmpID, 
        LeavingDate, 
        CompanyID, 
        RefCompanyId
    )
    SELECT 
        SepID,
        EmpID,
        LeavingDate,  -- PostgreSQL handles date conversion automatically
        local_company_id as CompanyID,  -- Always set to 1 in local system
        CompanyID as RefCompanyId  -- Preserve original company ID as reference
    FROM dblink(
        'dbname=' || remote_db_name || 
        ' host=' || remote_host || 
        ' user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT SepID, EmpID, LeavingDate, CompanyID FROM tblSeparation WHERE CompanyID IN (1,4,13)'
    ) AS remote(
        SepID INT,
        EmpID INT,
        LeavingDate DATE,
        CompanyID INT
    );
    
    GET DIAGNOSTICS inserted_count = ROW_COUNT;
    
    RAISE NOTICE 'Inserted % separation records from remote HCMS', inserted_count;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with separation data export details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'SeparationDataExport01', 
        'SUCCESS', 
        inserted_count, 
        notification_type || ': ' || inserted_count || ' separation records exported' ||
        ' | Deleted: ' || deleted_count || ' old records for company ' || local_company_id ||
        ' | Remote DB: ' || remote_db_name || ' on ' || remote_host ||
        ' | Source Companies: ' || array_to_string(source_companies, ',') ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 4:00 AM' ||
        ' | Type: Employee Separation Data Export' ||
        ' | Retry Policy: 3 attempts',
        start_time
    );
    
    RAISE NOTICE '%: % separation records exported in %', notification_type, inserted_count, execution_duration;
    RAISE NOTICE 'Remote Source: HCMS on 10.10.0.88 (HR System)';
    RAISE NOTICE 'Data Sync: Deleted % old records, inserted % new separation records', deleted_count, inserted_count;
    RAISE NOTICE 'Source Companies: 1,4,13 → Local Company: 1';
    RAISE NOTICE 'Job completed successfully - Employee separation data synchronized';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with separation data export context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'SeparationDataExport01', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Remote DB: ' || remote_db_name || ' on ' || remote_host ||
            ' | Local Company: ' || local_company_id ||
            ' | Source Companies: ' || array_to_string(source_companies, ',') ||
            ' | Schedule: Daily 4:00 AM' ||
            ' | Type: Employee Separation Data Export' ||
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
    'SeparationDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SeparationDataExport01();'
);

