/* Adapted from "Data Analysis Code.sas", Problem Statement 1:
   "Prepare a dashboard for the Accounts doing Credit transactions from
   Moravia and Prague. Prepare the Aggregated View... Account Wise."
   Original reads New_Account.xlsx / New_Transaction.xlsx / District.xlsx via
   PROC IMPORT from a personal cloud path; here the same three tables are
   supplied inline as DATALINES with the same key columns (Account_id,
   District_id, Type, Amount, Region) so the merge + filter + PROC MEANS
   logic runs unmodified. */

data New_Account;
  input Account_id District_id;
  datalines;
1001 11
1002 12
1003 11
1004 13
1005 12
1006 14
;
run;

data New_Transaction;
  input Account_id Type $ Amount;
  datalines;
1001 CREDIT 2500
1001 CREDIT 1800
1002 DEBIT  900
1003 CREDIT 4200
1004 CREDIT 1500
1004 DEBIT  300
1005 CREDIT 700
1006 CREDIT 3300
;
run;

data District;
  input District_id @5 Region $char16.;
  datalines;
11  north Moravia
12  south Moravia
13  Prague
14  east Bohemia
;
run;

/* Sorting And Merge Data */
proc sort data=New_Account;
  by Account_id;
run;
proc sort data=New_Transaction;
  by Account_id;
run;
data Merged;
    merge New_Account (in=a) New_Transaction (in=b);
    by Account_id;
    if a and b;
run;

proc sort data=Merged;
  by District_id;
run;
proc sort data=District;
  by District_id;
run;
data Final_Merged;
    merge Merged (in=a) District (in=b);
    by District_id;
    if a and b;
run;

/* Problem Statement 1: Filter Credit transactions from Moravia and Prague */
data Credit_Transactions;
  set Final_Merged;
  where Type = 'CREDIT' and (Region = 'north Moravia' or Region = 'south Moravia' or Region = 'Prague');
run;

/* PS1.A: Account wise Aggregate */
proc sort data=Credit_Transactions;
  by Account_id;
run;
proc means data=Credit_Transactions noprint;
  by Account_id;
  var Amount;
  output out=Account_Wise_Summary(keep=Account_id Total_Amount) sum=Total_Amount;
run;

proc print data=Account_Wise_Summary noobs;
run;
