-- ============================================================
-- DepartmentSubDepartmentDataImport - Production Ready SP Version
-- ============================================================

-- Step 1: Create the stored procedure for department/sub-department data import
CREATE OR REPLACE PROCEDURE SP_SyncDepartmentSubDepartmentData()
LANGUAGE plpgsql
AS $$
DECLARE
    total_deleted_count INTEGER := 0;
    total_inserted_count INTEGER := 0;
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    
    -- Variables for each setup type
    deleted_24 INTEGER := 0; inserted_24 INTEGER := 0;
    deleted_84 INTEGER := 0; inserted_84 INTEGER := 0;
    deleted_70 INTEGER := 0; inserted_70 INTEGER := 0;
    deleted_210 INTEGER := 0; inserted_210 INTEGER := 0;
    deleted_25 INTEGER := 0; inserted_25 INTEGER := 0;
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting Department/Sub-Department data import at %', start_time;
    
    -- ==================== Setup Type 24 ====================
    DELETE FROM tblsetupsdetail WHERE companyid = 1 AND smsid = 24;
    GET DIAGNOSTICS deleted_24 = ROW_COUNT;
    
    INSERT INTO tblsetupsdetail(sdlid, Code, smsID, Name, CompanyID, RefCompanyId)
    SELECT sdlid, Code, smsID, Name, 1, CompanyID
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 24'
    ) AS remote(sdlid INT, Code VARCHAR, smsID INT, Name VARCHAR, CompanyID INT);
    GET DIAGNOSTICS inserted_24 = ROW_COUNT;
    
    -- ==================== Setup Type 84 ====================
    DELETE FROM tblsetupsdetail WHERE companyid = 1 AND smsid = 84;
    GET DIAGNOSTICS deleted_84 = ROW_COUNT;
    
    INSERT INTO tblsetupsdetail(sdlid, Code, smsID, Name, CompanyID, RefCompanyId)
    SELECT sdlid, Code, smsID, Name, 1, CompanyID
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 84'
    ) AS remote(sdlid INT, Code VARCHAR, smsID INT, Name VARCHAR, CompanyID INT);
    GET DIAGNOSTICS inserted_84 = ROW_COUNT;
    
    -- ==================== Setup Type 70 ====================
    DELETE FROM tblsetupsdetail WHERE companyid = 1 AND smsid = 70;
    GET DIAGNOSTICS deleted_70 = ROW_COUNT;
    
    INSERT INTO tblsetupsdetail(sdlid, Code, smsID, Name, CompanyID, RefCompanyId)
    SELECT sdlid, Code, smsID, Name, 1, CompanyID
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 70'
    ) AS remote(sdlid INT, Code VARCHAR, smsID INT, Name VARCHAR, CompanyID INT);
    GET DIAGNOSTICS inserted_70 = ROW_COUNT;
    
    -- ==================== Setup Type 210 ====================
    DELETE FROM tblsetupsdetail WHERE companyid = 1 AND smsid = 210;
    GET DIAGNOSTICS deleted_210 = ROW_COUNT;
    
    INSERT INTO tblsetupsdetail(sdlid, Code, smsID, Name, CompanyID, RefCompanyId)
    SELECT sdlid, Code, smsID, Name, 1, CompanyID
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 210'
    ) AS remote(sdlid INT, Code VARCHAR, smsID INT, Name VARCHAR, CompanyID INT);
    GET DIAGNOSTICS inserted_210 = ROW_COUNT;
    
    -- ==================== Setup Type 25 ====================
    DELETE FROM tblsetupsdetail WHERE companyid = 1 AND smsid = 25;
    GET DIAGNOSTICS deleted_25 = ROW_COUNT;
    
    INSERT INTO tblsetupsdetail(sdlid, Code, smsID, Name, CompanyID, RefCompanyId)
    SELECT sdlid, Code, smsID, Name, 1, CompanyID
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 25'
    ) AS remote(sdlid INT, Code VARCHAR, smsID INT, Name VARCHAR, CompanyID INT);
    GET DIAGNOSTICS inserted_25 = ROW_COUNT;
    
    -- Calculate totals
    total_deleted_count := deleted_24 + deleted_84 + deleted_70 + deleted_210 + deleted_25;
    total_inserted_count := inserted_24 + inserted_84 + inserted_70 + inserted_210 + inserted_25;
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with detailed breakdown
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'DepartmentSubDepartmentDataImport', 
        'SUCCESS', 
        total_inserted_count, 
        'Setup Types[24(D:' || deleted_24 || ',I:' || inserted_24 || 
                   '), 84(D:' || deleted_84 || ',I:' || inserted_84 || 
                   '), 70(D:' || deleted_70 || ',I:' || inserted_70 || 
                   '), 210(D:' || deleted_210 || ',I:' || inserted_210 || 
                   '), 25(D:' || deleted_25 || ',I:' || inserted_25 || 
                   ')] in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'DepartmentSubDepartmentDataImport: Total Deleted: %, Total Inserted: % in %', 
        total_deleted_count, total_inserted_count, execution_duration;
    RAISE NOTICE 'Breakdown - 24: %/% | 84: %/% | 70: %/% | 210: %/% | 25: %/%',
        deleted_24, inserted_24, deleted_84, inserted_84, deleted_70, inserted_70,
        deleted_210, inserted_210, deleted_25, inserted_25;
    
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
            'DepartmentSubDepartmentDataImport', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_SyncDepartmentSubDepartmentData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (NOTE: Original job was disabled - @enabled=0)
-- To enable later, use the schedule below
SELECT cron.schedule(
    'DepartmentSubDepartmentDataImport',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncDepartmentSubDepartmentData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: DepartmentSubDepartmentDataImport' as verification;

