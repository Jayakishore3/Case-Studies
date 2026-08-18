/* Adapted from CS009.sas (Case-Studies repo) — AE Summary: incidence of treatment-emergent
   adverse events by System Organ Class (SOC) and Preferred Term (PT). Original imported
   ADAE_AA.xls from a hardcoded Windows path into a shared BASE SAS libname and wrote ae.log
   to a OneDrive OUTPUT tree. Here raw.new is supplied inline as mock ADAE-shaped data (TEAE
   flag, AEBODSYS/AEDECOD terms, USUBJID, TRT01A) via a WORK libname, and OUTPUT is likewise
   redirected to WORK. The full first-line/second-line/third-line PROC FREQ + PROC TRANSPOSE
   incidence-table pipeline, including the merge into a combined SOC/PT display table, is
   unchanged from the original. */

data new;
  length USUBJID $8 TRT01A $8 AEBODSYS $40 AEDECOD $30;
  input USUBJID $ TRT01A $ TEAE AEBODSYS $ AEDECOD $;
  datalines;
SUBJ001 TRTA 1 GI Nausea
SUBJ001 TRTA 1 GI Vomiting
SUBJ002 TRTA 1 SKIN Rash
SUBJ003 TRTB 1 GI Nausea
SUBJ004 TRTB 1 CNS Headache
SUBJ005 TRTC 1 CNS Headache
SUBJ006 TRTC 1 SKIN Rash
SUBJ007 TRTA 0 GI Nausea
;
run;

libname raw "%sysfunc(pathname(work))";
data raw.new; set new; run;

data raw.new1;
set raw.new;
where TEAE  AND AEBODSYS NE '';
RUN;

proc sort data=raw.new1  nodupkey out= raw.unique dupout=raw.dup;
by USUBJID TRT01A  AEDECOD AEBODSYS;
run;

/*First line*/

proc sort data=raw.new1  NODUPKEY OUT=raw.FIRST01 ;
BY USUBJID ;
RUN;

proc freq data=raw.FIRST01 NOPRINT ;
table TRT01A /out=raw.FREQ;
run;

DATA raw.FREQ1(DROP=COUNT PERCENT);
SET raw.FREQ;
CP=put(COUNT,1.)||'('||COMPBL(put(PERCENT,5.1))||')' ;
AEBODSYS='Number of subjects with at least one adverse event';
run;

PROC TRANSPOSE DATA=raw.FREQ1 OUT=raw.FREQ2 PREFIX=TRT ;
VAR CP;
id TRT01A;
BY AEBODSYS ;
RUN;

/*Second line*/

PROC SORT DATA=raw.new1   NODUPKEY OUT=raw.SECOND01 ;
BY USUBJID TRT01A AEBODSYS AEDECOD;
RUN;
proc freq data=raw.SECOND01 NOPRINT ;
table TRT01A*AEBODSYS /out=raw.FREQ_BODSYS ;
RUN;
DATA raw.FREQ_BODSYS1 (DROP=COUNT PERCENT);
SET raw.FREQ_BODSYS;
CP=put(COUNT,3.)||'('||COMPBL(put(PERCENT,5.1))||')' ;
RUN;
PROC SORT DATA=raw.FREQ_BODSYS1 ;
BY  AEBODSYS TRT01A ;
RUN;
PROC TRANSPOSE DATA=raw.FREQ_BODSYS1  OUT=raw.FREQ_BODSYS2 PREFIX=TRT ;
VAR CP;
id TRT01A;
BY AEBODSYS;
RUN;

DATA raw.final1;
SET raw.FREQ_BODSYS1;
BY  AEBODSYS TRT01A;
IF FIRST.AEBODSYS THEN DO;
CNT=1;
END;
RUN;


/*Third line*/


proc sort data=raw.new1  NODUPKEY OUT=raw.THIRD01;
by USUBJID TRT01A AEBODSYS AEDECOD ;
run;

proc freq data=raw.THIRD01 NOPRINT ;
table TRT01A*AEBODSYS*AEDECOD /out=raw.FREQ_DECOD;
RUN;

DATA raw.FREQ_DECOD1 (DROP=COUNT PERCENT);
SET raw.FREQ_DECOD;
CP=put(COUNT,3.)||'('||COMPBL(put(PERCENT,5.1))||')' ;
RUN;
PROC SORT DATA=raw.FREQ_DECOD1 ;
BY  AEBODSYS AEDECOD;
RUN;
PROC TRANSPOSE DATA=raw.FREQ_DECOD1 OUT=raw.FREQ_DECOD2  PREFIX=TRT ;
VAR CP;
id TRT01A;
BY  AEBODSYS AEDECOD;
RUN;

/*MERGING*/


PROC SORT DATA=raw.FREQ_BODSYS1 ;
BY  AEBODSYS TRT01A;
RUN;
PROC SORT DATA=raw.FREQ_DECOD1 ;
BY  AEBODSYS TRT01A;
RUN;

data raw.merg (drop= AEBODSYS  AEDECOD);
set raw.FREQ_BODSYS1 raw.FREQ_DECOD1 ;
by  AEBODSYS TRT01A ;
if AEBODSYS ne ' '  AND AEDECOD= ' '  then aebodsys1=Aebodsys;
else AEBODSYS1="  "||AEDECOD;
RUN;


proc sort data=raw.merg;
by aebodsys1;
run;

data raw.f1;
set raw.merg;
by aebodsys1;
if first.aebodsys1 then count=1;
else count+1;
run;



proc sort data=raw.F1  OUT=raw.F2 ;
by COUNT AEBODSYS1 ;
run;

PROC TRANSPOSE DATA=raw.F2 OUT=raw.F3   PREFIX=TRT ;
VAR CP;
id TRT01A;
BY COUNT AEBODSYS1 ;
RUN;

Data raw.F4 (DROP=COUNT rename=(AEBODSYS1=AEBODSYS));
set  raw.F3;
Array TRT(3) TRTA TRTB TRTC;
do i=1 to 3;
if TRT(i)=' ' then TRT(i)='0(00.0)';
end;
drop i;
run;

libname output "%sysfunc(pathname(work))";

proc sort data=raw.freq2;
by aebodsys;
run;
proc sort data=raw.f4 out=output.ae;
by aebodsys;
run;
DATA output.ae (DROP=_NAME_);
LENGTH AEBODSYS $100. TRTA TRTB TRTC $10.;
SET raw.Freq2 raw.F4;
run;

PROC PRINT DATA=output.ae;
RUN;
