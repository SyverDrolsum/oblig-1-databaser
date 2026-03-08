-- ============================================================================
-- DATA1500 - Oblig 1: Arbeidskrav I våren 2026
-- Initialiserings-skript for PostgreSQL
-- ============================================================================

-- Opprett grunnleggende tabeller
-- ============================================================================
-- DATA1500 - Oblig 1
-- Forbedret og konsistent versjon
-- ============================================================================

-- =========================
-- TABELLER
-- =========================

CREATE TABLE stasjoner (
    stasjon_id SERIAL PRIMARY KEY,
    sted VARCHAR(100) NOT NULL,
    adresse VARCHAR(100) NOT NULL,
    CHECK (LENGTH(sted) > 0)
);

CREATE TABLE brukere (
    bruker_id SERIAL PRIMARY KEY,
    fornavn VARCHAR(50) NOT NULL,
    etternavn VARCHAR(50) NOT NULL,
    epost VARCHAR(100) UNIQUE NOT NULL,
    telefonnummer VARCHAR(15),
    CHECK (LENGTH(fornavn) > 0 AND LENGTH(etternavn) > 0),
    CHECK (epost LIKE '%@%'),
    CHECK (LENGTH(telefonnummer) BETWEEN 7 AND 15)
);

CREATE TABLE låser (
    lås_id SERIAL PRIMARY KEY,
    stasjon_id INT NOT NULL REFERENCES stasjoner(stasjon_id)
);

CREATE TABLE sykler (
    sykkel_id SERIAL PRIMARY KEY,
    lås_id INT UNIQUE REFERENCES låser(lås_id),
    sykkel_modell VARCHAR(50) NOT NULL,
    sykkel_innkjopsdato DATE NOT NULL
);

CREATE TABLE utleie (
    utleie_id SERIAL PRIMARY KEY,
    sykkel_id INT NOT NULL REFERENCES sykler(sykkel_id),
    bruker_id INT NOT NULL REFERENCES brukere(bruker_id),
    start_stasjon_id INT NOT NULL REFERENCES stasjoner(stasjon_id),
    slutt_stasjon_id INT REFERENCES stasjoner(stasjon_id),
    utleie_start TIMESTAMP NOT NULL,
    utleie_slutt TIMESTAMP,
    leiebelop NUMERIC(8,2),
    CHECK (utleie_slutt IS NULL OR utleie_slutt >= utleie_start),
    CHECK (leiebelop >= 0)
);

-- Sett inn testdata

-- 5 stasjoner (matcher CSV)
INSERT INTO stasjoner (sted, adresse) VALUES
('Sentrum Stasjon', 'Karl Johans gate 1 Oslo'),
('Universitetet Stasjon', 'Blindern Oslo'),
('Grünerløkka Stasjon', 'Thorvald Meyers gate 10 Oslo'),
('Aker Brygge Stasjon', 'Stranden 1 Oslo'),
('Majorstuen Stasjon', 'Bogstadveien 50 Oslo');

-- 5 brukere
INSERT INTO brukere (fornavn, etternavn, epost, telefonnummer) VALUES
('Ole', 'Hansen', 'ole.hansen@example.com', '+4791234567'),
('Kari', 'Olsen', 'kari.olsen@example.com', '+4792345678'),
('Per', 'Andersen', 'per.andersen@example.com', '+4793456789'),
('Lise', 'Johansen', 'lise.johansen@example.com', '+4794567890'),
('Anna', 'Nilsen', 'anna.nilsen@example.com', '+4796789012');

-- 20 låser per stasjon
INSERT INTO låser (stasjon_id)
SELECT s.stasjon_id
FROM stasjoner s
CROSS JOIN generate_series(1,20);

-- 100 sykler (knyttet til lås)
INSERT INTO sykler (lås_id, sykkel_modell, sykkel_innkjopsdato)
SELECT 
    lås_id,
    CASE (random()*2)::int
        WHEN 0 THEN 'City Bike Pro'
        WHEN 1 THEN 'Urban Cruiser'
        ELSE 'EcoBike 3000'
    END,
    CURRENT_DATE - ((random()*365)::int)
FROM låser;

-- 50 realistiske utleier
INSERT INTO utleie (
    sykkel_id,
    bruker_id,
    start_stasjon_id,
    slutt_stasjon_id,
    utleie_start,
    utleie_slutt,
    leiebelop
)
SELECT 
    s.sykkel_id,
    ((random()*4)::int + 1),
    l.stasjon_id,
    ((random()*4)::int + 1),
    start_time,
    start_time + (random()*120 || ' minutes')::interval,
    (random()*100)::numeric(8,2)
FROM (
    SELECT sykkel_id,
           now() - (random()*1000 || ' minutes')::interval AS start_time
    FROM sykler
    LIMIT 50
) s
JOIN låser l ON l.lås_id = (
    SELECT lås_id FROM sykler WHERE sykkel_id = s.sykkel_id
);


CREATE ROLE kunde;

GRANT SELECT ON brukere TO kunde;
GRANT SELECT ON utleie TO kunde;
GRANT SELECT ON sykler TO kunde;
GRANT SELECT ON stasjoner TO kunde;

CREATE USER kunde_1 WITH PASSWORD 'kunde123';
GRANT kunde TO kunde_1;



CREATE TABLE bruker_kunde_mapping (
    brukernavn TEXT PRIMARY KEY,
    kunde_id INT REFERENCES brukere(bruker_id)
);

INSERT INTO bruker_kunde_mapping VALUES ('kunde_1', 1);
INSERT INTO bruker_kunde_mapping VALUES ('kunde_2', 2);
INSERT INTO bruker_kunde_mapping VALUES ('kunde_3', 3);

CREATE VIEW kunde_self_view AS
SELECT brukere.*
FROM brukere 
WHERE bruker_id = (
    SELECT kunde_id FROM bruker_kunde_mapping 
    WHERE brukernavn = current_user
);



-- Eventuelt: Opprett indekser for ytelse



-- Vis at initialisering er fullført (kan se i loggen fra "docker-compose log"
SELECT 'Database initialisert!' as status;