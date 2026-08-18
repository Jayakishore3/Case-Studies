/* Adapted from cs001.sas (Case-Studies repo) — Dataset creation and Listing generation
   (Task1 + Task2 of the original script). Original read demography.csv / visit.xls via
   hardcoded Windows paths and wrote to a OneDrive OUTPUT libname; here the two inputs are
   supplied inline as mock data with the same column shape the script expects (patid/site/
   racecd/ethnicity/sexcd/birthdt/weight/height/start_date/end_date/usubjid from
   demography.csv, pat from visit.xls), and OUTPUT is redirected to WORK via a local
   libname. The merge, PROC FORMAT, BMI computation, and PROC REPORT/COMPUTE logic are
   unchanged from the original. */

data graphics;
  length site $4 racecd 8 ethnicity 8 sexcd 8 usubjid $10;
  input patid site $ racecd ethnicity sexcd birthdt date9. height weight start_date date9. end_date date9. usubjid $;
  format birthdt start_date end_date date9.;
  datalines;
101 S001 1 1 1 15MAR1975 68 165 01JAN2023 15JAN2023 S001101
102 S001 2 2 2 22JUL1980 64 140 01JAN2023 20JAN2023 S001102
103 S002 3 1 1 09NOV1990 70 190 03JAN2023 18JAN2023 S002103
104 S002 6 2 2 30JAN1988 66 150 03JAN2023 22JAN2023 S002104
105 S003 2 1 1 12MAY1965 72 210 05JAN2023 25JAN2023 S003105
;
run;

data bmid;
  input pat;
  datalines;
101
102
103
104
105
;
run;

proc sort data=graphics (rename=(patid=pat)) nodup;
by pat;
run;
proc sort data=bmid nodup ;
by pat;
run;
data demographics;
merge graphics bmid;
run;

proc format;
value gender
1='Male'
2='Female';
run;
libname result "%sysfunc(pathname(work))";

data result.demo (keep= Subject gender bmi label="demograpgy");;
set demographics;
format sexcd gender. bmi 5.2;
rename sexcd=Gender pat=Subject;
label bmi='Body Mass Index' pat='subject';
bmi=(weight/(height*height)*703);
run;

proc print data=result.demo  noobs  ;
run;

/*Adhoc report*/
data bmi_report(keep=category bmi);
set result.demo;
length category $17.;
if bmi <= 15 then category='very underweight';
else if 16>bmi<18.4 then category='underweight';
else if 18.5>bmi<24.9 then category='normal';
else if 25>bmi<29.9 then category='overweight';
else if 30>bmi<34.9 then category='obese';
else if bmi<=35 then category='very obese';
run;

proc report data=bmi_report colwidth=60;
columns category  bmi ;
define category/display ;
define bmi/display 'BMI-range[BMI(lb/in^2)*703.1]' format=6.2;
run;

/* Task2*/

data result.demo2;
set demographics;
age=intck('year',birthdt,today());
rename site=location sexcd=sex;
run;

proc print data=result.demo2 noobs;
format sex gender.;
var age sex location;
run;
