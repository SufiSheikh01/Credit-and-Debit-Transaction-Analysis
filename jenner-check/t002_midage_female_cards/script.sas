/* Adapted from "Data Analysis Code.sas", Problem Statement 3:
   "How many cards are issued to mid age females?"
   Original reads New_Client.xlsx / New_Disposition.xlsx / New_Card.xlsx via
   PROC IMPORT from a personal cloud path; here the same three tables are
   supplied inline as DATALINES with the same key/join columns
   (Client_id, Disp_id, Gender, Age_levels, Type) so the three-way PROC SQL
   inner join and the COUNT(*) filter run unmodified. */

data New_client;
  input Client_id Gender $ Age_levels $ 10-21;
  datalines;
1 FEMALE MIDDLE AGED
2 MALE   MIDDLE AGED
3 FEMALE YOUNG
4 FEMALE MIDDLE AGED
5 MALE   ADULT
6 FEMALE ADULT
;
run;

data New_Disposition;
  input Disp_id Client_id;
  datalines;
101 1
102 2
103 3
104 4
105 5
106 6
;
run;

data New_Card;
  input Disp_id Type $;
  datalines;
101 GOLD
102 CLASSIC
104 JUNIOR
105 GOLD
106 CLASSIC
;
run;

proc sql;
create table Midage_Female as
select *
from New_client
inner join New_Disposition
on New_client.client_id=New_Disposition.client_id
inner join New_Card
on New_Card.Disp_id=New_Disposition.Disp_id;
quit;

proc sql;
  select count(*) as CardCount
  from Midage_Female
  where Gender = 'FEMALE' and Age_levels = 'MIDDLE AGED';
quit;
