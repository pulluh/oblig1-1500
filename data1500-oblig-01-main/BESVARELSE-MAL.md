# Besvarelse - Refleksjon og Analyse

**Student:** [Ditt navn]

**Studentnummer:** [Ditt studentnummer]

**Dato:** [Innleveringsdato]

---

## Del 1: Datamodellering

### Oppgave 1.1: Entiteter og attributter

**Identifiserte entiteter:**

Identifiserte entiteter:
Følgende entiteter er identifisert basert på casebeskrivelsen: Kunde, Sykkel, Stasjon,	Lås, og	Utleie.

Disse entitetene står for de sentrale objektene systemet må lagre informasjon om for å håndtere registrering, utleie og innlevering av sykler.

**Attributter for hver entitet:**

Kunde: kunde_id, fornavn, etternavn, mobilnummer	epost

Sykkel: sykkel_id, stasjon_id, lås_id, tatt_i_bruk_dato

Stasjon: stasjon_id, navn, adresse

Lås: lås_id, stasjon_id

Utleie:	utleie_id, kunde_id, sykkel_id, utlevert_tidspunkt, innlevert_tidspunkt, beløp

Disse attributtene står for registrering av kunder, sporing av sykler og stasjoner, samt lagring av utleieperiode og betalingsinformasjon.


### Oppgave 1.2: Datatyper og `CHECK`-constraints

**Valgte datatyper og begrunnelser:**
Kunde:
kunde_id er definert som BIGSERIAL fordi det gir en automatisk generert og unik primærnøkkel, og gjør det enkelt å referere til kunden fra andre tabeller.

fornavn og etternavn er definert som VARCHAR(50) NOT NULL, siden navn er tekstfelt med variabel lengde, og det er naturlig å kreve at disse alltid er oppgitt.

mobilnummer er definert som VARCHAR(15) NOT NULL UNIQUE, fordi mobilnummer kan inneholde landskode og eventuelt pluss-tegn, og må være unikt i systemet.

epost er definert som VARCHAR(100) NOT NULL UNIQUE, siden e-postadresser varierer i lengde og også skal være unike per kunde.


Stasjon:
stasjon_id er BIGSERIAL som primærnøkkel for å sikre unik identifikasjon.

navn og adresse er VARCHAR-felt fordi de lagrer tekstinformasjon, og begge er definert som NOT NULL siden en stasjon må ha både navn og adresse.


Lås:
las_id er BIGSERIAL som primærnøkkel.

stasjon_id er BIGINT NOT NULL og fungerer som fremmednøkkel til stasjon, fordi hver lås alltid tilhører én bestemt stasjon.


Sykkel:
sykkel_id er BIGSERIAL som primærnøkkel.

stasjon_id og las_id er BIGINT og kan være NULL. Dette er fordi en sykkel enten er parkert på en stasjon (har både stasjon og lås), eller er utleid (begge er NULL).

tatt_i_bruk_dato er definert som DATE NOT NULL, siden vi kun trenger å lagre dato for når sykkelen ble tatt i bruk, ikke klokkeslett.


Utleie:
utleie_id er BIGSERIAL som primærnøkkel.

kunde_id og sykkel_id er BIGINT NOT NULL som fremmednøkler til henholdsvis kunde og sykkel, fordi en utleie alltid må være knyttet til én kunde og én sykkel.

utlevert_tidspunkt og innlevert_tidspunkt er TIMESTAMP, fordi vi trenger både dato og klokkeslett for å kunne beregne leieperiode.

belop er definert som NUMERIC(8,2) NOT NULL, siden beløp krever presis desimallagring og ikke bør bruke flyttall på grunn av avrundingsfeil.


**`CHECK`-constraints:**

CHECK (mobilnummer ~ '^\+?[0-9]{8,15}$')
Denne constrainten sikrer at mobilnummer kun inneholder tall og eventuelt et pluss-tegn foran, og har en realistisk lengde.

