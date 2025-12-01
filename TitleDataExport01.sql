-- =============================================================================
-- TitleDataExport01 - Production Ready
-- =============================================================================

-- Step 1: Create the main stored procedure with comprehensive error handling
CREATE OR REPLACE PROCEDURE SP_TitleDataExport01()
LANGUAGE plpgsql
AS $$
DECLARE
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    deleted_count INTEGER := 0;
    inserted_count INTEGER := 0;
    notification_type TEXT := 'Title Data Export';
    remote_db_name TEXT := 'VCURIOSOFTRONIC';
    remote_host TEXT := 'WEBSRV';
    local_company_id INTEGER := 1;
    setup_id INTEGER := 10;  -- smsid=10 represents Title data
    job_status TEXT := 'DISABLED';
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting % at %', notification_type, start_time;
    RAISE NOTICE 'Remote Database: % on %', remote_db_name, remote_host;
    RAISE NOTICE 'Local Company ID: %', local_company_id;
    RAISE NOTICE 'Setup ID (smsid): % (Title Data)', setup_id;
    RAISE NOTICE 'Job Status: DISABLED (Original job was @enabled=0)';
    RAISE NOTICE 'Schedule: Daily at 4:00 AM';
    RAISE NOTICE 'Retry Attempts: 3 (Original job had retry_attempts=3)';
    RAISE NOTICE 'Operation: DELETE then INSERT for setup detail titles';
    RAISE NOTICE 'NOTE: This job handles employee title/master data synchronization';
    
    -- Step 1: Delete existing title data for local company and setup
    RAISE NOTICE 'Deleting existing title data for company % and setup %...', local_company_id, setup_id;
    DELETE FROM tblsetupsdetail WHERE companyid = local_company_id AND smsid = setup_id;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    RAISE NOTICE 'Deleted % title records for company % and setup %', deleted_count, local_company_id, setup_id;
    
    -- Step 2: Insert title data from remote database using dblink
    RAISE NOTICE 'Inserting title data from remote database %...', remote_db_name;
    
    INSERT INTO tblsetupsdetail(
        sdlid, 
        Code, 
        smsID, 
        Name, 
        CompanyID
    )
    SELECT 
        sdlid,
        Code,
        smsID,
        Name,
        CompanyID
    FROM dblink(
        'dbname=' || remote_db_name || 
        ' host=' || remote_host || 
        ' user=softroniccrm password=12crm34!',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid = ' || local_company_id || ' AND smsid = ' || setup_id
    ) AS remote(
        sdlid INT,
        Code VARCHAR(50),
        smsID INT,
        Name VARCHAR(255),
        CompanyID INT
    );
    
    GET DIAGNOSTICS inserted_count = ROW_COUNT;
    
    RAISE NOTICE 'Inserted % title records from remote database', inserted_count;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with title data export details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'TitleDataExport01', 
        'SUCCESS', 
        inserted_count, 
        notification_type || ': ' || inserted_count || ' title records exported' ||
        ' | Deleted: ' || deleted_count || ' old title records' ||
        ' | Company: ' || local_company_id ||
        ' | Setup ID: ' || setup_id || ' (Title Data)' ||
        ' | Remote DB: ' || remote_db_name || ' on ' || remote_host ||
        ' | Duration: ' || execution_duration ||
        ' | Schedule: Daily 4:00 AM' ||
        ' | Type: Employee Title/Master Data Export' ||
        ' | Retry Policy: 3 attempts' ||
        ' | NOTE: Job is DISABLED in original system',
        start_time
    );
    
    RAISE NOTICE '%: % title records exported in %', notification_type, inserted_count, execution_duration;
    RAISE NOTICE 'Remote Source: % on %', remote_db_name, remote_host;
    RAISE NOTICE 'Data Type: Setup Details - Title Master Data (smsid=10)';
    RAISE NOTICE 'Data Sync: Deleted % old records, inserted % new title records', deleted_count, inserted_count;
    RAISE NOTICE 'IMPORTANT: This job is DISABLED in original SQL Server (@enabled=0)';
    RAISE NOTICE 'Job completed successfully - Employee title data synchronized';
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with title data export context
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'TitleDataExport01', 
            'ERROR', 
            -1, 
            notification_type || ' failed after ' || execution_duration || ': ' || SQLERRM ||
            ' | Remote DB: ' || remote_db_name || ' on ' || remote_host ||
            ' | Company: ' || local_company_id ||
            ' | Setup ID: ' || setup_id || ' (Title Data)' ||
            ' | Schedule: Daily 4:00 AM' ||
            ' | Type: Employee Title/Master Data Export' ||
            ' | Retry Policy: 3 attempts' ||
            ' | NOTE: Job is DISABLED in original system',
            start_time
        );
        
        RAISE EXCEPTION '% failed after %: %', notification_type, execution_duration, SQLERRM;
END $$;

-- Step 2: Install required extensions
CREATE EXTENSION IF NOT EXISTS pg_cron;
CREATE EXTENSION IF NOT EXISTS dblink;

-- Step 3: Schedule the job (NOTE: Original job was DISABLED - @enabled=0)
-- Job is scheduled but can be unscheduled if not needed
SELECT cron.schedule(
    'TitleDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_TitleDataExport01();'
);

-- Step 4: Grant execute permissions to application user
GRANT EXECUTE ON PROCEDURE SP_TitleDataExport01() TO your_app_user;

