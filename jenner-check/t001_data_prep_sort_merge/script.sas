/* Adapted from STAT6250-01_w17-team-2_project2_data_preparation.sas
   Original script fetches 6 xls workbooks over PROC HTTP from a GitHub raw URL
   and merges them into PFT_analytic_dataset. This bundle keeps the merge/sort
   logic exactly as written and substitutes small inline samples, shaped like
   the real PFT / Entities / Subgroups / FRPM files, for the PROC HTTP + PROC
   IMPORT steps (Jenner has no access to this repo's GitHub-hosted .xls files).
*/

/* --- sample of PFT ResearchFile 2014-15 (school-level PFT program results) --- */
data PFT14_15;
    infile datalines dsd dlm='09'x;
    input Level_Number Report_Number Table_Number Line_Number CO DIST SCHL
          Line_Text :$40. NoStud5 NoHFZ5 Perc5a Perc5b Perc5c
          NoStud7 NoHFZ7 Perc7a Perc7b Perc7c
          NoStud9 NoHFZ9 Perc9a Perc9b Perc9c ChrtNum;
    datalines;
1	0	1	1	1	10017	109835	Aerobic Capacity	64	42	65.6	25.0	9.4	72	36	50.0	33.3	16.7	58	30	51.7	31.0	17.3	0
1	0	1	1	1	10017	112607	Aerobic Capacity	80	55	68.8	21.2	10.0	75	40	53.3	30.7	16.0	66	35	53.0	30.3	16.7	0
1	14	3	1	1	10017	109835	Aerobic Capacity - Male	30	20	66.7	23.3	10.0	34	18	52.9	32.4	14.7	26	13	50.0	34.6	15.4	0
;

/* --- sample of PFT ResearchFile 2015-16 --- */
data PFT15_16;
    infile datalines dsd dlm='09'x;
    input Level_Number Report_Number Table_Number Line_Number CO DIST SCHL
          Line_Text :$40. NoStud5 NoHFZ5 Perc5a Perc5b Perc5c
          NoStud7 NoHFZ7 Perc7a Perc7b Perc7c
          NoStud9 NoHFZ9 Perc9a Perc9b Perc9c ChrtNum;
    datalines;
1	0	1	1	1	10017	109835	Aerobic Capacity	61	39	63.9	26.2	9.9	70	34	48.6	34.3	17.1	60	31	51.7	30.0	18.3	0
1	0	1	1	1	10017	112607	Aerobic Capacity	78	52	66.7	23.1	10.2	73	38	52.1	31.5	16.4	64	33	51.6	31.3	17.1	0
;

/* --- sample of 2015-16 school Entities lookup --- */
data Entities_2015_16;
    infile datalines dsd dlm='09'x;
    input ccode dcode chrtnum scode cdscode school :$40.;
    datalines;
1	10017	0	109835	1100170109835	FAME Public Charter
1	10017	0	112607	1100170112607	Envision Academy for Arts and Technology
;

/* --- sample of 2014-15 Subgroups lookup --- */
data Subgroup_2014_15;
    infile datalines dsd dlm='09'x;
    input Level_Number Report_Number Table_Number Line_Number Line_Text :$40. Table_Type :$30. Subgroup :$20.;
    datalines;
1	0	1	1	Aerobic Capacity	Physical Fitness Areas	All Students
1	14	3	1	Aerobic Capacity - Male	Gender	Male
;

/* --- sample of FRPM 2014-15 (school-level FRPM eligibility counts) --- */
data FRP14_15;
    length school_name $40 County_code $2 District_code $5 School_code $7 district_name $40;
    infile datalines dsd;
    input Academic_Year :$10. County_code :$2. District_code :$5. School_code :$7.
          County_Name :$20. district_name school_name Enrollment var21 var22;
    datalines;
2014-2015,01,10017,0109835,Alameda,Alameda County Office of Education,FAME Public Charter,1087,715,0.657774
2014-2015,01,10017,0112607,Alameda,Alameda County Office of Education,Envision Academy for Arts and Technology,640,290,0.453125
;

