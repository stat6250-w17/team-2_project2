/* Adapted from STAT6250-01_w17-team-2_project2_data_analysis_by_YW.sas,
   Research Question 2. The original %includes the team's data_preparation.sas
   to build pft14_16 from GitHub-hosted xls workbooks; this bundle substitutes
   a small inline sample shaped like the real merged PFT schema (dcode,
   perc5c/perc7c/perc9c at-risk percentages) and keeps the PROC MEANS step,
   its CLASS/VAR/LABEL statements, and the research-question titles/footnotes
   exactly as the author wrote them.
*/

data pft14_16;
    infile datalines dsd dlm='09'x;
    input ccode dcode scode perc5c perc7c perc9c;
    datalines;
1	10017	109835	9.4	16.7	17.3
1	10017	112607	10.0	16.0	16.7
1	31609	203001	8.4	11.7	11.7
1	31609	203019	8.9	13.5	13.9
1	61119	305501	9.8	16.3	15.6
1	61119	305519	10.4	15.9	16.8
1	76653	410201	0.0	0.0	89.7
;

title1
"Research Question 2: What is the fitness level change across from different district?"
;

title2
"Rationale: This would help us to identify which district students have relatively better fitness performance."
;

footnote1
"From the results we can see that district 31609 has 0% of students who are in health risk."
;

footnote2
"From the resutls we can see district 76653 grade 5 and grade 7 students have 0% in the health risk zone but their grade 9 students have about 90%. Further research need to be made for this result to see why this is the case."
;
*
Note: This compares the average value of column Perc5c, Perc7c, and Perc9c within
the pft14_16 data only.
;

*
Methodology: Use Proc means procedure and identify the variables to compare the
values.
;

proc means
		data = pft14_16
		(
			rename =
			(
				perc5c = percent_G5_highrisk
				perc7c = percent_G7_highrisk
				perc9c = percent_G9_highrisk
			)
		)mean maxdec = 2
	      ;
		class dcode;
    	var percent_G5_highrisk percent_G7_highrisk percent_G9_highrisk;
     	label percent_G5_highrisk =
					'percentage of Grade 5 students in high risk zone'
              percent_G7_highrisk =
					'percentage of Grade 7 students in high risk zone'
              percent_G9_highrisk =
					'percentage of Grade 9 students in high risk zone'
          ;
run;

title;
footnote;
