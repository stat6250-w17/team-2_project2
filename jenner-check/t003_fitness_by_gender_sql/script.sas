/* Adapted from STAT6250-01_w17-team-2_project2_data_analysis_by_AS.sas,
   Research Question 2. Same %include-based setup as Research Question 1, but
   this query filters on report_number=14 (the gender-summary report) rather
   than report_number=0. Inline sample rows shaped like the real PFT
   ResearchFile schema stand in for the GitHub-hosted xls import; the
   PROC SQL step and its titles/footnote are unmodified.
*/

data pft_analytic_dataset;
    infile datalines dsd dlm='09'x;
    input ccode dcode level_number report_number table_number line_text :$40.
          scode Perc5a Perc5b Perc5c Perc7a Perc7b Perc7c Perc9a Perc9b Perc9c;
    datalines;
1	10017	1	14	3	Aerobic Capacity - Male	109835	66.7	23.3	10.0	52.9	32.4	14.7	50.0	34.6	15.4
1	10017	1	14	3	Aerobic Capacity - Female	109835	64.1	26.4	9.5	48.2	34.9	16.9	53.5	29.2	17.3
1	31609	1	14	3	Aerobic Capacity - Male	203001	74.5	18.0	7.5	62.9	26.4	10.7	60.1	28.5	11.4
1	31609	1	14	3	Aerobic Capacity - Female	203001	69.8	21.3	8.9	57.6	29.7	12.7	57.8	30.2	12.0
1	61119	1	14	3	Aerobic Capacity - Male	305501	65.0	26.1	8.9	51.3	33.5	15.2	54.6	31.1	14.3
1	61119	1	14	3	Aerobic Capacity - Female	305501	61.3	28.0	10.7	46.8	35.8	17.4	50.1	32.9	17.0
;

title1
'Research Question 2: Compare the results of of the PFT for the above mentioned test areas based on gender across districts for years 2014-2015
                      & 2015-2016 combined.';
title2
'Rationale: This would reveal a performance pattern for male and female students. If the results vary for male Vs. Female in any one specific district,
             it can help that district identify the reasons and modify their PE program to reduce the performance deficit.';

*Methodology: Use report_number = 14 which is a gender summary report.
              Report for each district to facilitate comparison.;

*-----------------------------------------------------------------------------;
footnote
"The difference, if any, between boys and girls PFT scores reaveals the need to refine the PE curriculum to
 reduce the gap. This deficit may be a trend across districts or might be an issue at some specific districts."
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
         where Level_number  = 1  /* indicates school level  */
           and report_number = 14 /* indicates Gender summary */
           and table_number  = 3  /* indicates gender summary */
         group by ccode, dcode, level_number, report_number, table_number, line_text
         order by ccode, dcode, level_number, report_number, table_number, line_text
;

quit;

/*reset title and footnote*/
title;
footnote;
