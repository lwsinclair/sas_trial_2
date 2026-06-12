/* scripts/export_data.sas — the project's final stage writes the filtered
   table out to CSV with PROC EXPORT. This bundle builds the same `filtered`
   table the pipeline produces (via the repo's macros and conditional step),
   then runs export_data.sas's PROC EXPORT verbatim except the outfile path is
   made relative so the produced CSV comes back as a run artifact. */

/* config/global.sas */
%let threshold = 3000;
%let bonus_rate = 0.1;

/* source rows (the repo's employees, post-join shape) */
data work.emp_dept;
    input id name $ age salary dept_id dept_name $;
    datalines;
1 Alice 25 3000 1 HR
2 Bob 28 4000 2 Engineering
3 Charlie 30 2000 1 HR
;
run;

/* macros/base_macros.sas + bonus_macros.sas + combined_macros.sas */
%macro filter_high_salary(input, output);
    data &output;
        set &input;
        if salary > &threshold;
    run;
%mend;
%macro add_bonus(input, output);
    data &output;
        set &input;
        bonus = salary * &bonus_rate;
    run;
%mend;
%macro process_pipeline(input, output);
    %filter_high_salary(&input, temp1);
    %add_bonus(temp1, &output);
%mend;

%process_pipeline(work.emp_dept, work.final_data);

/* scripts/conditional_step.sas */
%macro conditional_filter;
    %if &threshold > 2500 %then %do;
        data work.filtered;
            set work.final_data;
            if bonus > 200;
        run;
    %end;
%mend;
%conditional_filter;

/* scripts/export_data.sas (outfile path made relative) */
proc export data=work.filtered
    outfile='./final_output.csv'
    dbms=csv
    replace;
run;
