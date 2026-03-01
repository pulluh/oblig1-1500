-- ============================================================================
-- TEST-SKRIPT FOR OBLIG 1
-- ============================================================================

-- Oppgave 5.1
SELECT * FROM sykkel;

-- Oppgave 5.2
SELECT etternavn, fornavn, mobilnummer
FROM kunde
ORDER BY etternavn;

-- Oppgave 5.3
SELECT *
FROM sykkel
WHERE tatt_i_bruk_dato >= DATE '2023-04-01';

-- Oppgave 5.4
SELECT COUNT(*) AS antall_kunder
FROM kunde;

-- Oppgave 5.5
SELECT 
    k.kunde_id,
    k.fornavn,
    k.etternavn,
    COUNT(u.utleie_id) AS antall_utleier
FROM kunde k
LEFT JOIN utleie u ON k.kunde_id = u.kunde_id
GROUP BY k.kunde_id, k.fornavn, k.etternavn;

-- Oppgave 5.6
SELECT k.kunde_id, k.fornavn, k.etternavn
FROM kunde k
LEFT JOIN utleie u ON k.kunde_id = u.kunde_id
WHERE u.utleie_id IS NULL;

-- Oppgave 5.7
SELECT s.sykkel_id
FROM sykkel s
LEFT JOIN utleie u ON s.sykkel_id = u.sykkel_id
WHERE u.utleie_id IS NULL;

-- Oppgave 5.8
SELECT 
    s.sykkel_id,
    k.kunde_id,
    k.fornavn,
    k.etternavn,
    u.utlevert_tidspunkt
FROM utleie u
JOIN sykkel s ON u.sykkel_id = s.sykkel_id
JOIN kunde k ON u.kunde_id = k.kunde_id
WHERE u.innlevert_tidspunkt IS NULL
  AND u.utlevert_tidspunkt < NOW() - INTERVAL '1 day';


-- Kjør med: docker-compose exec postgres psql -h -U admin -d data1500_db -f test-scripts/queries.sql

