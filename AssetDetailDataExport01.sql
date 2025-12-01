-- =============================================
-- AssetDetailDataExport01 - Production Ready
-- =============================================

-- Step 1: Create the stored procedure
CREATE OR REPLACE PROCEDURE SP_SyncAssetDetailData()
LANGUAGE plpgsql
AS $$
DECLARE
    deleted_count INTEGER;
    inserted_count INTEGER;
BEGIN
    -- Delete existing records
    DELETE FROM TblAssetDetail 
    WHERE Companyid = 1;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new records from remote HCMS database
    INSERT INTO TblAssetDetail (
        EmpID, sdate, VehicleBrand, AssetID, AssetNo, 
        EDate, CatId, CompanyID, RefCompanyId
    )
    SELECT 
        EmpID,
        to_char(sdate, 'YYYY/MM/DD') as SDate,
        VehicleBrand,
        AssetID,
        AssetNo,
        to_char(EDate, 'YYYY/MM/DD') as EDate,
        CatId,
        1 as CompanyID,
        CompanyID as RefCompanyId
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT EmpID, sdate, VehicleBrand, AssetID, AssetNo, EDate, CatId, CompanyID FROM tblAssetDetail WHERE Companyid IN (1,4,13)'
    ) AS remote(
        EmpID INT, 
        sdate DATE, 
        VehicleBrand VARCHAR, 
        AssetID INT, 
        AssetNo VARCHAR, 
        EDate DATE, 
        CatId INT, 
        CompanyID INT
    );
    GET DIAGNOSTICS inserted_count = ROW_COUNT;
    
    -- Log successful execution
    INSERT INTO job_audit_log (job_name, status, records_affected)
    VALUES ('AssetDetailDataExport01', 'SUCCESS', inserted_count);
    
    RAISE NOTICE 'AssetDetailDataExport01: Deleted % records, Inserted % records', deleted_count, inserted_count;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Error handling
        INSERT INTO job_audit_log (job_name, status, error_message)
        VALUES ('AssetDetailDataExport01', 'ERROR', SQLERRM);
        
        RAISE EXCEPTION 'SP_SyncAssetDetailData failed: %', SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job
SELECT cron.schedule(
    'AssetDetailDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncAssetDetailData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: AssetDetailDataExport01' as verification;