/* --- sample of FRPM 2015-16 --- */
data FRP15_16;
    length school_name $40 County_code $2 District_code $5 School_code $7 district_name $40;
    infile datalines dsd;
    input Academic_Year :$10. County_code :$2. District_code :$5. School_code :$7.
          County_Name :$20. district_name school_name Enrollment var21 var22;
    datalines;
2015-2016,01,10017,0109835,Alameda,Alameda County Office of Education,FAME Public Charter,1102,689,0.625227
2015-2016,01,10017,0112607,Alameda,Alameda County Office of Education,Envision Academy for Arts and Technology,655,301,0.459542
;

/* Proc Format Statement (unmodified from original) */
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

*=============================================================================
Sort and combine datasets vertically
- PFT  2014_15 is combined vertically with PFT  2015_16
- FRPM 2014_15 is combined vertically with FRPM 2015_16
==============================================================================;

/*Combine the PFT 2014-15 and 2015-16 data into a single PFT14_16 dataset */
data PFT14_16;
     set PFT14_15(IN=in1415 RENAME=(CO=ccode DIST=dcode SCHL=scode) )/* Change the names of county code, district code and school code columns */
         PFT15_16(IN=in1516 RENAME=(CO=ccode DIST=dcode SCHL=scode) )/* so they are uniform in all datasets                                    */

;

/*Combine the FRPM 2014-15 and 2015-16 data into a single FRP14_16 dataset */
data FRP14_16;
        retain school_name;
        length school_name $100;
	set FRP14_15(IN=in1415 rename=(school_name = school_name_1))
            FRP15_16(IN=in1516 rename=(school_name = school_name_2));
    /* Change datatype of county, district and school code
       so they are consistent with PFT and FRPM datasets*/
    ccode = input(County_code,2.)  ;
    dcode = input(District_code,2.);
    scode = input(School_code,2.)  ;
    if in1415=1 then school_name=school_name_1;
    if in1516=1 then school_name=school_name_2;

*==============================================================================
* The final analytics dataset combines PFT14_16 dataset with the Entities,
* Subgroups and FRPM datasets
*=============================================================================;

/* Merge or horizontally combine PFT data with Entities dataset.
   Prior to one-to-many merge, sort the PFT dataset and Entities dataset
   by the CountyCode + DistrictCode + SchoolCode which defines each 'Entity'*/

proc sort data=PFT14_16;
     by ccode dcode scode
;

proc sort data = Entities_2015_16;
     by ccode dcode scode
;

/* Combine the datasets using merge */
data PFT_analytic_dataset1; /*temp dataset to hold PFT + Entities data*/
     merge PFT14_16 Entities_2015_16(drop=ChrtNum);
     by ccode dcode scode;

/* Next Merge or horizontally combine PFT+ENtities data Subgroups dataset.
   Prior to one-to-many merge, sort the PFT+Entities dataset and Subgroups dataset
   by the CountyCode + DistrictCode + SchoolCode which defines each 'Entity'*/

proc sort data=PFT_analytic_dataset1;
	by Level_Number Report_Number Table_Number Line_Number
;

proc sort data = Subgroup_2014_15;
     by Level_Number Report_Number Table_Number Line_Number
;

/* Combine the datasets using merge */
data PFT_analytic_dataset2;
     merge PFT_analytic_dataset1 Subgroup_2014_15;
     by Level_Number Report_Number Table_Number Line_Number;

/* Next Merge or horizontally combine PFT+ENtities+Subgroups with the FRPM dataset.
   Prior to one-to-many merge, sort the PFT+Entities+Subgroups dataset and FRPM dataset
   by the CountyCode + DistrictCode + SchoolCode which defines each 'Entity'*/

proc sort data =PFT_analytic_dataset2;
     by ccode dcode scode;
;

proc sort data =FRP14_16;
     by ccode dcode scode;
;

data PFT_analytic_dataset;
     merge PFT_analytic_dataset2 FRP14_16;
     by ccode dcode scode;

proc sort
        nodupkey
        data=PFT_analytic_dataset
        out=_null_
    ;
    by ccode dcode scode level_number report_number table_number line_number
    ;

run;

proc print data=PFT_analytic_dataset;
run;

quit;
