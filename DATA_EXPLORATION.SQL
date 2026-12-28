SELECT *, CAST('Train' AS VARCHAR(5)) AS Source INTO dbo.stg_Airline FROM dbo.Train;
INSERT dbo.stg_Airline SELECT *, 'Test' FROM dbo.test

select count(*) as total_rows from stg_Airline

---remove duplicates
select id,count(*) from stg_Airline
group by id
having count(*)>1

---missing values
select sum(case when arrival_delay_in_minutes is null then 1 else 0 end) as arrdelayend,
sum(case when gender is null then 1 else 0 end) as gendernull,
sum(case when class is null then 1 else 0 end) as noclass,
sum(case when satisfaction is null  then 1 else 0 end) as satisfactionlevels from stg_Airline

select * from stg_Airline

---rating ranging service
select min(inflight_wifi_service) as minservice,max(inflight_wifi_service) as maxservice,
sum(case when inflight_wifi_service=0 then 1 else 0 end) as nowifi from stg_airline

---categorial value check
select distinct gender, customer_type, type_of_travel,class,satisfaction from [dbo].[stg_Airline]

---missing arrival delay takes the departure delay
update [dbo].[stg_Airline] set [Arrival_Delay_in_Minutes]=Departure_Delay_in_Minutes
where [Arrival_Delay_in_Minutes] is null

---sql: create database and five tables
create table passenger
(
passenger_ID int not null primary key,
gender varchar(10) not null check (gender in ('male','female')),
age tinyint not null check(age between 1 and 110),
customer_type varchar(20) not null
)
INSERT dbo.Passenger SELECT id, Gender, Age, Customer_Type FROM dbo.stg_Airline;

create table travel(
passenger_id int not null primary key references passenger(passenger_id),
type_of_travel varchar(20) not null,
class   varchar(15) not null,
flight_distance int not null check(flight_distance >0)
)
INSERT dbo.Travel SELECT id, Type_of_Travel, Class, Flight_Distance FROM dbo.stg_Airline;

create table serviceratings(
passengerid int not null primary key references passenger(passenger_id),
inflight_wifi_service smallint null check (inflight_wifi_service between 1 and 5),
[Departure_Arrival_time_convenient] smallint null check ([Departure_Arrival_time_convenient] between 1 and 5),
[Ease_of_Online_booking]  smallint null check ([Ease_of_Online_booking] between 1 and 5), 
gate_location  smallint null check (gate_location between 1 and 5),
[Food_and_drink]  smallint null check (food_and_drink between 1 and 5),
[Online_boarding]  smallint null check ([Online_boarding] between 1 and 5),
    Seat_Comfort                    SMALLINT NULL CHECK (Seat_Comfort BETWEEN 1 AND 5),
    Inflight_Entertainment          SMALLINT NULL CHECK (Inflight_Entertainment BETWEEN 1 AND 5),
    On_Board_Service                 SMALLINT NULL CHECK (On_Board_Service BETWEEN 1 AND 5),
    Leg_Room_Service                 SMALLINT NULL CHECK (Leg_Room_Service BETWEEN 1 AND 5),
    Baggage_Handling                SMALLINT NULL CHECK (Baggage_Handling BETWEEN 1 AND 5),
    Checkin_Service                 SMALLINT NULL CHECK (Checkin_Service BETWEEN 1 AND 5),
	    Inflight_Service                SMALLINT NULL CHECK (Inflight_Service BETWEEN 1 AND 5),
    Cleanliness                    SMALLINT NULL CHECK (Cleanliness BETWEEN 1 AND 5)
);
INSERT dbo.ServiceRatings
SELECT id, NULLIF(inflight_wifi_service ,0), NULLIF([Departure_Arrival_time_convenient],0), NULLIF([Ease_of_Online_booking],0),
       NULLIF([Gate_location],0), NULLIF([Food_and_drink],0), NULLIF([Online_boarding],0),
       NULLIF(Seat_Comfort,0),  NULLIF([On_board_service],0), NULLIF( Inflight_Entertainment ,0),
       NULLIF(Leg_Room_service,0), NULLIF(Baggage_handling,0), NULLIF(Checkin_service,0),
       NULLIF(Inflight_Service,0), NULLIF(Cleanliness,0)
