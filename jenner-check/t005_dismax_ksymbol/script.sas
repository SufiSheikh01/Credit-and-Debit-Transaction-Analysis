/* Adapted from "Data Analysis Code.sas", Problem Statement 7:
   "Create profile of customers in accordance of districts where max money
   is being paid to a. Insurance b. Household c. Leasing d. Loan."
   Original reads District.xlsx / New_Account.xlsx / Order.xlsx via PROC
   IMPORT from a personal cloud path, then two LEFT JOINs grouped by
   k_symbol/District_name; here the same three tables are supplied inline
   as DATALINES so the join + GROUP BY + ORDER BY logic runs unmodified.
   The original then takes the top row per k_symbol with the undocumented
   MONOTONIC() function (not part of the published SAS 9.4 language
   reference); that row-limiting step is left out of this bundle, but the
   Dis_Max aggregate it operates on is exactly the original SQL. */

data District;
  input District_id District_Name $16.;
  datalines;
11 North Moravia
12 South Moravia
13 Prague
14 East Bohemia
;
run;

data New_Account;
  input Account_id District_id;
  datalines;
4001 11
4002 12
4003 13
4004 14
4005 11
;
run;

data Order;
  input Account_id k_symbol $ Amount;
  datalines;
4001 POJISTNE 800
4001 SIPO     1200
4002 LEASING  3000
4003 UVER     5000
4004 SIPO     900
4005 POJISTNE 1100
;
run;

proc sql;
create table Dis_Max as
select k_symbol, District_name,
       sum(Amount) as Total_Pay
from District
left join New_Account on New_Account.District_id = District.District_id
left join Order on Order.Account_id = New_account.Account_id
group by k_symbol, District_name
order by k_symbol, Total_Pay desc;
quit;

proc print data=Dis_Max noobs;
run;
