%include '../config/global.sas';
%include '../macros/combined_macros.sas';

%process_pipeline(work.emp_dept, work.final_data);
