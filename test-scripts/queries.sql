-- ============================================================================
-- TEST-SKRIPT FOR OBLIG 1
-- ============================================================================

-- Kjør med: docker-compose exec postgres psql -h -U admin -d data1500_db -f test-scripts/queries.sql

-- En test med en SQL-spørring mot metadata i PostgreSQL (kan slettes fra din script)
select nspname as schema_name from pg_catalog.pg_namespace;

**Oppgave 5.1:** Lag en spørring som viser alle sykler.
SELECT *
FROM sykler;

**Oppgave 5.2:** Lag en spørring som viser etternavn, fornavn og mobilnummer for alle kunder, sortert alfabetisk på etternavn.
SELECT etternavn, fornavn, telefonnummer
FROM brukere
ORDER BY etternavn;

**Oppgave 5.3:** Lag en spørring som viser alle sykler som er tatt i bruk etter 1. april 2023 (juster datoen til dine testdata).
SELECT *
FROM sykler
WHERE sykkel_innkjopsdato > '2023-04-01';

**Oppgave 5.4:** Lag en spørring som viser antallet kunder i bysykkelordningen.
SELECT COUNT(*) AS antall_kunder
FROM brukere;

**Oppgave 5.5:** Lag en spørring som viser alle kunder og teller opp antallet utleieforhold for hver kunde. Oversikten skal også vise kunder som ennå ikke har leid sykkel.
SELECT fornavn, etternavn, COUNT(utleie.utleie_id) AS antall_utleier
FROM brukere
LEFT JOIN utleie
ON brukere.bruker_id = utleie.bruker_id;


**Oppgave 5.6:** Lag en spørring som gir en oversikt over hvilke kunder som aldri har leid en sykkel.
SELECT *
FROM brukere
LEFT JOIN utleie
ON  brukere.bruker_id = utleie.bruker_id
WHERE utleie_id IS NULL;

**Oppgave 5.7:** Lag en spørring som viser hvilke sykler som aldri har vært utleid.
SELECT *
FROM sykler
LEFT JOIN utleie 
ON sykler.sykkel_id = utleie.sykkel_id
WHERE utleie_id IS NULL;

**Oppgave 5.8:** Lag en spørring som viser hvilke sykler, med informasjon om kunden, som ikke er levert tilbake etter ett døgn.
SELECT sykkel_id, brukere.*, utleie_start
FROM utleie
JOIN sykler ON utleie.sykkel_id = sykler.sykkel_id
JOIN brukere ON utleie.bruker_id = brukere.bruker_id
WHERE utleie_slutt IS NULL AND utleie_start < NOW() - INTERVAL '1 day';