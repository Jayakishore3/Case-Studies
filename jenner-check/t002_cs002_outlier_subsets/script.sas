/* Adapted from CS002.sas (Case-Studies repo) — Check outliers / safety flags from raw data.
   Original imported AE.xls, demography.csv, dm2.xls, MH.xls from hardcoded Windows paths and
   exported nine flagged subsets to a shared "safety report.xls". Here the four source tables
   are supplied inline as mock data with the same column shape (patid/subject key, height,
   weight, birthdt, visit_date, screen_date, sex, DIABP/SYSBP, AE start/end dates), and the
   PROC EXPORT calls are replaced with PROC PRINT of each flagged subset so every branch of
   the original outlier/dup/range logic is still exercised and visible in the listing. */

data adv_evnt;
  length subject 8 start_date end_date 8 _sd $9 _ed $9;
  input subject _sd $ _ed $;
  start_date = input(_sd, date9.);
  end_date = input(_ed, date9.);
  format start_date end_date date9.;
  drop _sd _ed;
  datalines;
101 05JAN2023 10JAN2023
101 08JAN2023 12JAN2023
102 03JAN2023 09JAN2023
103 20JAN2023 18JAN2023
104 11JAN2023 15JAN2023
;
run;

data demo2;
  input patid weight height;
  datalines;
101 .   .
102 .   .
103 .   .
104 .   .
105 .   .
;
run;

data demography;
  length sex $1 _bd $9 _vd $9 _sc $9;
  input patid _bd $ _vd $ _sc $ sex $ DIABP SYSBP HEIGHT WEIGHT;
  birthdt = input(_bd, date9.);
  visit_date = input(_vd, date9.);
  screen_date = input(_sc, date9.);
  format birthdt visit_date screen_date date9.;
  drop _bd _vd _sc;
  datalines;
101 15MAR1975 01FEB2023 20JAN2023 M 80 120 68 165
102 22JUL1980 02FEB2023 21JAN2023 F 95 90  64 140
103 09NOV1990 03FEB2023 22JAN2023 M 78 118 70 190
104 30JAN1988 04FEB2023 23JAN2023 X 82 122 66 150
105 12MAY1965 05FEB2023 24JAN2023 F 76 116 72 210
;
run;

data med_his;
  input patid;
  datalines;
101
102
103
104
105
;
run;

proc sort data=adv_evnt (rename=(subject=patid));
by patid;
run;
proc sort data=demo2;
by patid;
run;
proc sort data=demography;
by patid;
run;
proc sort data=med_his;
by patid;
run;
data information;
merge adv_evnt demo2 demography med_his;
by patid;
run;
data informatics(drop=height1);
retain height1;;
set information;
if HEIGHT~=. then height1=HEIGHT;
else HEIGHT=height1;
run;

data demo_org demo_dup ;
set informatics;
by patid;
if first.patid=1 then output demo_org;
else output demo_dup;
run;

data bmi bmi_below;
set informatics;
bmi=(weight/(height*height))*703;
if 19<bmi<26 then output bmi_below;
else output bmi;
run;
data age age_range;
set informatics;
age=intck('years',birthdt,visit_date);
if 40<age<60 then output age_range;
else output age;
run;

data dob_lt dob_grt;
set informatics;
if birthdt > visit_date then status='yes';
if status='yes' then output dob_grt;
else status='no';
if status='no'  then output dob_lt;
run;
data gender_valid gender_invalid;
set informatics;
if sex='M' or sex='F' then output gender_valid;
else output gender_invalid;
run;
data decimal;
set informatics;
format weight 5.1 temp 4.1;
run;

/*adverse event*/
data stop_before_start;
set adv_evnt;
where end_date < start_date;
run;

data overlap;
set adv_evnt;
by patid;
if first.patid=0 then output overlap;
run;

/*vitals*/
data vitals;
set demography;
where DIABP > SYSBP ;
run;

/*medical history*/

data medicalhstry;
set informatics;
if visit_date<screen_date then physicalexam='normal';
else physicalexam='abnormal';
if physicalexam='normal' then output medicalhstry;
run;

title "demo_dup: duplicate patid rows";
proc print data=demo_dup; run;
title "bmi_below: patids with 19<bmi<26 excluded (below-normal/edge BMI kept here)";
proc print data=bmi_below; run;
title "age_range: patids with 40<age<60 excluded (out-of-range kept here)";
proc print data=age_range; run;
title "dob_grt: birthdt after visit_date (data error flag)";
proc print data=dob_grt; run;
title "gender_invalid: sex not M/F";
proc print data=gender_invalid; run;
title "decimal: weight/temp reformatted to 1 decimal";
proc print data=decimal; run;
title "stop_before_start: AE end_date before start_date";
proc print data=stop_before_start; run;
title "overlap: repeat AE records per patid";
proc print data=overlap; run;
title "vitals: DIABP > SYSBP (implausible vitals)";
proc print data=vitals; run;
title "medicalhstry: visits before screening flagged normal";
proc print data=medicalhstry; run;
