select * from covidvac limit 5;

select * from coviddatas limit 5;

select location, date, total_cases, new_cases, total_deaths, population from coviddatas 
ORDER BY 1,2

---Looking at Total Cases vs Total Deaths

select location, SUM (total_cases) as sum_total_cases, SUM (total_deaths) as sum_total_deaths from coviddatas
GROUP BY LOCATION
order by 2; 

select location, date, total_cases, total_deaths, (total_deaths/total_cases)* 100 as percertagedeath from coviddatas 
where location like '%India%'
ORDER BY 1,2 desc;

select location, SUM (total_cases) as sum_total_cases, sum(total_deaths) as sum_total_deaths, (sum(total_deaths)/SUM (total_cases))* 100 as percertdeath from coviddatas 
--where location like '%India%'
GROUP BY location
ORDER BY 4 asc;

--- Looking at Toatal cases vsPopulation

Select location, date, total_cases, population from coviddatas;

Select location, date,population, total_cases, ROUND((total_cases::NUMERIC/population::NUMERIC) * 100,4) as percentage  
from coviddatas
where location like '%India%'
ORDER BY 1,2;

---Looking at countries with highest Infection rate compared to population

SELECT location, population,max(total_cases) as highinfection, COALESCE( MAX((total_cases::NUMERIC/population::NUMERIC))* 100,0) as  Percentinfections 
from coviddatas
where location in ('India', 'United States', 'China')
GROUP BY location, population
ORDER BY 4 DESC;


select location, coalesce(max(total_deaths),0) as maxdts, COALESCE( sum(total_deaths),2) as sumdts 
FROM coviddatas
where continent is not NULL
GROUP BY LOCATION
order by 3 DESC;

select COUNT(*) from coviddatas;
select COUNT(*) from covidvac ;
 alter TABLE covidvac ALTER COLUMN date type DATE USING to_date(date, 'DD-MM-YYYY');

SELECT cd.location, cd.date, cd.population, cv.new_vaccinations, SUM(cv.new_vaccinations) OVER (partition by cd.location ORDER BY cd.location, cd.date) as runningtotalvacc
from coviddatas cd join covidvac cv 
on cv.location = cd.location and cv.date = cd.date
where cd.continent is not NULL
order by 1,2;

---USE CTE, becuase we can not use a new column(runningtotalvac) for aggregation
---Order by Clause can not be used inside CTE

with PopuvsVac (Location, date, population, new_vacinations,runningtotalvac)
AS
    (
    SELECT cd.LOCATION, cd.date, cd.population, cv.new_vaccinations, SUM(cv.new_vaccinations) OVER (PARTITION by cd.LOCATION order by cd.LOCATION, cd.date) as runningtotalvac
    from coviddatas cd join covidvac cv 
    on cd.location = cv.LOCATION and cd.date = cv.date
    where cd.continent is not NULL
    )
select *, (runningtotalvac/population)*100 as percents from PopuvsVac

with popvsvacc (location, population, date, new_vaccinations,runtotvacc)
AS
(
Select cd.location, cd.population, cd.date, cv.new_vaccinations, SUM(cv.new_vaccinations) over (PARTITION by cd.LOCATION ORDER BY cd.LOCATION) as runtotvacc 
from coviddatas cd join covidvac cv 
on cd.location = cv.location and cd.date = cv.date
where cd.location is not null
)
select location, population, new_vaccinations,  MAX(runtotvacc) highes 
from popvsvacc
GROUP BY location, population, new_vaccinations,runtotvacc
ORDER BY 4 DESC

---Temp table

Drop table if EXISTS Runningtotaltemptable
CREATE TABLE Runningtotaltemptable
(
    Location varchar (255),
    Date DATE,
    Population NUMERIC,
    New_vaccination NUMERIC,
    runningtotalvacc NUMERIC
);

INSERT INTO Runningtotaltemptable
SELECT cd.location, cd.date, cd.population, cv.new_vaccinations, SUM(cv.new_vaccinations) OVER (partition by cd.location ) as runningtotalvacc
from coviddatas cd join covidvac cv 
on cv.location = cd.location and cv.date = cd.date
where cd.continent is not NULL;

select * from Runningtotaltemptable limit 10;


--- Create a View
create VIEW Runningtotalview AS
SELECT cd.location, cd.date, cd.population, cv.new_vaccinations, SUM(cv.new_vaccinations) OVER (partition by cd.location ) as runningtotalvacc
from coviddatas cd join covidvac cv 
on cv.location = cd.location and cv.date = cd.date
where cd.continent is not NULL;

select * from Runningtotalview 
WHERE location = 'India'