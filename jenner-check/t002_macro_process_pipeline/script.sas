/* macros/combined_macros.sas defines %process_pipeline, which chains the two
   library macros from base_macros.sas and bonus_macros.sas:
     %filter_high_salary(input, output)  -> keeps rows where salary > &threshold
     %add_bonus(input, output)           -> adds bonus = salary * &bonus_rate
   This bundle exercises the macro library on its own with a small mock
   employees table so the parameterized macros, the &threshold / &bonus_rate
   config vars, and the two-stage chain are all visible in isolation. The macro
   bodies are exactly as written in the repo. */

/* config/global.sas */
%let threshold = 3000;
%let bonus_rate = 0.1;

/* macros/base_macros.sas */
%macro filter_high_salary(input, output);
    data &output;
        set &input;
        if salary > &threshold;
    run;
%mend;

/* macros/bonus_macros.sas */
%macro add_bonus(input, output);
    data &output;
        set &input;
        bonus = salary * &bonus_rate;
    run;
%mend;

/* macros/combined_macros.sas */
%macro process_pipeline(input, output);
    %filter_high_salary(&input, temp1);
    %add_bonus(temp1, &output);
%mend;

/* small mock employee table to drive the library */
data work.staff;
    input id name $ age salary dept_id;
    datalines;
1 Alice 25 3000 1
2 Bob 28 4000 2
3 Charlie 30 2000 1
4 Dana 41 5200 3
5 Evan 36 2800 2
6 Fay 29 6100 3
;
run;

%process_pipeline(work.staff, work.result);

proc print data=work.result;
    title 'process_pipeline: salary > 3000, bonus = salary * 0.1';
run;
