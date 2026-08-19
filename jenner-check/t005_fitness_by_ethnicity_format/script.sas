/* Adapted from STAT6250-01_w17-team-2_project2_data_analysis_by_YW.sas,
   Research Question 4. The original %includes the team's data_preparation.sas
   (which also defines Report_Number_Format) to build pft14_16 from
   GitHub-hosted xls workbooks; this bundle substitutes a small inline sample
   of pft14_16 shaped like the real PFT ResearchFile schema (report_number
   coding one ethnicity subgroup per row) plus the PROC FORMAT the original
   %includes, and keeps the PROC MEANS step and its CLASS/WHERE/FORMAT/LABEL
   statements exactly as the author wrote them.
*/

proc format;
    value Report_Number_Format
	    3 = 'African Americans'
	    4 = 'American Indian'
	    5 = 'Asians'
	    6 = 'Filipino'
	    7 = 'Hispanic'
	    8 = 'Native Hawaiian'
	    9 = 'White'
	    10 = 'Two or more races'
    ;
run;

data pft14_16;
    infile datalines dsd dlm='09'x;
    input ccode dcode scode Report_Number perc5c perc7c perc9c;
    datalines;
1	10017	109835	3	14.2	18.9	20.1
1	10017	109835	4	7.5	9.8	10.2
1	10017	109835	5	6.1	8.0	8.9
1	10017	109835	6	9.4	12.1	13.0
1	10017	109835	7	16.8	21.3	22.7
1	10017	109835	8	5.9	7.7	8.1
1	10017	109835	9	8.0	10.5	11.0
1	10017	109835	19	11.2	14.6	15.5
;

title1
"Research Question 4: What is correlationship between student's ethnicity and their physical fitness level? "
;

title2
"Rationale: This should help identify ethnicity impact for students in CA K-12 publich schools.So that we know if there is a correlationship between ethnicity and student fitness level."
;

footnote1
"From the result, we can see that in general group 7, which is Hispanic, have more percent of students who are at a higher health risk."
;

footnote2
"From the result, we can see that group 4, which is American Indian, in general have heathier students."
;

*
Methodology: Use Proc means procedure and identify the variables to compare
the values.
;

proc means data = pft14_16 mean maxdec=2;
		class Report_Number;
		where Report_Number in (3,4,5,6,7,8,9,19);
		var perc5c perc7c perc9c;
		label Perc5c = 'percentage of Grade 5 students in high risk zone'
              Perc7c = 'percentage of Grade 7 students in high risk zone'
              Perc9c = 'percentage of Grade 9 students in high risk zone'
          ;
		format Report_Number Report_Number_Format.;
run;

title;
footnote;
