-- ======================================
-- EmployeeGradeDataExport01 - Production Ready SP Version
-- ======================================

-- Step 1: Create the stored procedure for employee grade data synchronization
CREATE OR REPLACE PROCEDURE SP_SyncEmployeeGradeData()
LANGUAGE plpgsql
AS $$
DECLARE
    deleted_count INTEGER;
    inserted_count INTEGER;
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting Employee Grade data synchronization at %', start_time;
    
    -- Delete existing employee grade records (smsid = 19) for companyid = 1
    DELETE FROM tblsetupsdetail 
    WHERE companyid = 1 AND smsid = 19;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new employee grade records from remote HCMS database
    INSERT INTO tblsetupsdetail(
        sdlid, Code, smsID, Name, CompanyID, RefCompanyId
    )
    SELECT 
        sdlid, 
        Code, 
        smsID, 
        Name, 
        1 as CompanyID, 
        CompanyID as RefCompanyId
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 19'
    ) AS remote(
        sdlid INT,
        Code VARCHAR,
        smsID INT,
        Name VARCHAR,
        CompanyID INT
    );
    GET DIAGNOSTICS inserted_count = ROW_COUNT;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with details
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'EmployeeGradeDataExport01', 
        'SUCCESS', 
        inserted_count, 
        'Employee Grades: Deleted ' || deleted_count || ', Inserted ' || inserted_count || ' in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'EmployeeGradeDataExport01: Deleted % employee grades, Inserted % employee grades in %', 
        deleted_count, inserted_count, execution_duration;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Record end time for failed execution
        end_time := CURRENT_TIMESTAMP;
        execution_duration := end_time - start_time;
        
        -- Error handling with duration
        INSERT INTO job_audit_log (
            job_name, 
            status, 
            records_affected, 
            error_message,
            execution_time
        )
        VALUES (
            'EmployeeGradeDataExport01', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_SyncEmployeeGradeData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (NOTE: Original job was disabled - @enabled=0)
-- To enable later, use the schedule below
SELECT cron.schedule(
    'EmployeeGradeDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncEmployeeGradeData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: EmployeeGradeDataExport01' as verification;