FROM dbo.stg_Airline;
 
CREATE TABLE dbo.FlightPerformance (
    Passenger_ID           INT NOT NULL PRIMARY KEY
        REFERENCES dbo.Passenger(Passenger_ID),
    Departure_Delay_in_Minutes INT NOT NULL CHECK (Departure_Delay_in_Minutes >= 0),
    Arrival_Delay_in_Minutes   INT NOT NULL CHECK (Arrival_Delay_in_Minutes >= 0)
)
INSERT dbo.FlightPerformance
SELECT id, [Departure_Delay_in_Minutes], CAST(ROUND([Arrival_Delay_in_Minutes],0) AS INT) FROM dbo.stg_Airline;
 
CREATE TABLE dbo.Satisfaction (
    Passenger_ID  INT NOT NULL PRIMARY KEY
        REFERENCES dbo.Passenger(Passenger_ID),
    Satisfaction VARCHAR(30) NOT NULL
        CHECK (Satisfaction IN ('satisfied','neutral or dissatisfied'))
);
INSERT dbo.Satisfaction SELECT id, Satisfaction FROM dbo.stg_Airline

select 'passenger',count(*) as noofpassenger from passenger
union all
select 'travel',count(*) as no_travel_places from travel
union all
select 'servicerating',count(*) as sc from serviceratings 
union all
select 'flightperformance',count(*) as f from FlightPerformance
union all 
select 'satisfaction',count(*) as s from Satisfaction

---ANALYSIS VIEW:
create view vw_airline as
select p.passenger_id,p.gender,p.[age],p.customer_type,
case when p.age<18 then '<18'
when p.age <= 24 then '18-24'
when p.age<= 34 then '25-34'
when p.age <=44 then '35-44'
when p.age <=54 then '45-54'
when p.age <=64 then '55-64'
else '65+'
end as agegroup,t.type_of_travel, t.class,t.flight_distance,
f.departure_delay_in_minutes,f.Arrival_Delay_in_Minutes,
s.Satisfaction,
case when s.Satisfaction='satisfied' then 1 else 0 end as
isSatisfied,r.inflight_wifi_service,r.[Departure_Arrival_time_convenient],
r.[Ease_of_Online_booking],r.[Gate_location],r.[Food_and_drink],r.[Online_boarding],
r.[Seat_comfort],r.[Inflight_entertainment],r.[On_board_service],
r.[Leg_room_service],r.[Baggage_handling],r.[Checkin_service],r.[Inflight_service],
r.[Cleanliness] from [dbo].[passenger] p
join
[dbo].[travel] t on t.passenger_id=p.passenger_id
join
[dbo].[FlightPerformance] f on f.Passenger_ID=p.passenger_ID
join
[dbo].[Satisfaction] s on s.Passenger_ID=p.passenger_ID
join
[dbo].[serviceratings] r on r.passengerid=p.passenger_ID

---KPI SUMMARY:
SELECT COUNT(*)                                              AS TotalPassengers,
       SUM(IsSatisfied)                                      AS Satisfied,
       COUNT(*) - SUM(IsSatisfied)                           AS Dissatisfied,
       ROUND(100.0 * SUM(IsSatisfied) / COUNT(*), 2)         AS SatisfactionRate,
       ROUND(100.0 - 100.0 * SUM(IsSatisfied) / COUNT(*), 2) AS DissatisfactionRate,
       AVG(1.0 * Age)                                        AS AvgAge,
       AVG(1.0 * flight_distance)                             AS AvgDistance,
       AVG(1.0 * Departure_Delay_in_Minutes)                      AS AvgDepDelay,
       AVG(1.0 *[Departure_Arrival_time_convenient])                        AS AvgArrDelay,
       100.0 * SUM(CASE WHEN Departure_Delay_IN_Minutes = 0 THEN 1 ELSE 0 END) / COUNT(*) AS OnTimeDepPct,
       100.0 * SUM(CASE WHEN Arrival_Delay_in_Minutes   = 0 THEN 1 ELSE 0 END) / COUNT(*) AS OnTimeArrPct
