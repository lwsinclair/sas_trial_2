proc export data=work.filtered
    outfile='../data/processed/final_output.csv'
    dbms=csv
    replace;
run;
