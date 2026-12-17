-- Determining if sdn is russia related
-- by matching on program with title containing
-- either Russia or Ukraine


-- checking to make sure there are no null programs
-- which would automatically go into Other
select count(*) from sdn
where program is null;

select count(*) from sdn;

select COUNT(*),
case 
	when program ilike '%RUSSIA%'
	or program ilike '%UKRAINE%'
	then 'Russia-related'
	else 'Other'
end as russia_related,
coalesce(sdn_type, 'entity') as sdn_type
from sdn
group by russia_related, sdn_type
order by russia_related;

-- including Ukraine has added 379 sdns (which to
-- be honest might need to be screened to make
-- sure they are are connected with the ukraine war)

--percentage of russian_rlated per sdn_type
with totals as (select coalesce(sdn_type, 'entity') as sdn_type,
sum(case 
	when program ilike '%RUSSIA%'
	or program ilike '%UKRAINE%'
	then 1
	else 0
end) as russia_related,
count(*) as total
from sdn
group by sdn_type)
select sdn_type, total, round(russia_related*100.0/nullif(total, 0),1) as percentage
from totals
group by sdn_type, total, russia_related;


-- About 35% of the SDN list (6,806 of 19,630 entries) is Russia-related
-- Entities are the largest type sanctioned, followed by individuals.
-- 379 rows were added from before as this count takes into account sanctions pertaining
-- to conflicts in Ukraine since 2014


-- Practice pulling strings with regex

-- creating DOB column
with dates as (select sdn_name, (regexp_match(remarks, 'DOB ([^;]+)'))[1] as dob from sdn
where sdn_type = 'individual')
select sdn_name, (regexp_match(dob, '\d{4}'))[1] as years from dates
where dob is not null
order by years DESC
limit 10;

-- querying Nationalities from remarks
with people as (select sdn_name, (regexp_match(remarks, 'nationality ([^;]+)'))[1] as nationality,
(regexp_match(remarks, 'citizen ([^;]+)'))[1] as citizen,
remarks from sdn
where sdn_type = 'individual')
select sdn_name, nationality, citizen, coalesce(nationality, citizen) as combined from people;

-- 1417 individuals have neither nationality or citizen, however dropping them loses information, so it
-- is important not to filter them out.