FROM dbo.vw_Airline

--SEGMENT ANALYSIS: SATISFACTION RATE BY SEGMENT
SELECT Class,
       COUNT(*) AS Passengers,
       ROUND(100.0 * AVG(1.0 * IsSatisfied), 2) AS SatisfactionRate,
       ROUND(100.0 - 100.0 * AVG(1.0 * IsSatisfied), 2) AS DissatisfactionRate
FROM dbo.vw_Airline
GROUP BY Class
ORDER BY SatisfactionRate DESC;
 
SELECT Class, type_of_travel, COUNT(*) AS Passengers,
       ROUND(100.0 * AVG(1.0 * IsSatisfied), 2) AS SatisfactionRate
FROM dbo.vw_Airline
GROUP BY Class, type_of_travel
ORDER BY Class, type_of_travel

-- Q14-Q15: average rating per service, ranked (NULL ratings ignored by AVG)
WITH svc AS (
  SELECT 'Inflight wifi' AS Service, AVG(1.0*inflight_wifi_service) AS AvgRating FROM dbo.ServiceRatings UNION ALL
  SELECT 'Online boarding', AVG(1.0*Online_boarding) FROM dbo.ServiceRatings UNION ALL
  SELECT 'Seat comfort', AVG(1.0*Seat_Comfort) FROM dbo.ServiceRatings UNION ALL
  SELECT 'Entertainment', AVG(1.0*Inflight_Entertainment) FROM dbo.ServiceRatings UNION ALL
  SELECT 'Online booking', AVG(1.0*Ease_of_Online_booking) FROM dbo.ServiceRatings UNION ALL
  SELECT 'Baggage handling', AVG(1.0*Baggage_Handling) FROM dbo.ServiceRatings
  )
SELECT Service, ROUND(AvgRating,2) AS AvgRating,
       RANK() OVER (ORDER BY AvgRating DESC) AS RankHigh
FROM svc ORDER BY AvgRating DESC;
 
-- Q16: satisfied vs dissatisfied average rating (diagnostic)
SELECT Satisfaction,
       ROUND(AVG(1.0*Online_boarding),2)        AS OnlineBoarding,
       ROUND(AVG(1.0*inflight_wifi_service),2)   AS Wifi,
       ROUND(AVG(1.0*Inflight_Entertainment),2) AS Entertainment,
       ROUND(AVG(1.0*Seat_Comfort),2)           AS SeatComfort
FROM dbo.vw_Airline GROUP BY Satisfaction;
 
-- Q17: online boarding rating vs satisfaction rate
SELECT Online_boarding, COUNT(*) AS Passengers,
       ROUND(100.0 * AVG(1.0*IsSatisfied), 1) AS SatisfactionRate
FROM dbo.vw_Airline 
WHERE Online_boarding IS NOT NULL
GROUP BY Online_boarding 
ORDER BY Online_boarding;
 
-- Q18: seat comfort and entertainment by class
SELECT Class, ROUND(AVG(1.0*Seat_Comfort),2) AS Seat,
       ROUND(AVG(1.0*Inflight_Entertainment),2) AS Entertainment
FROM dbo.vw_Airline 
GROUP BY Class;

-- Q24-Q25: satisfaction by arrival delay band, with share of total (window function)
WITH b AS (
  SELECT CASE WHEN Arrival_Delay_in_Minutes = 0   THEN '1. On time'
              WHEN Arrival_Delay_in_Minutes <= 15  THEN '2. 1-15 min'
              WHEN Arrival_Delay_in_Minutes <= 60  THEN '3. 16-60 min'
              WHEN Arrival_Delay_in_Minutes <= 180 THEN '4. 61-180 min'
              ELSE '5. >180 min' END AS Delay_Band, IsSatisfied
  FROM dbo.vw_Airline)
SELECT Delay_Band, COUNT(*) AS Passengers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS PctOfPassengers,
       ROUND(100.0 * AVG(1.0*IsSatisfied), 1)             AS SatisfactionRate
FROM b GROUP BY Delay_Band ORDER BY Delay_Band;




 

 


