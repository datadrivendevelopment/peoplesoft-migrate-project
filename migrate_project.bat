
@echo off

Rem ===========================================================================
Rem Migrate Project - migrate_project.bat
Rem Written by Praj Basnet & Copyright 2008.
Rem http://peoplesoft.wikidot.com/migrate-project
Rem ===========================================================================
Rem Runs Application Designer in command line mode to:
Rem 1) Compare the project between the source and target environments
Rem 2) Copy objects from the source to the target environment
Rem 3) Re-compare the project between the source and target environments
Rem 4) Generate a build script to build the project in the target environment
Rem ===========================================================================
Rem Command Line Usage
Rem ===========================================================================
Rem
Rem migrate_project [option] [project] [username] [password] [source] [target] [sql_username] [sql_password] [sql_source_tnsnames_entry]
Rem
Rem  [option]   = COMPARE, COPY, EXPORT, EXPORT_ALL, BUILD or MIGRATE
Rem  [project]  = Application Designer Project Name
Rem  [username] = Username to access both source and target environments
Rem  [password] = Password to access both source and target environments
Rem  [source]   = Source database name
Rem  [target]   = Target database name
Rem  [sql username]              = Schema name of the peoplesoft username that owns all of the tables.  Used for creating insert statements, for objects that are not exportable via app designer.
Rem  [sql password]              = password for the schema name of the peoplesoft username that owns all of the tables.    Used for creating insert statements, for objects that are not exportable via app designer.
Rem  [sql source tnsnames entry] = tnsnames.ora entry for the schema name.    Used for creating insert statements, for objects that are not exportable via app designer.
Rem
Rem See http://peoplesoft.wikidot.com/migrate-project for more information.
Rem
Rem ===========================================================================

if "%1"=="" goto usage
if "%2"=="" goto usage
if "%3"=="" goto usage
if "%4"=="" goto usage
if "%5"=="" goto usage

Rem ===========================================================================
Rem Define Variables and Display Program Header
Rem ===========================================================================

set option=%1
set project=%2
set user=%3
set pwd=%4
set srcdb=%5
set tgtdb=%6
set sql_username=%7
set sql_password=%8
set sql_source_tnsnames_entry=%9

Rem ===========================================================================
Rem Environment Setup
Rem ===========================================================================
Rem * pside should point to the path of the pside.exe
Rem   set the explicit path to pside.exe if it's not in your window PATH variable.
Rem * compare_path is where you want to store compare reports
Rem * copy_path is where you want to store copied project files
Rem * dbtype is the database platform you are using
Rem ===========================================================================

rem set pside=pside.exe
rem set pside=D:\psft\pt\ps_home8.56\bin\client\winx86\pside.exe
rem set pside=D:\psft\pt\ps_home8.57\bin\client\winx86\pside.exe
rem set pside=D:\psft\pt\ps_home8.59\bin\client\winx86\pside.exe
set pside=D:\psft\pt\ps_home8.60\bin\client\winx86\pside.exe
set compare_path=d:\ps\compare\
set copy_path=d:\ps\copy\
set copy_logfile=%copy_path%%project%.log
set export_path=d:\ps\export\
set dbtype=ORACLE


rem rename the project export directory
rem http://stackoverflow.com/questions/17996936/batchfile-to-create-backup-and-rename-with-timestamp
rem http://stackoverflow.com/questions/4984391/cmd-line-rename-file-with-date-and-time
rem http://www.robvanderwoude.com/battech_rename.php
set YYYY=%date:~10,4%
set MM=%date:~4,2%
set DD=%date:~7,2%
set HR=%time:~0,2%
rem replace space with 0 if any <has a space in between : =0>
set HR=%Hr: =0% 
set HR=%HR: =%
set Min=%time:~3,2%
set Sec=%time:~6,2%

set stamp=%YYYY%-%MM%-%DD%_%HR%-%Min%-%Sec%
echo %stamp%
echo %export_path%%project%
echo %export_path%
rem rename %export_path%%project% %export_path%%project%-%srcdb%-%stamp%
rem move %export_path%%project% %export_path%%project%-%srcdb%-%stamp%
set export_path=%export_path%%project%-%srcdb%-%stamp%

set export_logfile=%export_path%\%project%.log

rem dir %export_path%


echo.
echo.
echo Migrate Project v1.0
echo Written by Praj Basnet
echo.

