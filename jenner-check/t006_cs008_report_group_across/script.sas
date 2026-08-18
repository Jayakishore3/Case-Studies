/* Adapted from CS008.sas (Case-Studies repo) — Summary of Medication via PROC REPORT.
   Original read a pre-existing rawdata.trtmentr (Trtmentr.sas7bdat) from a hardcoded
   Windows OneDrive libname and wrote med.rtf via ODS RTF to the same tree. Here
   rawdata.trtmentr is supplied inline as mock data with the columns the report reads
   (lab/drug/sub), and OUTPUT is redirected to WORK with the ODS RTF destination dropped
   in favor of listing output. All three PROC REPORT calls — the summarized GROUP/ACROSS
   report, the cross-tabulated drug*sub report, and the version with COMPUTE BEFORE/AFTER
   footnote text — are unchanged from the original. */

data rawdata_trtmentr;
  length lab $8 drug $8;
  input lab $ drug $ sub;
  datalines;
Aspirin   TabletA 12
Aspirin   TabletA 8
Aspirin   TabletB 15
Ibuprofen TabletA 20
Ibuprofen TabletB 18
Ibuprofen TabletB 22
;
run;

libname rawdata "%sysfunc(pathname(work))";
libname output "%sysfunc(pathname(work))";
data rawdata.trtmentr; set rawdata_trtmentr; run;

data output.Med;
set rawdata.trtmentr;
run;

proc report data=rawdata.trtmentr nowd;
title "summary medication table";
   column lab drug sub;
   define lab / group;
   define drug /group;
   define sub / across analysis sum;
   break after  lab/ summarize;
   rbreak after /summarize;
run;



proc report data=rawdata.trtmentr;
column lab drug,sub sub=total;
define lab / group;
define drug / across ;
define sub / across analysis sum;
compute after;
line '  ';
line ' ';
line "this datat belongs to phase4";
endcomp;
run;



proc report data=rawdata.trtmentr;
column lab drug,sub sub=total;
define lab / group;
define drug / across ;
define sub / across analysis sum;
compute before;
line " ";
line " ";
line "this data belongs to oncology";
line " ";
line "phase 4 trails";
line " ";
line " ";
endcomp;
compute after;
line '  ';
line ' ';
line "this datat belongs to phase4";
line " ";
line " ";
endcomp;
run;
