# Case note: one name, two SDN entries (Revival of Islamic Heritage Society)

Found while writing `sql/week1.sql` Q4 (entries with the most aliases). Two of the top six rows share a name.

| ent_num | sdn_name | program | aliases in alias table |
|---|---|---|---|
| 10923 | REVIVAL OF ISLAMIC HERITAGE SOCIETY | SDGT | 95 |
| 7149 | REVIVAL OF ISLAMIC HERITAGE SOCIETY | SDGT | 31 |

## The question

> "You see two entries with the same name and the same program, but different remarks. Is that a duplicate? What do you do?"

## 30-second answer

It isn't a duplicate. The program tells you the **legal authority**, not the **case**. Both entries are SDGT, the counter-terrorism program under Executive Order 13224. But they are two separate designations of the same organization, made at different times and with different scope:

- **7149** covers the **Pakistan and Afghanistan offices**, designated in January 2002. That action explicitly left the Kuwait office out.
- **10923** covers **RIHS offices worldwide**, designated in June 2008, including the Kuwait headquarters.

The remarks differ because remarks hold information about that one entry (scope notes, websites, weak aliases), not about the program. I would treat `ent_num` as the identity, keep both records, and say clearly whether my analysis counts *listings* or *organizations*.

## Evidence from the data (SDN CSV files, downloaded Dec 4)

| | 7149 | 10923 |
|---|---|---|
| Addresses | 6, all in Peshawar (Pakistan) or Afghanistan | 40: Kuwait (HQ plus about 25 districts), Bangladesh, Bosnia, Albania, Kosovo, Lebanon, Cambodia, Somalia, Ghana |
| Aliases (alias table) | 31, e.g. AFGHAN SUPPORT COMMITTEE, AL-FURQAN… | 95, e.g. RIHS HEADQUARTERS-KUWAIT, RIHS-BOSNIA AND HERZEGOVINA, RIHS-RUSSIA… |
| Aliases (remarks only) | 11 weak aliases, e.g. 'RIHS', 'AL-FURQAN' | none |
| Remarks scope text | none | "Revival of Islamic Heritage Society Offices Worldwide" |
| Shared aliases | 3 appear under both entries | |

The legal basis in the remarks is the same for both: *"Secondary sanctions risk: section 1(b) of EO 13224, as amended by EO 13886."* That means **non-US** banks dealing with either entry risk being sanctioned themselves.

The designation dates come from Treasury and OFAC sources, not from the CSV files. The CSV files have no date column.

## What it means for the analysis (the part interviewers care about)

1. **Group and count by `ent_num`, never by name.** Across the whole list, 24 names belong to more than one `ent_num` (51 entries in total; AL-AQSA FOUNDATION has 4). Grouping by name would quietly merge separate legal records.
2. **Alias counts depend on where you look.** OFAC stores **weak aliases** (broad names that cause many false hits) in the `remarks` field, inside quotes, and not in the alias file. This is by design, not a data error. Across the list, **4,299 weak aliases on 2,610 entries** appear only in remarks. Q4 counts strong aliases only, and the query comment should say so. Whether to screen weak aliases is up to each institution, because OFAC doesn't require any particular screening approach.
3. **Program ≠ country exposure.** Entry 10923 has the alias **RIHS-RUSSIA**, but its program is SDGT, so `program ILIKE '%RUSSIA%'` (Q3) misses it. Across the list, **451 entries have an address in Russia but no RUSSIA program**. The biggest groups are CYBER2 (89), UKRAINE-EO13661 (51), UKRAINE-EO13685 (40) and DPRK3 (26). A good answer to "how many Russia-related entries are there?" starts with "it depends how you define it", followed by a definition.
4. **For screening, a hit on either entry is a hit.** The entries carry different scope and address data, and an investigator needs both. Merging them would lose that.

## Queries to write yourself (no CTEs or subqueries needed; queries 2 and 3 need the address file loaded into Postgres first)

- [ ] Names that belong to more than one `ent_num` (GROUP BY + HAVING)
- [ ] For each RIHS entry, count addresses by country (JOIN to the address table)
- [ ] Entries with a Russia address whose `program` doesn't mention RUSSIA

## Sources

- [OFAC recent actions, 2002-01-09](https://ofac.treasury.gov/recent-actions/20020109): Pakistan and Afghanistan offices designated, "office in Kuwait is NOT designated"
- [OFAC recent actions, 2008-06-13](https://ofac.treasury.gov/recent-actions/20080613) and [Treasury press release HP-1023](https://home.treasury.gov/news/press-releases/hp1023): offices worldwide designated
- [OFAC FAQ topic: Weak Aliases](https://ofac.treasury.gov/faqs/topic/1646/print): weak AKAs live in the Remarks field; screening approach is left to the institution
- [OFAC sanctions search, entry 7149](https://sanctionssearch.ofac.treas.gov/Details.aspx?id=7149)
