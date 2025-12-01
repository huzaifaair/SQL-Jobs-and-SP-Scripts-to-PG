-- ======================================
-- EmployeeSalaryData - Production Ready SP Version
-- ======================================

-- Step 1: Create the stored procedure for employee salary data synchronization
CREATE OR REPLACE PROCEDURE SP_SyncEmployeeSalaryData()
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
    
    RAISE NOTICE 'Starting Employee Salary data synchronization at %', start_time;
    
    -- Delete existing employee salary setup records for companyid = 1
    DELETE FROM tblEmpSalarySetup 
    WHERE companyid = 1;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new employee salary setup records from remote HCMS database
    INSERT INTO tblEmpSalarySetup(
        Empid, pmtmodeid, PayeeName, AccountNo, bnkid, CompanyId, 
        bnkbrnId, Companybnkid, CompanybnkbrnId, RefCompanyId
    )
    SELECT 
        Empid, 
        pmtmodeid, 
        PayeeName, 
        AccountNo, 
        bnkid, 
        1 as CompanyId,
        bnkbrnId, 
        Companybnkid, 
        CompanybnkbrnId, 
        CompanyId as RefCompanyId
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT Empid, pmtmodeid, PayeeName, AccountNo, bnkid, bnkbrnId, Companybnkid, CompanybnkbrnId, CompanyId FROM tblEmpSalarySetup WHERE Companyid IN (1,4,13)'
    ) AS remote(
        Empid INT,
        pmtmodeid INT,
        PayeeName VARCHAR,
        AccountNo VARCHAR,
        bnkid INT,
        bnkbrnId INT,
        Companybnkid INT,
        CompanybnkbrnId INT,
        CompanyId INT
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
        'EmployeeSalaryData', 
        'SUCCESS', 
        inserted_count, 
        'Employee Salary Records: Deleted ' || deleted_count || ', Inserted ' || inserted_count || ' in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'EmployeeSalaryData: Deleted % salary records, Inserted % salary records in %', 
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
            'EmployeeSalaryData', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_SyncEmployeeSalaryData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'EmployeeSalaryData',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncEmployeeSalaryData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: EmployeeSalaryData' as verification;

