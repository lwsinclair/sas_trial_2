/* Full interdependent pipeline from G3miniCodes/sas_trial_2.
   main.sas orchestrates the project via %include; this bundle inlines those
   includes in the same order so the whole dependency graph runs end-to-end:
     config/global.sas -> load_data.sas -> join_data.sas
     -> combined_macros.sas (base_macros + bonus_macros + process_pipeline)
     -> process_data.sas -> conditional_step.sas
   Only the infile paths are pointed at the bundled ./input data; every
   DATA step, the PROC SQL join, and all macro logic are unchanged. */

/* --- config/global.sas --- */
%let threshold = 3000;
%let bonus_rate = 0.1;

/* --- scripts/load_data.sas --- the two DATA steps read the repo's
   data/raw/employees.csv and departments.csv. The runner submits only the
   script, so the same rows are read inline via datalines here; the input
   statements and column shapes are unchanged from load_data.sas. --- */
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

/* --- scripts/join_data.sas --- */
proc sql;
    create table work.emp_dept as
    select a.*, b.dept_name
    from work.employees a
    left join work.departments b
    on a.dept_id = b.dept_id;
quit;

/* --- macros/base_macros.sas --- */
%macro filter_high_salary(input, output);
    data &output;
        set &input;
        if salary > &threshold;
    run;
%mend;

/* --- macros/bonus_macros.sas --- */
%macro add_bonus(input, output);
    data &output;
        set &input;
        bonus = salary * &bonus_rate;
    run;
%mend;

/* --- macros/combined_macros.sas --- */
%macro process_pipeline(input, output);
    %filter_high_salary(&input, temp1);
    %add_bonus(temp1, &output);
%mend;

/* --- scripts/process_data.sas --- */
%process_pipeline(work.emp_dept, work.final_data);

/* --- scripts/conditional_step.sas --- */
%macro conditional_filter;
    %if &threshold > 2500 %then %do;
        data work.filtered;
            set work.final_data;
            if bonus > 200;
        run;
    %end;
%mend;

%conditional_filter;

proc print data=work.filtered;
    title 'Filtered: salary > threshold, with bonus, bonus > 200';
run;

%put Execution Complete;
