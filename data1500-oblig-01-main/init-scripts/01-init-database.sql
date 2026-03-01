-- ============================================================================
-- DATA1500 - Oblig 1: Arbeidskrav I våren 2026
-- Initialiserings-skript for PostgreSQL
-- ============================================================================

-- =========================
-- Rydd opp hvis finnes fra før
-- =========================

DROP VIEW IF EXISTS mine_utleier CASCADE;
DROP TABLE IF EXISTS kunde_login CASCADE;

DROP TABLE IF EXISTS utleie CASCADE;
DROP TABLE IF EXISTS sykkel CASCADE;
DROP TABLE IF EXISTS las CASCADE;
DROP TABLE IF EXISTS stasjon CASCADE;
DROP TABLE IF EXISTS kunde CASCADE;

DROP ROLE IF EXISTS kunde_1;
DROP ROLE IF EXISTS kunde;

-- =========================
-- Opprett tabeller
-- =========================

CREATE TABLE kunde (
    kunde_id BIGSERIAL PRIMARY KEY,
    fornavn VARCHAR(50) NOT NULL,
    etternavn VARCHAR(50) NOT NULL,
    mobilnummer VARCHAR(15) NOT NULL UNIQUE,
    epost VARCHAR(100) NOT NULL UNIQUE,
    CHECK (mobilnummer ~ '^\+?[0-9]{8,15}$'),
    CHECK (epost LIKE '%@%.%')
);

CREATE TABLE stasjon (
    stasjon_id BIGSERIAL PRIMARY KEY,
    navn VARCHAR(100) NOT NULL,
    adresse VARCHAR(150) NOT NULL
);

CREATE TABLE las (
    las_id BIGSERIAL PRIMARY KEY,
    stasjon_id BIGINT NOT NULL REFERENCES stasjon(stasjon_id)
);

CREATE TABLE sykkel (
    sykkel_id BIGSERIAL PRIMARY KEY,
    stasjon_id BIGINT REFERENCES stasjon(stasjon_id),
    las_id BIGINT REFERENCES las(las_id),
    tatt_i_bruk_dato DATE NOT NULL,
    CHECK (
        (stasjon_id IS NULL AND las_id IS NULL)
        OR
        (stasjon_id IS NOT NULL AND las_id IS NOT NULL)
    )
);

-- En lås kan kun ha én sykkel om gangen
ALTER TABLE sykkel
ADD CONSTRAINT uq_sykkel_las UNIQUE (las_id);

CREATE TABLE utleie (
    utleie_id BIGSERIAL PRIMARY KEY,
    kunde_id BIGINT NOT NULL REFERENCES kunde(kunde_id),
    sykkel_id BIGINT NOT NULL REFERENCES sykkel(sykkel_id),
    utlevert_tidspunkt TIMESTAMP NOT NULL,
    innlevert_tidspunkt TIMESTAMP,
    belop NUMERIC(8,2) NOT NULL,
    CHECK (belop >= 0),
    CHECK (
        innlevert_tidspunkt IS NULL
        OR innlevert_tidspunkt >= utlevert_tidspunkt
    )
);

-- =========================
-- Testdata
-- =========================

INSERT INTO kunde (fornavn, etternavn, mobilnummer, epost) VALUES
('Per', 'Eriksen', '+4791234567', 'per@mail.com'),
('Sara', 'Hansen', '+4798765432', 'sara@mail.com'),
('Jonas', 'Berg', '+4791122334', 'jonas@mail.com'),
('Maria', 'Olsen', '+4799988776', 'maria@mail.com'),
('Lina', 'Karlsen', '+4795544332', 'lina@mail.com');

INSERT INTO stasjon (navn, adresse) VALUES
('Oslo S', 'Jernbanetorget 1'),
('Majorstuen', 'Majorstuveien 10'),
('Grunerlokka', 'Thorvald Meyers gate 5'),
('Frogner', 'Frognerveien 30'),
('Bjorvika', 'Dronning Eufemias gate 15');

-- 20 låser per stasjon (totalt 100)
INSERT INTO las (stasjon_id)
SELECT s.stasjon_id
FROM stasjon s, generate_series(1,20);

-- 100 sykler (låsen tilhører samme stasjon)
INSERT INTO sykkel (stasjon_id, las_id, tatt_i_bruk_dato)
SELECT l.stasjon_id, l.las_id, DATE '2023-04-01'
FROM (
  SELECT las_id, stasjon_id
  FROM las
  ORDER BY random()
  LIMIT 100
) l;

-- 50 utleier (50 ulike sykler)
INSERT INTO utleie (kunde_id, sykkel_id, utlevert_tidspunkt, innlevert_tidspunkt, belop)
SELECT
    (SELECT kunde_id FROM kunde ORDER BY random() LIMIT 1),
    s.sykkel_id,
    NOW() - INTERVAL '2 days',
    NOW() - INTERVAL '1 day',
    49.00
FROM (
    SELECT sykkel_id
    FROM sykkel
    ORDER BY random()
    LIMIT 50
) s;

-- =========================
-- Indekser (ytelse)
-- =========================

CREATE INDEX idx_utleie_kunde ON utleie(kunde_id);
CREATE INDEX idx_utleie_sykkel ON utleie(sykkel_id);

-- =========================
-- DEL 3: Tilgangskontroll
-- =========================

CREATE ROLE kunde;
CREATE USER kunde_1 WITH PASSWORD 'test123';
GRANT kunde TO kunde_1;

GRANT CONNECT ON DATABASE oblig01 TO kunde;
GRANT USAGE ON SCHEMA public TO kunde;

GRANT SELECT ON kunde, stasjon, las, sykkel, utleie TO kunde;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO kunde;

-- =========================
-- VIEW: Kunde ser kun egne utleier
-- =========================

CREATE TABLE kunde_login (
  db_user_name TEXT PRIMARY KEY,
  kunde_id BIGINT NOT NULL REFERENCES kunde(kunde_id) ON DELETE CASCADE
);

INSERT INTO kunde_login (db_user_name, kunde_id)
VALUES ('kunde_1', 1);

CREATE VIEW mine_utleier AS
SELECT u.*
FROM utleie u
JOIN kunde_login kl ON kl.kunde_id = u.kunde_id
WHERE kl.db_user_name = current_user;

GRANT SELECT ON mine_utleier TO kunde;

-- =========================
-- Ferdig
-- =========================

SELECT 'Database initialisert!' AS status;