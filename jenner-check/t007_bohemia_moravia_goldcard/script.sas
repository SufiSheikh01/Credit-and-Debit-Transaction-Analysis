/* Adapted from "Data Analysis Code.sas", Problem Statement 11:
   "Can we say customers from Bohemia are the ones having more male
   customers possessing Gold cards in comparison of Moravia?"
   Original reads New_Client.xlsx / District.xlsx / New_Disposition.xlsx /
   New_Card.xlsx via PROC IMPORT from a personal cloud path, then a
   four-way PROC SQL inner join filtered to the Bohemia/Moravia regions;
   here the same four tables are supplied inline as DATALINES with the
   same join/key columns (Client_id, District_id, Disp_id, Region, Gender,
   Type) so the join, the region IN-list filter, and the two COUNT(*)
   comparisons run unmodified. */

data New_Client;
  input Client_id District_id;
  datalines;
1 11
2 12
3 15
4 16
5 11
6 12
;
run;

data District;
  input District_id District_Name $16. Region $char16.;
  datalines;
11 North Moravia   north Moravia
12 South Moravia   south Moravia
15 Central Bohemia central Bohemia
16 East Bohemia    east Bohemia
;
run;

data New_Disposition;
  input Disp_id Client_id;
  datalines;
201 1
202 2
203 3
204 4
205 5
206 6
;
run;

data New_Card;
  input Disp_id Type $ Gender $ 12-17;
  datalines;
201 GOLD    MALE
202 CLASSIC MALE
203 GOLD    MALE
204 GOLD    FEMALE
205 GOLD    MALE
206 JUNIOR  MALE
;
run;

proc sql;
create table BohemiaVsMoravia as
select District.Region, New_Card.Gender, District.District_name, New_Card.Type
from New_Client
inner join District on New_Client.District_id = District.District_id
inner join New_Disposition on New_Client.Client_id = New_Disposition.Client_id
inner join New_Card on New_Card.Disp_id = New_Disposition.Disp_id
where District.Region in ('central Bohemia', 'east Bohemia', 'west Bohemia',
'south Bohemia', 'north Bohemia','south Moravia', 'north Moravia');
quit;

proc sql;
select count(*) as MoraviaGoldCard
from BohemiaVsMoravia
where Gender = 'MALE' and Type = 'GOLD' and Region in ('south Moravia' ,'north Moravia');
quit;

proc sql;
select count(*) as BohemiaGoldCard
from BohemiaVsMoravia
where Gender = 'MALE' and Type = 'GOLD' and Region in ('central Bohemia', 'east Bohemia', 'west Bohemia',
    'south Bohemia', 'north Bohemia');
quit;
