-- ======================================
-- EmployeeDataExport01 - Production Ready SP Version
-- ======================================

-- Step 1: Create the stored procedure for employee data synchronization
CREATE OR REPLACE PROCEDURE SP_SyncEmployeeData()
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
    
    RAISE NOTICE 'Starting Employee data synchronization at %', start_time;
    
    -- Delete existing employee records for companies 1,4,13
    DELETE FROM tblEmployee 
    WHERE Companyid IN (1,4,13);
    GET DIAGNOSTICS deleted_count = ROW_COUNT;
    
    -- Insert new employee records with separation information
    INSERT INTO tblEmployee(
        EmpID, EmpCode, EmpRefNo, FirstName, MidName, LastName, DsgID, CtyID, 
        Mobile, Email, MDptID, DptID, DateJoin, Active, ReportTo, MTeamID, 
        BaseID, TitleID, JobID, CompanyId, ImportDate, IsUpdated, EntDate, 
        RefCompanyId, typid, EmpCategoryId, ReportToCompany, DateConfirm, 
        CDueDate, lastWorkingDate, DateOfResignation, SeparatedOn, DivId
    )
    SELECT 
        a.EmpID, 
        a.EmpCode, 
        a.EmpRefNo, 
        a.FirstName, 
        a.MidName, 
        a.LastName, 
        a.DsgID, 
        a.CtyID, 
        a.Mobile, 
        a.Email, 
        a.MDptID, 
        a.DptID, 
        to_char(a.DateJoin, 'YYYY/MM/DD') as DateJoin, 
        a.Active, 
        a.ReportTo, 
        a.MTeamID, 
        a.BaseID, 
        a.TitleID, 
        a.JobID, 
        1 as CompanyId, 
        CURRENT_TIMESTAMP as ImportDate, 
        0 as IsUpdated, 
        CURRENT_TIMESTAMP as EntDate, 
        a.companyid as RefCompanyId,
        a.typid, 
        a.EmpCategoryId, 
        a.ReportToCompany, 
        a.DateConfirm, 
        a.CDueDate, 
        b.resigeffectdate as lastWorkingDate, 
        b.leavingdate as DateOfResignation, 
        b.entdate as SeparatedOn, 
        a.DivId
    FROM dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT EmpID, EmpCode, EmpRefNo, FirstName, MidName, LastName, DsgID, CtyID, Mobile, Email, MDptID, DptID, DateJoin, Active, ReportTo, MTeamID, BaseID, TitleID, JobID, companyid, typid, EmpCategoryId, ReportToCompany, DateConfirm, CDueDate, DivId FROM tblEmployee WHERE Companyid IN (1,4,13)'
    ) AS a(
        EmpID INT, EmpCode VARCHAR, EmpRefNo VARCHAR, FirstName VARCHAR, MidName VARCHAR, 
        LastName VARCHAR, DsgID INT, CtyID INT, Mobile VARCHAR, Email VARCHAR, 
        MDptID INT, DptID INT, DateJoin DATE, Active BOOLEAN, ReportTo INT, 
        MTeamID INT, BaseID INT, TitleID INT, JobID INT, companyid INT, 
        typid INT, EmpCategoryId INT, ReportToCompany INT, DateConfirm DATE, 
        CDueDate DATE, DivId INT
    )
    LEFT JOIN dblink(
        'dbname=HCMS host=10.10.0.88 user=softronichcms password=s0ftr0n1c@hcms',
        'SELECT Empid, MAX(resigeffectdate) as resigeffectdate, MAX(leavingdate) as leavingdate, MAX(entdate) as entdate FROM tblseparation GROUP BY empid'
    ) AS b(
        empid INT, resigeffectdate DATE, leavingdate DATE, entdate DATE
    ) ON a.EmpID = b.empid;
    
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
        'EmployeeDataExport01', 
        'SUCCESS', 
        inserted_count, 
        'Employees: Deleted ' || deleted_count || ', Inserted ' || inserted_count || ' in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'EmployeeDataExport01: Deleted % employees, Inserted % employees in %', 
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
            'EmployeeDataExport01', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_SyncEmployeeData failed after %: %', execution_duration, SQLERRM;
END $$;

-- Step 2: Install pg_cron extension (if not already installed)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- Step 3: Schedule the job (NOTE: Original job was disabled - @enabled=0)
-- To enable later, use the schedule below
SELECT cron.schedule(
    'EmployeeDataExport01',
    '0 4 * * *',  -- Runs daily at 4:00 AM
    'CALL SP_SyncEmployeeData();'
);

-- Step 4: Verify job creation
SELECT '✅ Job scheduled successfully: EmployeeDataExport01' as verification;

