data work.employees;
    infile '../data/raw/employees.csv' dlm=',' firstobs=2;
    input id name $ age salary dept_id;
run;

data work.departments;
    infile '../data/raw/departments.csv' dlm=',' firstobs=2;
    input dept_id dept_name $;
run;
