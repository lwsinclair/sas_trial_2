%macro filter_high_salary(input, output);
    data &output;
        set &input;
        if salary > &threshold;
    run;
%mend;
