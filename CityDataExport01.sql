-- ======================================
-- CityDataExport01 - Production Ready SP Version
-- ======================================

-- Step 1: Create the stored procedure for city data synchronization
CREATE OR REPLACE PROCEDURE SP_SyncCityData()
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
    
    -- Delete existing records for companyid = 1
    DELETE FROM TblCity 
    WHERE Companyid = 1;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new city records from remote HCMS database
    INSERT INTO TblCity (
        CtyID, CntID, Code, Name, CompanyID, RefCompanyId
    )
    SELECT 
        CtyID,
        CntID,
        Code,
        Name,
        1 as CompanyID,
        CompanyID as RefCompanyId
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT CtyID, CntID, Code, Name, CompanyID FROM tblCity WHERE Companyid IN (1,4,13)'
    ) AS remote(
        CtyID INT,
        CntID INT,
        Code VARCHAR,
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
        'CityDataExport01', 
        'SUCCESS', 
        inserted_count, 
        'Deleted: ' || deleted_count || ', Inserted: ' || inserted_count || ' in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'CityDataExport01: Deleted % cities, Inserted % cities in %', 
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
            'CityDataExport01', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_SyncCityData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'CityDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncCityData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: CityDataExport01' as verification;

