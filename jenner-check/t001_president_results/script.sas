*	Paige Reynolds												*
*	PROJECT: Analyzing Election Results;						*
*	Data Set from: dataverse.harvard.edu						*;

ODS GRAPHICS ON ;
OPTIONS NODATE NONUMBER ORIENTATION=LANDSCAPE;

*	ACCESSING DATA;												*

*	The import statement points to the excel file in			*
*	my file directory and exports it to the work library		*;

DATA work.president;
	INFILE DATALINES DSD TRUNCOVER;
	LENGTH state $14 state_po $2 candidate $20 party_simplified $12;
	INPUT year state $ state_po $ candidate $ party_simplified $ candidatevotes totalvotes;
	writein=0; party_detailed=party_simplified; version=20210101;
	state_fips=0; state_ic=0; state_cen=0; office='US PRESIDENT';
	DATALINES;
1976,SOUTH CAROLINA,SC,"CARTER, JIMMY",DEMOCRAT,450825,802594
1976,SOUTH CAROLINA,SC,"FORD, GERALD",REPUBLICAN,346140,802594
1976,OHIO,OH,"CARTER, JIMMY",DEMOCRAT,2011621,4111873
1976,OHIO,OH,"FORD, GERALD",REPUBLICAN,2000505,4111873
1980,SOUTH CAROLINA,SC,"REAGAN, RONALD",REPUBLICAN,439277,889093
1980,SOUTH CAROLINA,SC,"CARTER, JIMMY",DEMOCRAT,427560,889093
1980,OHIO,OH,"REAGAN, RONALD",REPUBLICAN,2206545,4283603
1980,OHIO,OH,"CARTER, JIMMY",DEMOCRAT,1752414,4283603
2020,SOUTH CAROLINA,SC,"TRUMP, DONALD J.",REPUBLICAN,1385103,2513329
2020,SOUTH CAROLINA,SC,"BIDEN, JOSEPH R. JR",DEMOCRAT,1091541,2513329
2020,SOUTH CAROLINA,SC,"JORGENSEN, JO",LIBERTARIAN,27916,2513329
2020,OHIO,OH,"TRUMP, DONALD J.",REPUBLICAN,3154834,5922202
2020,OHIO,OH,"BIDEN, JOSEPH R. JR",DEMOCRAT,2679165,5922202
2020,OHIO,OH,"HAWKINS, HOWIE",OTHER,11805,5922202
2020,TEXAS,TX,"TRUMP, DONALD J.",REPUBLICAN,5890347,11315056
2020,TEXAS,TX,"BIDEN, JOSEPH R. JR",DEMOCRAT,5259126,11315056
;
run;

*	CLEANING DATA												*;

DATA president1;
	SET work.president;
	statepercent=(candidatevotes/totalvotes)*100;
	IF candidate=" " then candidate="N/A";
	FORMAT candidatevotes totalvotes comma10.;
	FORMAT statepercent 8.2;
	DROP writein party_detailed version state_po state_fips state_ic state_cen 
		office;
run;

PROC SORT DATA=work.president1;
	BY year state DESCENDING statepercent;
run;

DATA winning_party;
	SET work.president1;
	BY year state;
	IF first.state then output;
run;

DATA sc_president;
	SET work.president;
	BY year;
	statepercent=(candidatevotes/totalvotes)*100;
	IF candidate=" " then candidate="N/A";
	FORMAT candidatevotes totalvotes comma10.;
	FORMAT statepercent 8.2;
	WHERE state_po="SC";
	DROP writein party_detailed version state_po state_fips state_ic state_cen 
		office;
run;

PROC SORT DATA=work.sc_president;
	BY year DESCENDING statepercent;
run;

DATA winning_partysc;
	SET work.sc_president;
	BY year;
	IF first.year then output;
run;




*	EXPLORING DATA - FIRST 20 OBSERVATIONS						*;

PROC PRINT DATA=work.president1(OBS=20) NOOBS;
run;


PROC PRINT DATA=work.winning_party(OBS=20) NOOBS;
run;

PROC PRINT DATA=work.sc_president(OBS=20) NOOBS;
run;

PROC PRINT DATA=work.winning_partysc (OBS=20) NOOBS;
run;

*	ANALYZING AND MODELING DATA									*;

ODS NOPROCTITLE;

PROC SGPLOT DATA = work.winning_party;
	VBAR year / GROUP=party_simplified GROUPDISPLAY=CLUSTER;
	TITLE 'Political Party Results Since 1976';
RUN;

PROC FREQ DATA=work.winning_party;
	TABLES party_simplified*year / NOCUM NOROW NOPERCENT;
run;

title1 'Voter Turnout Since 1976: DEMOCRAT';
PROC MEANS DATA=work.winning_party SUM NONOBS;
	CLASS year;
	WHERE party_simplified='DEMOCRAT';
	VAR candidatevotes;
run;

title1 'Voter Turnout Since 1976: REPUBLICAN';
PROC MEANS DATA=work.winning_party SUM NONOBS;
	CLASS year;
	WHERE party_simplified='REPUBLICAN';
	VAR candidatevotes;
run;



title1 'TOTAL Trump Votes 2020';
PROC MEANS DATA=work.president1 SUM;
	WHERE SUBSTR(candidate,1,5)='TRUMP' and year=2020;
	VAR candidatevotes;
run;

title1 'TOTAL Biden Votes 2020';
PROC MEANS DATA=work.president1 SUM;
	WHERE SUBSTR(candidate,1,5)='BIDEN' and year=2020;
	VAR candidatevotes;
run;


PROC SGPLOT DATA = work.winning_partysc;
	VBAR party_simplified;
RUN;

title1 'Voter Turnout Progression';
PROC SGPLOT DATA = work.winning_partysc;
	SERIES X=year Y=totalvotes / LEGENDLABEL='Total Votes'
 MARKERS LINEATTRS = (THICKNESS = 2);
	XAXIS TYPE= DISCRETE;
run;

*	EXPORTING DATA TO PDF									*;
*	NOTE: The ODS PDF statement is listed previously		*;


ODS GRAPHICS OFF;





