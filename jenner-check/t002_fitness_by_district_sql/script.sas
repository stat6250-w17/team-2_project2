/* Adapted from STAT6250-01_w17-team-2_project2_data_analysis_by_AS.sas,
   Research Question 1. The original %includes the team's data_preparation.sas
   to build pft_analytic_dataset from GitHub-hosted xls workbooks; this bundle
   substitutes a small inline sample of that merged dataset, shaped like the
   real PFT ResearchFile schema (Level_Number/Report_Number/Table_Number,
   ccode/dcode, Perc5a..Perc9c fitness-zone percentages), and keeps the
   PROC SQL step and its titles/footnote exactly as the author wrote them.
   Added an explicit RUN; after the DATALINES block (the source relies on
   %include's next statement to end the DATA step implicitly).
*/

data pft_analytic_dataset;
    infile datalines dsd dlm='09'x;
    input ccode dcode level_number report_number table_number line_text :$40.
          scode Perc5a Perc5b Perc5c Perc7a Perc7b Perc7c Perc9a Perc9b Perc9c;
    datalines;
1	10017	1	0	1	Aerobic Capacity	109835	65.6	25.0	9.4	50.0	33.3	16.7	51.7	31.0	17.3
1	10017	1	0	1	Aerobic Capacity	112607	68.8	21.2	10.0	53.3	30.7	16.0	53.0	30.3	16.7
1	31609	1	0	1	Aerobic Capacity	203001	72.1	19.5	8.4	60.2	28.1	11.7	58.9	29.4	11.7
1	31609	1	0	1	Aerobic Capacity	203019	70.3	20.8	8.9	55.5	31.0	13.5	54.2	31.9	13.9
1	61119	1	0	1	Aerobic Capacity	305501	63.2	27.0	9.8	49.1	34.6	16.3	52.4	32.0	15.6
;
run;

*-------------------------REPORT 1------------------------------------;
title1
'Research Question 1:  Compare the results of the six areas of physical fitness that are part of the PFT test
                       across each of the districts in Alameda county combined for year 2014-15 and 2015-16.';

title2
'Rationale: This will help identify which of the six areas is typically challenging for the student population.
				 - Aerobic Capacity
                                 - Body Composition
                                 - Abdominal Strength
                                 - Trunk Extension Strength
                                 - Upper Body Strength
                                 - Flexibility
				Grade 5,7 and 9 students who are tested are categorized as healthy(PercNa), needs improvement(PercNb) and high risk(PercNc).
                                PE programs can be fine tuned if this analysis reveals that students consistently perform below average in any one of these
                                areas.';
*Methodology: This will avg columns Perc5a,Perc5b,Perc5c, Perc7a,Perc7b,Perc7c,Perc9a,Perc9b,Perc9c for all the schools.
			     Use Report_Number = 0 ;

*-----------------------------------------------------------------------------;
footnote
"The comparison of reveals the districts that have better scores in each area. Based on these results,
 successful districts can share strategies that are helping their fitness goals in each area."
;

proc sql;
	select ccode, dcode, level_number, report_number, table_number, line_text,
               avg(Perc5a) as Grade5_Healthy_Fitness_Zone    format best12.2,
               avg(Perc5b) as Grade5_Needs_Improvement_Zone  format best12.2,
               avg(Perc5c) as Grade5_At_Risk_Zone            format best12.2,
               avg(Perc7a) as Grade7_Healthy_Fitness_Zone    format best12.2,
               avg(Perc7b) as Grade7_Needs_Improvement_Zone  format best12.2,
               avg(Perc7c) as Grade7_At_Risk_Zone            format best12.2,
               avg(Perc9a) as Grade9_Healthy_Fitness_Zone    format best12.2,
               avg(Perc9b) as Grade9_Needs_Improvement_Zone  format best12.2,
               avg(Perc9c) as Grade9_At_Risk_Zone            format best12.2
	  from pft_analytic_dataset
         where Level_number  = 1 /* indicates school level     */
           and report_number = 0 /* indicates for all students */
           and table_number  = 1 /* indicates Fitness area */
           and scode <> 0
         group by ccode, dcode, level_number, report_number, table_number, line_text
         order by ccode, dcode, level_number, report_number, table_number, line_text
;
;

quit;

/*reset title and footnote*/
title;
footnote;
