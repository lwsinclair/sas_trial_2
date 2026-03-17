%macro add_bonus(input, output);
    data &output;
        set &input;
        bonus = salary * &bonus_rate;
    run;
%mend;
