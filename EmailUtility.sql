-- ======================================
-- EmailUtility - Enhanced Production Version
-- ======================================

CREATE OR REPLACE PROCEDURE SP_ExecuteEmailUtility()
LANGUAGE plpgsql
AS $$
DECLARE
    executable_path TEXT := 'D:\Applications\EmailUtility\Debug\ElectronicApproval.EXE';
    command TEXT;
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
    file_exists BOOLEAN := FALSE;
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    RAISE NOTICE 'Starting Email Utility: % at %', executable_path, start_time;
    
    -- Check if executable exists (using PowerShell)
    BEGIN
        EXECUTE format('COPY (SELECT 1) TO PROGRAM %L', 
            'powershell.exe -Command "Test-Path ''' || executable_path || '''"') 
        INTO file_exists;
        
        IF NOT file_exists THEN
            RAISE EXCEPTION 'Executable not found: %', executable_path;
        END IF;
        
        RAISE NOTICE 'Executable verification: OK';
        
    EXCEPTION
        WHEN OTHERS THEN
            RAISE EXCEPTION 'Executable verification failed: %', SQLERRM;
    END;
    
    -- Execute the email utility
    command := executable_path;
    
    RAISE NOTICE 'Executing email utility...';
    
    EXECUTE format('COPY (SELECT 1) TO PROGRAM %L', command);
    
    -- Record end time and calculate duration
    end_time := CURRENT_TIMESTAMP;
    execution_duration := end_time - start_time;
    
    -- Log successful execution with duration
    INSERT INTO job_audit_log (
        job_name, 
        status, 
        records_affected, 
        error_message,
        execution_time
    )
    VALUES (
        'EmailUtility', 
        'SUCCESS', 
        0, 
        'Email utility executed successfully in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'EmailUtility: Completed successfully in %', execution_duration;
    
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
            'EmailUtility', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_ExecuteEmailUtility failed after %: %', execution_duration, SQLERRM;
END $$;

-- Schedule the job (same as above)
SELECT cron.schedule(
    'EmailUtility',
    '*/10 * * * *',
    'CALL SP_ExecuteEmailUtility();'
);