/* Adapted from CS004.sas (Case-Studies repo) — Summary of demographic tables.
   Original read a rawdata.dm libname (Dm.sas7bdat) from a hardcoded Windows OneDrive path
   and wrote demog.rtf via ODS RTF to that same path. Here dm is supplied inline as mock
   data with the same columns (arm, age, gender) the summary/transpose/freq logic reads,
   and output is redirected to WORK; the RTF ODS destination is dropped in favor of the
   PROC REPORT listing so the table is visible directly in the captured output. The
   PROC SUMMARY / TRANSPOSE / FREQ / REPORT pipeline itself is unchanged from the original. */

data dm;
  input arm age gender;
  datalines;
0 34 1
0 41 2
0 29 1
0 55 2
0 47 1
0 38 2
1 30 1
1 44 2
1 52 1
1 27 2
1 39 1
1 61 2
1 33 1
;
run;

libname newdata "%sysfunc(pathname(work))";

proc sort data=dm out=newdata.dm;
by arm;
run;
proc summary data=newdata.dm print;
class arm;
var age;
output out=one (drop=_type_ _freq_ where=(arm~=.))n= mean= std= median= q1= q3= min= max= /autoname;
run;
data two;
set one;
N=put(age_n,3.);
Mean=put(age_mean,4.1);
SD=put(age_stddev,4.1);
Median=put(age_median,4.1);
Q1=put(age_q1,4.1);
Q3=put(age_q3,4.1);
Min=put(age_min,4.1);
Max=put(age_max,4.1);
Q1_Q3=Q1||"-"||Q3;
Min_Max=Min||"-"||Max;
run;

proc transpose data=two out=result prefix=arm ;
id arm;
var n mean sd median q1 q3 min max;
run;

data age1;
input agerow$25.;
cards;
Age
;
run;
data result1;
length agerow $25. arm0 $25. arm1 $25.;
set age1 result;
if agerow ne "Age" then agerow=_name_;
drop _name_;
run;
proc freq data=newdata.dm;
table arm*gender/out=aaa;
run;

data bbb;
set aaa;
length value $25.;
value=strip((put(count,4.))||"("||strip(put(percent,5.))||"%)");
run;
proc sort data=bbb ;
by gender arm;
run;

proc transpose data=bbb out=resultg prefix=arm;
id arm;
var value;
by gender;
run;
data gender;
input genrow$25.;
cards;
Gender
;
run;
data resultg1;
set gender resultg;
if Gender=1 then genrow="Male";
if Gender=2 then genrow="Female";
drop Gender _name_;
run;

data newdata.demog;
retain frstcol;
set result1 resultg1;
frstcol=trim(genrow)||trim(agerow);
drop genrow agerow;
run;

options nodate nonumber;

proc report data=newdata.demog nowd headskip;
columns frstcol arm1 arm0;
define frstcol/"  " width=20;
define arm1/display "Active/N=7 (53.8%)"  center width=30;
define arm0/display "Placebo/N=6 (46.2%)" center width=30;
rbreak before /summarize dol;
compute after ;
line" ";
line" ";
line"______________________________________________________";
line" ";
endcomp;
compute before;
line"________________________________________________________";
line" ";
line" ";
endcomp;
title1 height =10 font="SAS Monospace" "Table 4: Demographic Characteristics";
title2 " ";
run;
