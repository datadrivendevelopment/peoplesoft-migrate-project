--update_psprojectitem_flags.sql

/* usage:
cd /D C:\Users\artisd\Documents\work\ps\app_designer_cmd_line


echo exit | sqlplus user/pass@connect @scriptname

exit | SQLPLUS /@ @


sqlplus sysadm/pwd@tnsnames_ora_entry_for_db @update_psprojectitem_flags.sql app_designer_project_name
*/

set define on

column instance new_value my_instance
select lower(sys_context('USERENV','DB_NAME')) as instance from dual;
select '&my_instance' from dual;

column schema_name new_value my_schema_name
select lower(sys_context('USERENV','CURRENT_SCHEMA')) as schema_name from dual;
select '&my_schema_name' from dual;

column execution_date_time new_value my_execution_date_time
select to_char(sysdate, 'YYYY-MM-DD_HH24-MI-SS') execution_date_time from dual;

set echo on
set define on;
set feedback on;

column directory_name new_value my_directory_name
select '&2' as directory_name from dual;
select '&my_directory_name' from dual;

--note: both dots (..) are required in the next line.
column log_file_name new_value my_log_file_name
select 'update_psprojectitem_flags-db-&my_instance-schema-&my_schema_name-time-&my_execution_date_time..lst' as log_file_name from dual;
select '&my_log_file_name' as my_log_file_name from dual;

column log_file_path new_value my_log_file_path
select '&my_directory_name\&my_log_file_name' as log_file_path from dual;
--select '&my_directory_name&my_log_file_name' as log_file_path from dual;
select '&my_log_file_path' as my_log_file_path from dual;

--note, the file does get spooled even though there is no feedback that it is spooling to the correct path.
--spool &my_directory_name\update_psprojectitem_flags-db-&my_instance-schema-&my_schema_name-time-&my_execution_date_time..lst
spool &my_log_file_path

-- ---------------------------------------------------------------------
-- By:    datadrivendevelopment
-- On:    9-DEC-2026
-- For:   reset the project item flags, to:
--        upgradeaction = 0, --0 = copy item vs delete item, None, Copy Properties
--        takeaction    = 1, --1 = yes, take action on this item instead of skipping it.
--        copydone      = 0  --0 = no, the item has not been copied or deleted yet.
-- -----------------------------------------------------------------------

-- get start time
select systimestamp start_time from dual;

--sqlplus set commands and parameters
--set define off; - turning this off will prevent the substitution variables from being used.
set define on;
set echo on
set feedback on;
-- set the width of numbers to display the entire cc_id
set numwidth 20
--set linesize 120
set linesize 999
set pagesize 50000
set timing on;

--trim the trailing spaces on the output of sql queries to keep the output files much smaller
set trimspool on
set trimout on

--execute dbms_output.enable(200000);
set serveroutput on

--enable unlimited file size
exec dbms_output.enable(buffer_size => NULL);



select * 
from psprojectitem
where projectname = '&&1';


update psprojectitem
set upgradeaction = 0, --0 = copy item 
    takeaction    = 1, --1 = yes
    copydone      = 0  --0 = no
where projectname = '&&1';



select * 
from psprojectitem
where projectname = '&&1';


-- get finish time
select systimestamp finish_time from dual;

--rollback;
commit;

spool off;

exit

