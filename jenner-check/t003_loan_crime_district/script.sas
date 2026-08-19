/* Adapted from "Data Analysis Code.sas", Problem Statement 5:
   "Are we providing loans to members belonging to district where committed
   crimes are more than 6000 for code 95, if yes then provide the number of
   loans per district?"
   Original reads District.xlsx / New_Account.xlsx / Loan.xlsx via PROC
   IMPORT from a personal cloud path, where CrimeNinefive arrives as a
   character column that gets INPUT()-converted to numeric inside the SQL
   SELECT and filtered with HAVING on the computed alias; here the same
   three tables are supplied inline as DATALINES so that join, the
   character-to-numeric INPUT() cast, and the HAVING-on-alias run as
   intended. Per SAS 9.4 PROC SQL rules a HAVING clause referencing a
   SELECT-computed alias needs the CALCULATED keyword (SAS documentation:
   "SQL Procedure: CALCULATED Keyword", SAS 9.4 SQL Procedure User's
   Guide); the original omits it, so CALCULATED is added here to run the
   same aggregation the author intended. */

data District;
  input District_id District_Name $16. CrimeNinefive $6.;
  datalines;
11 North Moravia   7100
12 South Moravia   5300
13 Prague          8200
14 East Bohemia    4100
;
run;

data New_Account;
  input Account_id District_id;
  datalines;
2001 11
2002 12
2003 13
2004 14
2005 11
;
run;

data Loan;
  input Account_id Amount Status $;
  datalines;
2001 12000 A
2003 8600  D
2005 15000 C
2002 5000  A
;
run;

proc sql;
create table Loan1 as
select *
from District
inner join New_Account
on District.District_id=New_Account.District_id
inner join Loan
on Loan.Account_id=New_Account.Account_id;
quit;

proc sql;
create table Loan2 as
select  input(CrimeNinefive, 8.) as Crime95 , District_Name ,Amount
from Loan1
Having calculated Crime95 > 6000;
quit;
proc sql;
select count(*) as LoanCount
from Loan2
where Crime95 > 6000;
quit;
proc sql;
create table Loan_per_district as
select  District_Name ,Sum(Amount) as Total_Loan
from Loan2
group by District_Name;
quit;
proc sql;
select *
from Loan_per_district;
quit;
