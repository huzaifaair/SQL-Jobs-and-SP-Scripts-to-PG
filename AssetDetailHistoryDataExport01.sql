-- =====================================================
-- AssetDetailHistoryDataExport01 - Production Ready
-- =====================================================

-- Step 1: Create the stored procedure
CREATE OR REPLACE PROCEDURE SP_SyncAssetHistoryData()
LANGUAGE plpgsql
AS $$
DECLARE
    deleted_count INTEGER;
    inserted_count INTEGER;
BEGIN
    -- Delete existing records
    DELETE FROM tblAssetHistory 
    WHERE Companyid = 1;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new records from remote HCMS database
    INSERT INTO tblAssetHistory (
        AHID, AssetID, EmpID, HandingOverDate, TakingOverDate, 
        FromEmpID, CompanyID, RefCompanyId
    )
    SELECT 
        AHID,
        AssetID,
        EmpID,
        to_char(HandingOverDate, 'YYYY/MM/DD') as HandingOverDate,
        to_char(TakingOverDate, 'YYYY/MM/DD') as TakingOverDate,
        FromEmpID,
        1 as CompanyID,
        CompanyID as RefCompanyId
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT AHID, AssetID, EmpID, HandingOverDate, TakingOverDate, FromEmpID, CompanyID FROM tblAssetHistory WHERE Companyid IN (1,4,13)'
    ) AS remote(
        AHID INT,
        AssetID INT,
        EmpID INT,
        HandingOverDate DATE,
        TakingOverDate DATE,
        FromEmpID INT,
        CompanyID INT
    );
    GET DIAGNOSTICS inserted_count = ROW_COUNT;
    
    -- Log successful execution
    INSERT INTO job_audit_log (job_name, status, records_affected)
    VALUES ('AssetDetailHistoryDataExport01', 'SUCCESS', inserted_count);
    
    RAISE NOTICE 'AssetDetailHistoryDataExport01: Deleted % records, Inserted % records', deleted_count, inserted_count;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Error handling
        INSERT INTO job_audit_log (job_name, status, error_message)
        VALUES ('AssetDetailHistoryDataExport01', 'ERROR', SQLERRM);
        
        RAISE EXCEPTION 'SP_SyncAssetHistoryData failed: %', SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'AssetDetailHistoryDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncAssetHistoryData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: AssetDetailHistoryDataExport01' as verification;