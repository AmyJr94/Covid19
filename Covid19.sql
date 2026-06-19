SELECT location, date, total_cases, new_cases, total_deaths, population FROM covid_death order by 1,2;
UPDATE covid_death set date = replace( date , '/', '-');
select date from covid_death;
select  date_format(date, '%y-%m-%d') FROM covid_death;
UPDATE covid_death SET date = concat( substring(date,7,4),
                               '-', 
                               substring(date,4,2),
                               '-', 
                                substring(date,1,2));

ALTER TABLE covid_death MODIFY date date;
SELECT location, date, total_cases, new_cases, total_deaths, population FROM covid_death order by 1,2;

-- Looking at total cases vs total deaths 
-- Show likelihood of dying if you contract covid

SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases) FROM covid_death order by 1,2;
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage FROM covid_death order by 1,2;

-- Show likelihood of dying if you contract covid in Morocco
SELECT location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathPercentage 
FROM covid_death where location like 'mor%' order by 1,2;

-- Looking at Total Cases vs Population
-- Show what percentage of population got covid in Morocco
SELECT location, date, total_cases, population, (total_cases/population)*100 as people_infected_percentage
FROM covid_death where location like 'mor%' order by 1,2;

-- Looking at Countries with Highest infection rate compared to population

with infection_rate_compared_population as 
                                          (
                                           SELECT location, date, total_cases, population, (total_cases/population)*100 as people_infected_percentage
                                           FROM covid_death 
										  )
select location, population, max(people_infected_percentage) as max_infected_per_country
from  infection_rate_compared_population group by location, population order by 3 desc;


-- Showing countries with Highest death count per population
 
with DEATH_RATE as
                  (
				   SELECT location, date, population, (total_deaths/population)*100 as people_death_percentage
                   FROM covid_death 
			      )
select location, population, max(people_death_percentage) 
FROM DEATH_RATE group by location, population  order by 3 desc;

-- Showing countries with Highest death count per day
select location, max(total_deaths) FROM covid_death where continent is not null group by location order by 2 desc;

-- Showing continents with Highest death count by continent
select continent, max(total_deaths) FROM covid_death where continent is not null group by continent order by 2 desc;

-- New cases per day worldwide
select date, sum(new_cases) from covid_death where continent is not null group by date order by 1;
   
-- New deaths per day worldwide 
select date, sum(new_deaths) from covid_death where continent is not null group by date order by 1;
   
-- Percentage of deaths compared to new cases per day worldwide
select date, sum(new_cases), sum(new_deaths), (sum(new_deaths)/sum(new_cases))*100 as percentage_death 
from covid_death where continent is not null group by date order by 1;
   
-- Looking at Total Population vs Vaccination_percentage in entire world
   select * from covid_death dea join
   covid_vacc vac on dea.location = vac.location and dea.date = vac.date limit 10;
   
   with vacc_perc as
                    (
					 select dea.location,dea.population, sum(vac.new_vaccinations) as acc
                     from covid_death dea join covid_vacc vac on dea.location = vac.location and dea.date = vac.date
					 where dea.continent is not null group by dea.location, dea.population
                    ) 
                    
   SELECT sum(population), (sum(acc)/sum(population))*100 as total_vacc_percen from vacc_perc; 
   
   -- Cumulative number of vaccinated people by country
   select dea.location, dea.date, dea.population,vac.new_vaccinations, sum(vac.new_vaccinations) 
   over(partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
   from covid_death dea join covid_vacc vac on dea.location = vac.location and dea.date = vac.date
   where dea.continent is not null ;
   
   -- Percentage of vacccinated people compared to number of population by country
   with vacc_poucentage as
						(
                         select dea.location, dea.date, dea.population,vac.new_vaccinations, sum(vac.new_vaccinations) 
                         over(partition by dea.location order by dea.location,dea.date) as RollingPeopleVaccinated
						 from covid_death dea join covid_vacc vac on dea.location = vac.location and dea.date = vac.date
						where dea.continent is not null 
                        )
   select location, date, population, (RollingPeopleVaccinated/population)*100 from vacc_poucentage;
 
   

 


