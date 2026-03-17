%macro conditional_filter;
    %if &threshold > 2500 %then %do;
        data work.filtered;
            set work.final_data;
            if bonus > 200;
        run;
    %end;
%mend;

%conditional_filter;
