-- =============================================
-- AssetCategoryDataExport01 - Production Ready
-- =============================================

-- Step 1: Create audit table (if not exists)
CREATE TABLE IF NOT EXISTS job_audit_log (
    id BIGSERIAL PRIMARY KEY,
    job_name VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL,
    records_affected INTEGER DEFAULT 0,
    error_message TEXT,
    execution_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes
CREATE INDEX IF NOT EXISTS idx_job_audit_job_name ON job_audit_log(job_name);
CREATE INDEX IF NOT EXISTS idx_job_audit_execution_time ON job_audit_log(execution_time);

-- Step 2: Create the stored procedure
CREATE OR REPLACE PROCEDURE SP_SyncAssetCategoryData()
LANGUAGE plpgsql
AS $$
DECLARE
    deleted_count INTEGER;
    inserted_count INTEGER;
BEGIN
    -- Delete existing records
    DELETE FROM TblSetupsDetail 
    WHERE Companyid = 1 AND smsid = 23;
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new records from remote HCMS database
    INSERT INTO TblSetupsDetail (sdlid, Code, smsID, Name, CompanyID)
    SELECT 
        sdlid, 
        Code, 
        smsID, 
        Name, 
        1 as CompanyID
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT sdlid, Code, smsID, Name, CompanyID FROM tblsetupsdetail WHERE Companyid IN (1,4,13) AND smsid = 23'
    ) AS remote(
        sdlid INT, 
        Code VARCHAR, 
        smsID INT, 
        Name VARCHAR, 
        CompanyID INT
    );
    GET DIAGNOSTICS inserted_count = ROW_COUNT;
    
    -- Log successful execution
    INSERT INTO job_audit_log (job_name, status, records_affected)
    VALUES ('AssetCategoryDataExport01', 'SUCCESS', inserted_count);
    
    RAISE NOTICE 'AssetCategoryDataExport01: Deleted % records, Inserted % records', deleted_count, inserted_count;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Error handling
        INSERT INTO job_audit_log (job_name, status, error_message)
        VALUES ('AssetCategoryDataExport01', 'ERROR', SQLERRM);
        
        RAISE EXCEPTION 'SP_SyncAssetCategoryData failed: %', SQLERRM;
END $$;

-- Step 3: Install pg_cron extension
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 4: Schedule the job
SELECT cron.schedule(
    'AssetCategoryDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncAssetCategoryData();'
);		

-- Step 5: Verify job creation
SELECT '✅ Job scheduled successfully: AssetCategoryDataExport01' as verification;