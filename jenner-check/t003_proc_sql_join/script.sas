/* scripts/join_data.sas — the PROC SQL left join at the heart of the project,
   exercised on its own. load_data.sas reads the two CSVs (paths repointed to
   ./input here); join_data.sas's PROC SQL is verbatim. A PROC PRINT surfaces
   the joined employee+department table. */

/* scripts/load_data.sas — the two DATA steps read the repo's
   data/raw/employees.csv and departments.csv. The same rows are read inline
   via datalines here; the input statements and column shapes are unchanged. */
data work.employees;
    input id name $ age salary dept_id;
    datalines;
1 Alice 25 3000 1
2 Bob 28 4000 2
3 Charlie 30 2000 1
;
run;

data work.departments;
    input dept_id dept_name $;
    datalines;
1 HR
2 Engineering
;
run;

/* scripts/join_data.sas (unchanged) */
proc sql;
    create table work.emp_dept as
    select a.*, b.dept_name
    from work.employees a
    left join work.departments b
    on a.dept_id = b.dept_id;
quit;

proc print data=work.emp_dept;
    title 'emp_dept: employees left-joined to departments on dept_id';
run;
