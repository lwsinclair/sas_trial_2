%include 'base_macros.sas';
%include 'bonus_macros.sas';

%macro process_pipeline(input, output);
    %filter_high_salary(&input, temp1);
    %add_bonus(temp1, &output);
%mend;