CHECK (epost LIKE '%@%.%')
Denne gir en enkel validering av at e-post inneholder både @ og punktum. Det er ikke en fullstendig validering, men den hindrer åpenbart ugyldige verdier.

CHECK (belop >= 0)
Denne hindrer at negative beløp kan registreres.

CHECK (innlevert_tidspunkt IS NULL OR innlevert_tidspunkt >= utlevert_tidspunkt)
Denne sikrer at en sykkel ikke kan leveres før den er utlevert.

CHECK ((stasjon_id IS NULL AND las_id IS NULL) OR (stasjon_id IS NOT NULL AND las_id IS NOT NULL))
Denne sikrer at en sykkel enten er utleid (ingen stasjon og lås) eller parkert (har både stasjon og lås), og hindrer inkonsistente tilstander.


**ER-diagram:**
![alt text](image-1.png)


### Oppgave 1.3: Primærnøkler

**Valgte primærnøkler og begrunnelser:**

Alle entiteter bruker en surrogatnøkkel: Kunde = kunde_id. Sykkel = sykkel_id. Stasjon = stasjon_id. Lås = lås_id. Utleie = utleie_id.

Grunne for dette valget er at surrogatnøkler er stabile og at de påvirkes ikke av endringer i for eksempel mobilnummer eller epost.


**Naturlige vs. surrogatnøkler:**
Jeg har valgt surrogatnøkler (BIGSERIAL) fremfor naturlige nøkler fordi at, mobilnummer og epost kan endres, det gjør spørringer mindre kompliserte, og gir bedre ytelse og enklere relasjoner.


**Oppdatert ER-diagram:**

![alt text](image-2.png)

### Oppgave 1.4: Forhold og fremmednøkler

**Identifiserte forhold og kardinalitet:**

Kunde (1) – (M) Utleie
En kunde kan ha mange utleier.

Sykkel (1) – (M) Utleie
En sykkel kan bli leid mange ganger.

Stasjon (1) – (M) Lås
En stasjon har mange låser.

Stasjon (1) – (M) Sykkel
En stasjon kan ha mange sykler parkert.


**Fremmednøkler:**

utleie.kunde_id refererer til kunde.kunde_id.
Dette implementerer forholdet mellom kunde og utleie, hvor en kunde kan ha mange utleier. Fremmednøkkelen sikrer at en utleie alltid er knyttet til en eksisterende kunde.

utleie.sykkel_id refererer til sykkel.sykkel_id.
Dette implementerer forholdet mellom sykkel og utleie, hvor en sykkel kan være involvert i mange utleier.

las.stasjon_id refererer til stasjon.stasjon_id.
Dette implementerer forholdet mellom stasjon og lås, hvor en stasjon kan ha mange låser.

sykkel.stasjon_id refererer til stasjon.stasjon_id.
Dette implementerer forholdet mellom stasjon og sykkel, hvor en stasjon kan ha mange sykler.

sykkel.las_id refererer til las.las_id.
Dette implementerer forholdet mellom lås og sykkel, hvor en sykkel kan være koblet til en bestemt lås.


**Oppdatert ER-diagram:**

![alt text](image-3.png)

### Oppgave 1.5: Normalisering

**Vurdering av 1. normalform (1NF):**
Modellen tilfredsstiller 1NF fordi alle attributter er atomiske, og ingen repeterende grupper finnes.

**Vurdering av 2. normalform (2NF):**

Modellen tilfredsstiller 2NF fordi alle tabeller har en primærnøkkel, og ingen delvis avhengighet finnes.

**Vurdering av 3. normalform (3NF):**

Modellen tilfredsstiller 3NF fordi ingen transitive avhengigheter finnes, kundeinformasjon lagres kun i Kunde, og stasjonsinformasjon lagres kun i Stasjon.


**Eventuelle justeringer:**

Ingen justeringer var nødvendige da modellen allerede tilfredsstilte 3NF.

## Del 2: Database-implementering

### Oppgave 2.1: SQL-skript for database-initialisering