if "%1"=="COMPARE"       goto compare
if "%1"=="COPY"          goto copy
if "%1"=="EXPORT"        goto export
if "%1"=="EXPORT_ALL"    goto export_all
if "%1"=="BUILD"         goto build
if "%1"=="MIGRATE"       goto migrate
goto usage

:compare
Rem ===========================================================================
Rem Compare project between Source & Target Environments
Rem ===========================================================================

Rem Check the user has specified a target database
if "%6"=="" goto usage

echo  * Comparing %project% between %srcdb% and %tgtdb%

%pside% -HIDE -PJM %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -TD %tgtdb% -TO %user% -TP %pwd% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -CMT 1 -TGT 1 -ROD %compare_path% -CMXML 1
rem %pside% -PJM %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -TD %tgtdb% -TO %user% -TP %pwd% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -CMT 1 -TGT 1 -ROD %compare_path% -CMXML 1

echo.
echo Compare complete.
echo.

goto end

:copy
Rem ===========================================================================
Rem Copy project between Source & Target Databases
Rem ===========================================================================

Rem Check the user has specified a target database
if "%6"=="" goto usage

echo  * Copying %project% from %srcdb% to %tgtdb%

%pside% -HIDE -PJC %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -TD %tgtdb% -TO %user% -TP %pwd% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -LF %copy_logfile%

echo.
echo Copy between source and target databases complete.
echo.

goto end

:export
Rem ===========================================================================
Rem Export project to a file
Rem ===========================================================================

echo  * Creating the location: %export_path%
mkdir %export_path%

echo  * location: %export_path% created
dir %export_path%

echo  * pside: %pside%
echo  * project: %project%
echo  * export_path: %export_path%
echo  * export_path - project: %export_path%%project%
echo  * dbtype: %dbtype%
echo  * user: %user%
echo  * pwd: [hidden]
echo  * srcdb: %srcdb%


echo  * Exporting %project% as a file. It will be stored in following location: %export_logfile%

%pside% -HIDE -PJTF %project% -FP %export_path% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -LF %export_logfile%


echo.
echo Export complete.
echo.

dir %export_path%


echo.
echo changing the name of the directory is complete.
echo.

goto end

:export_all
Rem ===========================================================================
Rem Export project to a file
Rem ===========================================================================

echo  * Creating the location: %export_path%%project%
rem mkdir %export_path%%project%
mkdir %export_path%

rem echo  * location: %export_path%%project% created
echo  * location: %export_path% created
rem dir %export_path%%project%
dir %export_path%

echo  * Updating %project% to reset all project item flags. All of the items, that can be exported to a file, will be marked to be exported.

rem sqlplus sysadm/password@db_name                                              @update_psprojectitem_flags.sql %project%
rem echo  * sqlplus %sql_username%/%sql_password%@%sql_source_tnsnames_entry%    @update_psprojectitem_flags.sql %project%
rem sqlplus %sql_username%/%sql_password%@%sql_source_tnsnames_entry%            @update_psprojectitem_flags.sql %project% %export_path%%project%
echo  * Running SQL*Plus to update project flags (credentials hidden).
sqlplus %sql_username%/%sql_password%@%sql_source_tnsnames_entry%    @update_psprojectitem_flags.sql %project% %export_path%

rem echo  * pside: %pside%
rem echo  * project: %project%
rem echo  * export_path - project: %export_path%%project%
rem echo  * dbtype: %dbtype%
rem echo  * user: %user%
rem echo  * pwd: %pwd%
rem echo  * srcdb: %srcdb%
rem echo  * copy_logfile: %copy_logfile%

echo  * Exporting the project: %project% as a file. It will be stored in following location: %export_logfile%
rem %pside% -HIDE -PJTF %project% -FP %export_path% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -LF %copy_logfile%
%pside% -HIDE -PJTF %project% -FP %export_path% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -LF %export_logfile%


echo.
echo Export complete.
echo.


goto end

:build
Rem ===========================================================================
Rem Build Project
Rem ===========================================================================

echo  * Generating Build script for %project%. This will created in %Temp%

%pside% -HIDE -PJB %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %tgtdb%

echo.
echo Build complete.
echo.

goto end

:migrate

Rem ===========================================================================
Rem Step 1: Compare project between Source & Target Environments
Rem ===========================================================================

Rem Check the user has specified a target database
if "%6"=="" goto usage

echo  * Comparing %project% between %srcdb% and %tgtdb%

