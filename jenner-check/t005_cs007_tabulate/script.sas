/* Adapted from CS007.sas (Case-Studies repo) — Summary of Treatment via PROC TABULATE.
   Original imported trt2.csv and read a pre-existing rawdata.trt (Trt.sas7bdat) from
   hardcoded Windows paths, writing an RTF report to the same OneDrive tree. Here rawdata.trt
   and rawdata.trt2 are supplied inline as mock data with the columns the TABULATE calls read
   (Lab/sub/visit/drug for trt; trt/sex/aval/site/avisit for trt2), and OUTPUT is redirected
   to WORK with the ODS RTF destination dropped in favor of listing output. Every PROC
   TABULATE call (PCTN, PCTSUM, ROWPCTN, ROWPCTSUM, and the nested site*(trt all) table) is
   unchanged from the original. */

data rawdata_trt;
  input Lab $ sub visit drug $;
  datalines;
ALT 12 1 A
ALT 15 2 A
ALT 9  3 B
AST 20 1 A
AST 18 2 B
AST 22 3 B
;
run;

data rawdata_trt2;
  length trt $8 sex $1 site $4 avisit $8;
  input trt $ sex $ aval site $ avisit $;
  datalines;
Active   M 12 S001 Visit1
Active   F 15 S001 Visit2
Active   M 9  S002 Visit1
Placebo  F 20 S002 Visit2
Placebo  M 18 S001 Visit1
Placebo  F 22 S002 Visit2
;
run;

libname rawdata "%sysfunc(pathname(work))";
libname output "%sysfunc(pathname(work))";
data rawdata.trt; set rawdata_trt; run;
data rawdata.trt2; set rawdata_trt2; run;

data output.trt;
set rawdata.trt;
run;
title1 "Summary of treatment";
title2 "CCS007";
title3 "Generate summary reports of treatment reports by using procedure Tabulate ";
proc tabulate data=rawdata.Trt;
class Lab;
var sub;
table Lab,sub*(N mean);
label lab="Lab_Group";
run;
proc format;
value visit_fmt
1 = 'Visit1'
2 = 'Visit2'
3 = 'Visit3'
4 = 'Visit4'
5 = 'Visit5'
6 = 'Visit6'
7 = 'visit7'
;
run;


proc tabulate data=rawdata.trt;
class visit drug/style=[background=white];
var sub;
table visit*drug,sub*(n sum mean max min std);
format visit visit_fmt.;
label drug="drug1";
run;

proc tabulate data=rawdata.trt2 ;
class trt sex;
table trt all, sex='Gender(count)'*n all sex='Gender(%)'*pctn all*pctn/box="Example of using PCTN"  ;
run;


proc tabulate data=rawdata.trt2 ;
class trt sex;
var aval;
table trt all, sex='Gender(count)'*aval  all*aval sex='Gender(%)'*aval*pctsum all*aval*pctsum/box="Example of using PCTSUM"  ;
label aval='Lab_Group Result';
run;

proc tabulate data=rawdata.trt2;
class trt sex;
table trt all,sex='Gender(Count)'*n all*n sex='Gender(%)'*rowpctn all*rowpctn/box="Example of using ROWPCTN"  ;
run;

proc tabulate data=rawdata.trt2;
class trt sex;
var aval;
table trt all,sex='Gender (Count)' *aval  all*aval sex='Gender (%)'*aval*rowpctsum all*aval*rowpctsum/box="Example of using ROWPCTSUM";
label aval='Lab_Group Result';
run;

proc tabulate data=rawdata.trt2;
class trt sex site avisit;
table site*(trt all), avisit*(sex*rowpctn all*rowpctn) ;
keylabel rowpctn=" ";
run;