**Plassering av SQL-skript:**

[Bekreft at du har lagt SQL-skriptet i `init-scripts/01-init-database.sql`]

**Antall testdata:**

- Kunder: [antall]
- Sykler: [antall]
- Sykkelstasjoner: [antall]
- Låser: [antall]
- Utleier: [antall]

---

### Oppgave 2.2: Kjøre initialiseringsskriptet

**Dokumentasjon av vellykket kjøring:**

Windows PowerShell
Copyright (C) Microsoft Corporation. All rights reserved.

Try the new cross-platform PowerShell https://aka.ms/pscore6

PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main\init-scripts> cd
PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main\init-scripts> docker compose down -v
[+] down 3/3
 ✔ Container data1500-postgres                         Removed                                                      0.5s
 ✔ Network data1500-oblig-01-main_data1500-network     Removed                                                      0.3s
 ✔ Volume data1500-oblig-01-main_postgres_data_oblig_1 Removed                                                      0.1s
PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main\init-scripts> docker compose up -d
[+] up 3/3
 ✔ Network data1500-oblig-01-main_data1500-network     Created                                                      0.1s
 ✔ Volume data1500-oblig-01-main_postgres_data_oblig_1 Created                                                      0.0s
 ✔ Container data1500-postgres                         Created                                                      0.2s
PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main\init-scripts> docker compose logs -f
data1500-postgres  | The files belonging to this database system will be owned by user "postgres".
data1500-postgres  | This user must also own the server process.
data1500-postgres  |
data1500-postgres  | The database cluster will be initialized with locale "en_US.utf8".
data1500-postgres  | The default database encoding has accordingly been set to "UTF8".
data1500-postgres  | The default text search configuration will be set to "english".
data1500-postgres  |
data1500-postgres  | Data page checksums are disabled.
data1500-postgres  |
data1500-postgres  | fixing permissions on existing directory /var/lib/postgresql/data/pgdata ... ok
data1500-postgres  | creating subdirectories ... ok
data1500-postgres  | selecting dynamic shared memory implementation ... posix
data1500-postgres  | selecting default max_connections ... 100
data1500-postgres  | selecting default shared_buffers ... 128MB
data1500-postgres  | selecting default time zone ... UTC
data1500-postgres  | creating configuration files ... ok
data1500-postgres  | running bootstrap script ... ok
data1500-postgres  | sh: locale: not found
data1500-postgres  | 2026-02-26 23:34:14.796 UTC [35] WARNING:  no usable system locales were found
data1500-postgres  | performing post-bootstrap initialization ... ok
data1500-postgres  | syncing data to disk ... ok
data1500-postgres  |
data1500-postgres  |
data1500-postgres  | Success. You can now start the database server using:
data1500-postgres  |
data1500-postgres  |     pg_ctl -D /var/lib/postgresql/data/pgdata -l logfile start
data1500-postgres  |
data1500-postgres  | initdb: warning: enabling "trust" authentication for local connections
data1500-postgres  | initdb: hint: You can change this by editing pg_hba.conf or using the option -A, or --auth-local and --auth-host, the next time you run initdb.
data1500-postgres  | waiting for server to start....2026-02-26 23:34:15.853 UTC [41] LOG:  starting PostgreSQL 15.17 on x86_64-pc-linux-musl, compiled by gcc (Alpine 15.2.0) 15.2.0, 64-bit
data1500-postgres  | 2026-02-26 23:34:15.861 UTC [41] LOG:  listening on Unix socket "/var/run/postgresql/.s.PGSQL.5432"
data1500-postgres  | 2026-02-26 23:34:15.888 UTC [44] LOG:  database system was shut down at 2026-02-26 23:34:15 UTC
data1500-postgres  | 2026-02-26 23:34:15.898 UTC [41] LOG:  database system is ready to accept connections
data1500-postgres  |  done
data1500-postgres  | server started
data1500-postgres  | CREATE DATABASE
data1500-postgres  |
data1500-postgres  |
data1500-postgres  | /usr/local/bin/docker-entrypoint.sh: running /docker-entrypoint-initdb.d/01-init-database.sql
data1500-postgres  | psql:/docker-entrypoint-initdb.d/01-init-database.sql:8: NOTICE:  table "utleie" does not exist, skipping
data1500-postgres  | psql:/docker-entrypoint-initdb.d/01-init-database.sql:9: NOTICE:  table "sykkel" does not exist, skipping
data1500-postgres  | DROP TABLE
data1500-postgres  | DROP TABLE
data1500-postgres  | psql:/docker-entrypoint-initdb.d/01-init-database.sql:10: NOTICE:  table "las" does not exist, skipping
data1500-postgres  | DROP TABLE
data1500-postgres  | DROP TABLE
data1500-postgres  | psql:/docker-entrypoint-initdb.d/01-init-database.sql:11: NOTICE:  table "stasjon" does not exist, skipping
data1500-postgres  | psql:/docker-entrypoint-initdb.d/01-init-database.sql:12: NOTICE:  table "kunde" does not exist, skipping
data1500-postgres  | DROP TABLE
data1500-postgres  | CREATE TABLE
data1500-postgres  | CREATE TABLE
data1500-postgres  | CREATE TABLE
data1500-postgres  | CREATE TABLE
data1500-postgres  | ALTER TABLE
data1500-postgres  | CREATE TABLE
data1500-postgres  | INSERT 0 5
data1500-postgres  | INSERT 0 5
data1500-postgres  | INSERT 0 100
data1500-postgres  | INSERT 0 100
data1500-postgres  | INSERT 0 50
data1500-postgres  | CREATE ROLE
data1500-postgres  | CREATE ROLE
data1500-postgres  | GRANT ROLE
data1500-postgres  | GRANT
data1500-postgres  | CREATE INDEX
data1500-postgres  | CREATE INDEX
data1500-postgres  |          status
data1500-postgres  | ------------------------
data1500-postgres  |  Database initialisert!
data1500-postgres  | (1 row)
data1500-postgres  |
data1500-postgres  |
data1500-postgres  |
data1500-postgres  | waiting for server to shut down...2026-02-26 23:34:16.233 UTC [41] LOG:  received fast shutdown request
data1500-postgres  | .2026-02-26 23:34:16.239 UTC [41] LOG:  aborting any active transactions
data1500-postgres  | 2026-02-26 23:34:16.242 UTC [41] LOG:  background worker "logical replication launcher" (PID 47) exited with exit code 1
data1500-postgres  | 2026-02-26 23:34:16.243 UTC [42] LOG:  shutting down
data1500-postgres  | 2026-02-26 23:34:16.248 UTC [42] LOG:  checkpoint starting: shutdown immediate
data1500-postgres  | 2026-02-26 23:34:16.384 UTC [42] LOG:  checkpoint complete: wrote 974 buffers (5.9%); 0 WAL file(s) added, 0 removed, 0 recycled; write=0.032 s, sync=0.087 s, total=0.141 s; sync files=332, longest=0.022 s, average=0.001 s; distance=4412 kB, estimate=4412 kB
data1500-postgres  | 2026-02-26 23:34:16.394 UTC [41] LOG:  database system is shut down
data1500-postgres  |  done
data1500-postgres  | server stopped
data1500-postgres  |
data1500-postgres  | PostgreSQL init process complete; ready for start up.
data1500-postgres  |
data1500-postgres  | 2026-02-26 23:34:16.478 UTC [1] LOG:  starting PostgreSQL 15.17 on x86_64-pc-linux-musl, compiled by gcc (Alpine 15.2.0) 15.2.0, 64-bit
data1500-postgres  | 2026-02-26 23:34:16.478 UTC [1] LOG:  listening on IPv4 address "0.0.0.0", port 5432
data1500-postgres  | 2026-02-26 23:34:16.479 UTC [1] LOG:  listening on IPv6 address "::", port 5432
data1500-postgres  | 2026-02-26 23:34:16.488 UTC [1] LOG:  listening on Unix socket "/var/run/postgresql/.s.PGSQL.5432"
data1500-postgres  | 2026-02-26 23:34:16.498 UTC [59] LOG:  database system was shut down at 2026-02-26 23:34:16 UTC
data1500-postgres  | 2026-02-26 23:34:16.510 UTC [1] LOG:  database system is ready to accept connections

PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main\init-scripts> ^C
PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main\init-scripts> cd..
PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main> type docker-compose.yml
services:
  postgres:
    image: postgres:15-alpine
    container_name: data1500-postgres
    environment:
      POSTGRES_USER: admin
      POSTGRES_PASSWORD: admin123
      POSTGRES_DB: oblig01
      PGDATA: /var/lib/postgresql/data/pgdata
    ports:
      - "5432:5432"
    volumes:
      - postgres_data_oblig_1:/var/lib/postgresql/data
      - ./init-scripts:/docker-entrypoint-initdb.d
      # Test scripts (NEW)
      - ./test-scripts:/test-scripts:ro
    networks:
      - data1500-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U admin -d oblig01"]
      interval: 10s
      timeout: 5s
      retries: 5

volumes:
  postgres_data_oblig_1:
    driver: local

networks:
  data1500-network:
    driver: bridge
PS C:\Users\Ask Reithaug\Documents\bysykkel\data1500-oblig-01-main> docker exec -it data1500-postgres psql -U admin -d oblig01
psql (15.17)
Type "help" for help.

oblig01=# SELECT table_name
oblig01-# FROM information_schema.tables
oblig01-# WHERE table_schema = 'public'
oblig01-#   AND table_type = 'BASE TABLE'
oblig01-# ORDER BY table_name;
 table_name
------------
 kunde
 las
 stasjon
 sykkel
 utleie
(5 rows)

oblig01=#

**Spørring mot systemkatalogen:**

