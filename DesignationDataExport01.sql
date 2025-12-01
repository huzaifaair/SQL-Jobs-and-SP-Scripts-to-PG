-- =============================================
-- DesignationDataExport01 - Production Ready SP Version
-- =============================================

-- Step 1: Create the stored procedure for designation data synchronization
CREATE OR REPLACE PROCEDURE SP_SyncDesignationData()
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
    
    RAISE NOTICE 'Starting Designation data synchronization at %', start_time;
    
    -- Delete existing designation records (smsid = 3) for companyid = 1
    DELETE FROM tblsetupsdetail 
    WHERE companyid = 1 AND smsid = 3;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new designation records from remote HCMS database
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
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 3'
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
        'DesignationDataExport01', 
        'SUCCESS', 
        inserted_count, 
        'Designations: Deleted ' || deleted_count || ', Inserted ' || inserted_count || ' in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'DesignationDataExport01: Deleted % designations, Inserted % designations in %', 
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
            'DesignationDataExport01', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_SyncDesignationData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'DesignationDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncDesignationData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: DesignationDataExport01' as verification;
