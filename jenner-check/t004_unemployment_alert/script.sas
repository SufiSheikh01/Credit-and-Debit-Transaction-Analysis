/* Adapted from "Data Analysis Code.sas", Problem Statement 6:
   "How much money was collected from other banks for customers belonging
   to districts where unemployment rate for any year is greater than 2%."
   Original reads District.xlsx / New_Account.xlsx / Order.xlsx via PROC
   IMPORT from a personal cloud path; here the same three tables are
   supplied inline as DATALINES with the same key columns (District_id,
   Account_id, UnEmpNF, UnEmpNS, Bank_to, Amount) so the join, the DATA-step
   Alert derivation, and the grouped PROC SQL sum run unmodified. The
   original names this table "Order"; it is named BankOrder here so the
   bundle isn't tied to a single engine's handling of that identifier. */

data District;
  input District_id District_Name $16. UnEmpNF UnEmpNS;
  datalines;
11 North Moravia   3.2 3.5
12 South Moravia   1.1 1.4
13 Prague          1.9 2.3
14 East Bohemia    2.6 2.9
;
run;

data New_Account;
  input Account_id District_id;
  datalines;
3001 11
3002 12
3003 13
3004 14
3005 11
;
run;

data BankOrder;
  input Account_id Bank_to $ Amount;
  datalines;
3001 KOMB 1200
3003 GIBA 500
3004 CESK 2200
3005 KOMB 900
3002 GIBA 700
;
run;

proc sql;
create table BankUnEmp as
select *
from District
inner join New_Account on District.District_id = New_Account.District_id
inner join BankOrder on BankOrder.Account_id = New_Account.Account_id;
quit;
data BankUnEm;
    set BankUnEmp;
    if UnEmpNF > 2 and UnEmpNS > 2 then Alert = 'High_UnEmp_Rate';
    else  Alert = 'Unknown';
    keep District_name District_id Alert UnEmpNS UnEmpNF Bank_to Amount ;
run;

proc sql;
    create table CombinedAmounts as
    select District_Name,
           Bank_to,
           sum(Amount) as Total_Amount
    from BankUnEm
    where Alert = 'High_UnEmp_Rate'
    group by District_Name, Bank_to
    order by District_Name, Total_Amount desc;
quit;
proc sql;
select distinct District_name, Bank_to , Total_Amount
from CombinedAmounts
group by   Bank_to, Total_Amount, District_name
order by District_name;
quit;