```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

**Resultat:**

table_name
------------
kunde
las
stasjon
sykkel
utleie
(5 rows)

## Del 3: Tilgangskontroll

### Oppgave 3.1: Roller og brukere

**SQL for å opprette rolle:**

CREATE ROLE kunde;

**SQL for å opprette bruker:**

CREATE USER kunde_1 WITH PASSWORD 'test123';

**SQL for å tildele rettigheter:**

GRANT kunde TO kunde_1;

GRANT CONNECT ON DATABASE oblig01 TO kunde;
GRANT USAGE ON SCHEMA public TO kunde;

GRANT SELECT ON kunde, stasjon, las, sykkel, utleie TO kunde;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO kunde;

### Oppgave 3.2: Begrenset visning for kunder

**SQL for VIEW:**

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

**Ulempe med VIEW vs. POLICIES:**

VIEW er ikke like robust som RLS. Hvis noen ved en feil får SELECT direkte på tabellen utleie, kan de omgå viewet og se alle rader. View krever også mer vedlikehold, det er fordi at VIEW-løsningen krever ekstra mapping som for eksempel kunde_login eller applikasjonslogikk for å knytte innlogget bruker til kunde_id, mens RLS POLICIES håndhever radnivå-tilgang direkte i tabellen uansett hvordan data aksesseres.

## Del 4: Analyse og Refleksjon

### Oppgave 4.1: Lagringskapasitet

**Gitte tall for utleierate:**

- Høysesong (mai-september): 20000 utleier/måned
- Mellomsesong (mars, april, oktober, november): 5000 utleier/måned
- Lavsesong (desember-februar): 500 utleier/måned

**Totalt antall utleier per år:**

Høysesong (mai–september): 20 000 utleier/måned × 5 måneder = 100 000
Mellomsesong (mars, april, oktober, november): 5 000 utleier/måned × 4 måneder = 20 000
Lavsesong (desember–februar): 500 utleier/måned × 3 måneder = 1 500

Totalt utleier per år:
100 000 + 20 000 + 1 500 = 121 500 utleier

**Estimat for lagringskapasitet:**

Den største tabellen i databasen er utleie.

Kolonner i utleie:
utleie_id (BIGSERIAL) ≈ 8 bytes
kunde_id (BIGINT) ≈ 8 bytes
sykkel_id (BIGINT) ≈ 8 bytes
utlevert_tidspunkt (TIMESTAMP) ≈ 8 bytes
innlevert_tidspunkt (TIMESTAMP) ≈ 8 bytes
belop (NUMERIC) ≈ 8–16 bytes

Rådata per rad vil være ca 48–56 bytes.
PostgreSQL legger i tillegg til rad-header, alignment og metadata.
Et realistisk estimat per rad ≈ 100 bytes.
121 500 utleier × 100 bytes ≈ 12 150 000 bytes ≈ 12 MB

Indekser:
To B-tree indekser på utleie:
idx_utleie_kunde
idx_utleie_sykkel

Estimert ca 40 bytes per indeksoppføring:
121 500 × 40 bytes ≈ 4.86 MB per indeks
To indekser ≈ 9.72 MB

Totalt for utleie + indekser ≈ 12 MB + 9.72 MB = ca. 22 MB
Andre tabeller (kunde, stasjon, las, sykkel) vil være relativt små i sammenligning.


**Totalt for første år:**

Et realistisk estimat for første driftsår vil være ca. 25–30 MB.

### Oppgave 4.2: Flat fil vs. relasjonsdatabase

**Analyse av CSV-filen (`data/utleier.csv`):**

**Problem 1: Redundans**

I en flat CSV-fil lagres ofte informasjon om kunde, sykkel og stasjon sammen med selve utleien i hver rad. Det betyr at hvis en kunde har flere utleier, vil navn, mobilnummer og epost bli gjentatt i mange rader. Det samme gjelder informasjon om stasjon og sykkel. Dette fører til for eksemel unødvendig mye lagring, økt risiko for feil, og vanskeligere vedlikehold. I en relasjonsdatabase lagres denne informasjonen bare en gang i egne tabeller, og kobles sammen med fremmednøkler.

**Problem 2: Inkonsistens**

Når samme informasjon lagres flere ganger i en CSV-fil, kan små forskjeller oppstå. For eksempel kan et stasjonsnavn være skrevet litt ulikt i to rader, eller en epost kan inneholde en skrivefeil i en av radene. Dette gjør at dataene ikke lenger er konsistente, og det kan skape problemer ved søk, rapportering og analyser. En relasjonsdatabase reduserer denne risikoen fordi informasjon om for eksempel kunde og stasjon lagres ett sted.

**Problem 3: Oppdateringsanomalier**

En flat fil kan føre til flere typer oppdateringsproblemer. Hvis en kunde for eksempel endrer mobilnummer, må alle rader der kunden forekommer oppdateres manuelt. Det kan også være vanskelig å registrere en ny kunde uten at det samtidig finnes en utleie, og dersom man sletter den siste utleien til en kunde, kan man risikere å miste all informasjon om kunden. I en relasjonsdatabase unngås disse problemene fordi kundeinformasjon, utleie og andre data lagres i egne tabeller og kobles sammen med fremmednøkler.

**Fordeler med en indeks:**

Uten indeks må databasen lese gjennom hele tabellen for å finne riktige rader. Jo flere rader tabellen har, desto lengre tid tar spørringen. Med indeks kan databasen gå direkte til relevante rader, noe som gjør søket raskere.

**Case 1: Indeks passer i RAM**

Hvis indeksen får plass i minnet, kan databasen slå opp i indeksen veldig raskt. Det betyr at den slipper å lese store deler av tabellen fra disk. Når relevante rader er funnet i indeksen, hentes bare de nødvendige radene fra tabellen. Dette gir svært rask respons, spesielt når tabellen er stor.

**Case 2: Indeks passer ikke i RAM**

Hvis indeksen er større enn tilgjengelig minne, må databasen lese deler av indeksen fra disk. Dette gjør søket noe tregere enn når alt ligger i RAM, men det er fortsatt betydelig raskere enn å lese hele tabellen rad for rad. Ved opprettelse av store indekser brukes ofte flettesortering, slik at databasen kan håndtere store datamengder effektivt selv om de ikke får plass i minnet.

**Datastrukturer i DBMS:**

PostgreSQL bruker som standard B-tree-indekser. En B-tree er en strukturert trestruktur som gjør det mulig å finne verdier raskt uten å måtte lese hele tabellen. Den fungerer både for eksakte søk (for eksempel WHERE sykkel_id = 10) og intervallsøk (for eksempel dato mellom to verdier). Hash-indekser er optimalisert for eksakte oppslag, men kan ikke brukes til intervallsøk. Derfor er B-tree den mest brukte og fleksible indeksstrukturen i PostgreSQL.


### Oppgave 4.3: Datastrukturer for logging

**Foreslått datastruktur:**

En append-only loggstruktur, for eksempel en enkel heap-fil eller en loggstrukturert løsning (LSM-lignende prinsipp).

**Begrunnelse:**

En append-only loggstruktur, for eksempel en enkel heap-fil eller en loggstrukturert løsning er egnet i dette systemet fordi det hovedsakelig foregår mange innsettinger, og relativt få oppdateringer av eksisterende rader. I en append-only struktur skrives nye data fortløpende til slutten av filen, noe som gir effektive skriveoperasjoner og reduserer behovet for kostbare omskrivinger av eksisterende data. Dette gir god ytelse ved høy innsettingsfrekvens og passer godt for transaksjonsbaserte systemer hvor historikk bevares, slik som registrering av utleier over tid.

**Skrive-operasjoner:**

Logging innebærer svært mange skriveoperasjoner, for eksempel ved innlogginger, innsettinger og oppdateringer. I en append-only struktur legges nye hendelser alltid til på slutten av filen. Dette gjør skrivingen rask og effektiv, fordi databasen slipper å endre eksisterende data og unngår mye tilfeldig disktilgang. Sekvensielle skrivninger er spesielt gunstige for diskytelse, og systemet kan håndtere høy skrivebelastning uten at ytelsen faller kraftig.

**Lese-operasjoner:**

Lesing av logger skjer vanligvis sjeldnere enn skriving. Når man først leser logger, skjer det ofte for analyse eller feilsøking, og da kan man lese større deler av loggen sekvensielt. Ved behov kan loggtabellen indekseres eller partisjoneres for eksempel per dato, slik at spesifikke hendelser kan finnes raskere uten å måtte lese hele loggen.


### Oppgave 4.4: Validering i flerlags-systemer

**Hvor bør validering gjøres:**

Validering bør gjøres i flere lag i systemet, fordi hvert lag har ulike styrker og svakheter. Dersom man kun validerer ett sted, øker risikoen for enten dårlig brukeropplevelse eller manglende sikkerhet.

**Validering i nettleseren:**

Validering i nettleseren gir rask tilbakemelding til brukeren og forbedrer brukeropplevelsen, siden feil kan oppdages før data sendes til serveren. Ulempen er at denne typen validering kan omgås, for eksempel ved å sende forespørsler direkte til serveren. Nettleservalidering bør derfor ikke brukes alene som sikkerhetsmekanisme.

**Validering i applikasjonslaget:**

Validering i applikasjonslaget gjør det mulig å håndtere forretningsregler og sikkerhetskontroll før data lagres i databasen. Dette gir bedre kontroll over hva som faktisk tillates i systemet. Ulempen er at dersom databasen ikke også har egne constraints, kan ugyldige data likevel lagres via andre innganger, for eksempel scripts eller administrative verktøy.

**Validering i databasen:**

Validering i databasen gjennom NOT NULL, CHECK-constraints og fremmednøkler sikrer at ugyldige data ikke kan lagres, uansett hvordan forespørselen sendes. Dette gir høy dataintegritet. Ulempen er at feil oppdages sent i prosessen, noe som kan gi dårligere brukeropplevelse dersom det ikke håndteres riktig i applikasjonen.

**Konklusjon:**

Den beste løsningen er å validere i alle lag. Nettleseren gir god brukeropplevelse, applikasjonslaget håndterer forretningslogikk og sikkerhet, og databasen sikrer endelig dataintegritet. Sammen gir dette et robust og sikkert system.

### Oppgave 4.5: Refleksjon over læringsutbytte

**Hva har du lært så langt i emnet:**

Så langt i emnet har jeg fått en tydelig forståelse av hva et databasesystem er, og hvordan det består av både selve databasen, databashåndteringssystemet og brukerne som samhandler med systemet. Jeg har lært hvordan transaksjoner sikrer konsistens i databasen, og hvordan indekser påvirker ytelsen ved søk i store tabeller. Videre har jeg fått innsikt i hvordan ER-modellering og normalisering brukes for å strukturere data på en logisk og effektiv måte.

**Hvordan har denne oppgaven bidratt til å oppnå læringsmålene:**

Denne oppgaven har gitt praktisk erfaring med å designe en database fra bunnen av ved hjelp av ER-modellering, og deretter implementere den i PostgreSQL ved hjelp av SQL. Jeg har brukt primærnøkler, fremmednøkler og constraints for å sikre dataintegritet, og jeg har arbeidet med indekser for å forbedre ytelse. Oppgaven har dermed bidratt direkte til læringsmålene knyttet til både kunnskap og ferdigheter, spesielt innen databasedesign og bruk av SQL.

**Hva var mest utfordrende:**

Det mest utfordrende var å gå fra en tekstbasert casebeskrivelse til en strukturert datamodell som både oppfyller kravene og er normalisert. Det krevde vurdering av hvilke entiteter som var nødvendige, hvordan relasjoner skulle modelleres, og hvordan man skulle unngå redundans. I tillegg var det krevende å implementere tilgangskontroll og teste databasen i Docker-miljøet.

**Hva har du lært om databasedesign:**

Jeg har lært at god databasedesign handler om mer enn å lage tabeller; det handler om å strukturere informasjon på en måte som gir god datakvalitet, høy ytelse og enkelt vedlikehold. Ved å kombinere ER-modellering og normalformer kan man redusere redundans og unngå oppdateringsanomalier. Jeg har også sett hvordan små designvalg, som riktige indekser og constraints, har stor betydning for både sikkerhet og effektivitet i systemet.

## Del 5: SQL-spørringer og Automatisk Testing

**Plassering av SQL-spørringer:**

[Bekreft at du har lagt SQL-spørringene i `test-scripts/queries.sql`]


**Eventuelle feil og rettelser:**

Eventuelle feil og rettelser:
Ved første test inneholdt queries.sql fortsatt en eksempelekst fra repoet. Dette ble rettet ved å fjerne den slik at filen kun inneholder oppgavene 5.1–5.8. Etter dette kjørte alle spørringene uten feil.

## Del 6: Bonusoppgaver (Valgfri)

### Oppgave 6.1: Trigger for lagerbeholdning

**SQL for trigger:**

```sql
[Skriv din SQL-kode for trigger her, hvis du har løst denne oppgaven]
```

**Forklaring:**

[Skriv ditt svar her - forklar hvordan triggeren fungerer]

**Testing:**

[Skriv ditt svar her - vis hvordan du har testet at triggeren fungerer som forventet]

---

### Oppgave 6.2: Presentasjon

**Lenke til presentasjon:**

[Legg inn lenke til video eller presentasjonsfiler her, hvis du har løst denne oppgaven]

**Hovedpunkter i presentasjonen:**

[Skriv ditt svar her - oppsummer de viktigste punktene du dekket i presentasjonen]

---

**Slutt på besvarelse**