%pside% -HIDE -PJM %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -TD %tgtdb% -TO %user% -TP %pwd% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -CMT 1 -TGT 1 -ROD %compare_path% -CMXML 1

Rem ===========================================================================
Rem Step 2: Export project to a file
Rem **** May need to check the upgrade flags for this project. ****
Rem **** rename the project export with a timestamp, so that it does not get overwritten by subsequent exports. ****
Rem ===========================================================================

echo  * Exporting %project% as a file. It will be stored in following location: %copy_path%%project%

%pside% -HIDE -PJTF %project% -FP %export_path% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -LF %copy_logfile%

rem rename the project export directory
rem http://stackoverflow.com/questions/17996936/batchfile-to-create-backup-and-rename-with-timestamp
rem http://stackoverflow.com/questions/4984391/cmd-line-rename-file-with-date-and-time
rem http://www.robvanderwoude.com/battech_rename.php
set YYYY=%date:~10,4%
set MM=%date:~4,2%
set DD=%date:~7,2%
set HR=%time:~0,2%
rem replace space with 0 if any <has a space in between : =0>
set HR=%Hr: =0% 
set HR=%HR: =%
set Min=%time:~3,2%
set Sec=%time:~6,2%

set stamp=%YYYY%-%MM%-%DD%_%HR%-%Min%-%Sec%
move %export_path%%project% %export_path%%project%-%srcdb%-%stamp%
dir %export_path%

echo.
echo changing the name of the directory is complete.
echo.

Rem ===========================================================================
Rem Step 3: Copy project between Source & Target Environments
Rem ===========================================================================

echo  * Copying %project% from %srcdb% to %tgtdb%

%pside% -HIDE -PJC %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %srcdb% -TD %tgtdb% -TO %user% -TP %pwd% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -LF %copy_logfile%

Rem ===========================================================================
Rem Step 4: Build Project
Rem ===========================================================================

echo  * Generating Build script for %project%. This will created in %Temp%

%pside% -HIDE -PJB %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %tgtdb%

Rem ===========================================================================
Rem Step 5: Re-Compare project between Source & Target Environments
Rem ===========================================================================

echo  * Re-Comparing %project% between %tgtdb% and %srcdb%

%pside% -HIDE -PJM %project% -CT %dbtype% -CO %user% -CP %pwd% -CD %tgtdb% -TD %srcdb% -TO %user% -TP %pwd% -QUIET -AF 0 -DDL 1 -PPL 0 -CFD 0 -CFF 0 -CMT 1 -TGT 1 -ROD %compare_path% -CMXML 1

echo.
echo Copy complete. Manual steps to perform now are:
echo  * Check compare reports in %compare_path%CompareViewer.html
echo  * Build project in target environment - depending on your app designer settings
echo.

goto end

:usage
echo.
echo Incorrect Parameters. Please refer to usage below:
echo.
echo migrate_project [option] [project] [username] [password] [source] [target] [sql_username] [sql_password] [sql_source_tnsnames_entry]
echo.
echo  [option]   = COMPARE, COPY, EXPORT, EXPORT_ALL, BUILD or MIGRATE
echo  [project]  = Application Designer Project Name
echo  [username] = Username to access both source and target environments
echo  [password] = Password to access both source and target environments
echo  [source]   = Source database name
echo  [target]   = Target database name
echo  [sql_username] = Username to access the source environment via sqlplus
echo  [sql_password] = Password to access the source environment via sqlplus
echo  [sql_source_tnsnames_entry]   = Source database name as identified in tnsnames.ora
echo.
echo See http://peoplesoft.wikidot.com/migrate-project for more information.
echo.
echo ex. migrate_project COMPARE    APP_DESIGNER_PROJECT_NAME app_designer_user_name [app_designer_password] source_db_name target_db_name
echo ex. migrate_project COMPARE    TTS_UNIT                  PS                     [app_designer_password] source_db_name target_db_name
echo ex. migrate_project COMPARE    AUDIT_CLEANUP             PS                     [app_designer_password] source_db_name target_db_name
echo ex. migrate_project EXPORT     AUDIT_CLEANUP             PS                     [app_designer_password] source_db_name
echo ex. migrate_project EXPORT_ALL AUDIT_CLEANUP             PS                     [app_designer_password] source_db_name target_db_name sysadm sql_password sql_source_tnsnames_entry
:end

