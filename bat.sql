-- ======================================
-- bat.exe - Enhanced Production Version
-- ======================================

CREATE OR REPLACE PROCEDURE SP_ExecuteBackupBatch()
LANGUAGE plpgsql
AS $$
DECLARE
    command TEXT;
    start_time TIMESTAMP;
    end_time TIMESTAMP;
    execution_duration INTERVAL;
BEGIN
    -- Record start time
    start_time := CURRENT_TIMESTAMP;
    
    -- Set the command to execute batch file
    command := 'c:\windows\system\backs.bat';
    
    RAISE NOTICE 'Starting batch execution: % at %', command, start_time;
    
    -- Execute the batch file using COPY PROGRAM with PowerShell
    EXECUTE format('COPY (SELECT 1) TO PROGRAM %L', 'powershell.exe -File "' || command || '"');
    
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
        'bat.exe', 
        'SUCCESS', 
        0, 
        'Batch file executed successfully in ' || execution_duration,
        start_time
    );
    
    RAISE NOTICE 'bat.exe: Completed successfully in %', execution_duration;
    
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
            'bat.exe', 
            'ERROR', 
            -1, 
            'Failed after ' || execution_duration || ': ' || SQLERRM,
            start_time
        );
        
        RAISE EXCEPTION 'SP_ExecuteBackupBatch failed after %: %', execution_duration, SQLERRM;
END $$;

-- Schedule the job (same as above)
SELECT cron.schedule(
    'bat.exe',
    '44 12 * * *',
    'CALL SP_ExecuteBackupBatch();'
);