-- QUERY 1: checking counts of sdn_types. Replaced NULL with entity for ease of understanding

select  coalesce(sdn_type, 'entity') as sdn_type, COUNT(*) from sdn group by 1 order by 2 desc; 

-- QUERY 2: Checking the top-10 programs by count
select unnest(string_to_array(program, '] [')) as programs, count(program) 
as counts
from sdn  
group by programs
order by counts DESC
limit 10;

-- Query 2 as CTE
with unnested as (
select unnest(string_to_array(program, '] [')) as programs
from sdn
)
select programs, count(programs)
as counts
from unnested
group by programs
order by counts desc
limit 10;

-- Query 3: finding all sdns related to russia

select COUNT(*)
from sdn
where program ilike '%RUSSIA%'
;

select ent_num, sdn_name, coalesce(sdn_type, 'entity') as sdn_type, program from sdn where program ilike '%RUSSIA%';

-- Q2 is only counting things related to RUSSIA-EO14024, 
-- whereas Q3 is counting any instance of RUSSIA, which could appear from another program source, thus the higher number of 6,427 entries
-- compared with Q2's 6,346 from entries with the RUSSIA-EO14024 program 

--Query 4: which entries have the most aliases?

select sdn.ent_num, sdn.sdn_name, COUNT(alt.alt_num) as counts 
from sdn 
inner join alt
on sdn.ent_num = alt.ent_num
group by sdn.ent_num, sdn.sdn_name
order by counts desc
limit 10;

-- Query 4 as CTE
with alts as (
	select ent_num, count(alt_num) as counts
	from alt
	group by ent_num
)
select sdn.ent_num, sdn.sdn_name, alts.counts
from sdn
inner join alts
on sdn.ent_num = alts.ent_num
order by alts.counts desc
limit 10;


-- 10923 and 7149 appear as revival of islamic heritage society, checking remarks
select sdn_name, program, remarks from sdn where ent_num in (10923, 7149);

-- evidence that entries can have the same name, in this case targeting as specific and then later large scope of the entity.
-- weak aliases are put into remarks section as per OFAC

-- QUERY 5: Entries with no aliases
-- This query only looks at whether strong aliases exist for the entry in the alt table,
-- it does not account for weak aliases in the remarks column of sdn

select sdn.ent_num, sdn.sdn_name
from sdn left join alt 
on sdn.ent_num = alt.ent_num 
where alt.ent_num is null;

-- Total of 10736 entries with no strong aliases, out of a total of 19,630

-- always filter on the column you joined on when trying to find null/not null values

--Query 6: vessels by flag

-- Method:   query counts all entries flying a specific country's flag. Count(*) is used to avoid
-- skipping rows with real NULL (in this case renamed to Missing Data)
-- No flag:  entries with missing flags are divided into three separate categories, Unknown, None Identified or Missing Data
-- Finding:  Top flags of Iran and Russia make sense, Panama appears thanks to its open ship registry
-- Context:  suspicions of shadow fleet appear with small open registries, however, need to check
-- which program governs the sanctions to differentiate. both iran and russia are considered to be operating shadow fleets
-- Caveat:   there are some messy and inconsistent labelling, for example with Palau and the False appearing both in parentheses with
--  Mozambique and without with Botswana


select coalesce(vess_flag, 'Missing Data') as flag, COUNT(*) as counts  from sdn 
where sdn_type = 'vessel'
group by flag
order by counts desc;

--AS CTE
with vessels as (
select * from sdn
where sdn_type = 'vessel'
)
select coalesce(vess_flag, 'Missing Data') as flag, Count(*) as counts from vessels
group by flag
order by counts desc;

-- a false flag means the ship claims that country, but the country's registry has no record of the ship
-- CHECKING Mozambique (False) and Botswana False
select * from sdn where vess_flag in ('Botswana False', 'Mozambique (False)');



