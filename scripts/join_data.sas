proc sql;
    create table work.emp_dept as
    select a.*, b.dept_name
    from work.employees a
    left join work.departments b
    on a.dept_id = b.dept_id;
quit;
