/* Adapted from "Data Analysis Code.sas", Problem Statements 8 & 9:
   "Create profile of customers... for the status of loan payment, there
   will be 4 categories" and the AverageSalary-vs-Status breakdown.
   Original builds Loan2 from a District/New_Account/Loan PROC SQL join
   (Loan1) read via PROC IMPORT from a personal cloud path; here Loan2 is
   supplied directly inline as DATALINES with the same columns (Status,
   UnEmpNS, UnEmpNF, AverageSalary) so the chained DATA-step recodes
   (Message, Alert, Alert again) and the four COUNT(*) breakdowns run
   unmodified. */

data Loan2;
  input District_id Account_id UnEmpNS UnEmpNF Status $ AverageSalary;
  datalines;
11 2001 3.5 3.2 A 11200
12 2002 1.4 1.1 B 8600
13 2003 2.3 1.9 C 9700
14 2004 2.9 2.6 D 7400
11 2005 1.2 1.0 A 12500
12 2006 3.1 2.8 D 6300
;
run;

data Loan2;
  set Loan2;
  if Status = 'A' then Message = 'Paid';
  else if Status = 'B' then Message = 'NotPaid';
  else if Status = 'C' then Message = 'Running';
  else if Status = 'D' then Message = 'Debt';
run;
data Loan2;
  set Loan2;
  if UnEmpNS > 2 or UnEmpNS > 2 then Alert = 'High';
  else if UnEmpNF < 2 or UnEmpNS < 2 then Alert = 'Low';
  else  Alert = 'Unknown';
run;
proc sql;
    select count(*) as Paid
    from Loan2
    where Status = 'A' and Message = 'Paid';
quit;
proc sql;
    select count(*) as NotPaid
    from Loan2
    where Status = 'B' ;
quit;
proc sql;
    select count(*) as Running
    from Loan2
    where Status = 'C' ;
quit;
proc sql;
    select count(*) as Debt
    from Loan2
    where Status = 'D' ;
quit;

data Loan2;
  set Loan2;
  if AverageSalary > 10000 then Alert = 'HSal';
  else if AverageSalary <= 10000  then Alert = 'LSal';
  else  Alert = 'Unknown';
run;
proc sql;
    select count(*) as HighSalary
    from Loan2
    where AverageSalary > 10000 and Status = 'A';
quit;

proc sql;
    select count(*) as LowSalary
    from Loan2
    where AverageSalary <= 10000 and Status = 'A' ;
quit;
