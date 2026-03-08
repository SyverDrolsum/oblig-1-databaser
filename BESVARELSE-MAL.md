# Besvarelse - Refleksjon og Analyse

**Student:** [Syver Drolsum Klungsøyr]

**Studentnummer:** [405069]

**Dato:** [08/03/2026]

---

## Del 1: Datamodellering

### Oppgave 1.1: Entiteter og attributter

**Identifiserte entiteter:**

[Skriv ditt svar her - list opp alle entitetene du har identifisert
- Sykler 
- Låser
- Brukere
- Stasjoner
- Utleie
]

**Attributter for hver entitet:**

[
  Sykler - sykkel_id, lås_id(NULL når utleid), stasjon_id(NULL når utleid), sykkel_modell, sykkel_innkjøpsdato
  Låser - lås_id, stasjon_id
  Brukere - bruker_id, telefonnummer, epost, fornavn, etternavn
  Stasjoner - stasjon_id, sted, addresse
  Utleie - utleie_id, sykkel_id, bruker_id, utleie_start, start_stasjon_id, slutt_stasjon_id, slutt_stasjon_navn, leiebeløp  
]

---

### Oppgave 1.2: Datatyper og `CHECK`-constraints

**Valgte datatyper og begrunnelser:**

[Skriv ditt svar her - forklar hvilke datatyper du har valgt for hver attributt og hvorfor
- Alle ID-er serial sien de fungerer som primærnøkler for å identifisere hver rad unikt. Serial inkremeres hver gang en ny rad blir laget
- fornavn og etternavn har varchar(50), mens epost har varchar(100) siden det dekker 99,9% av alle tilfeller
- stasjonsstedet har også varchar(100) siden det plutselig kan bli veldig langt
-  telefonnummer har varchar(15) siden det dekker de aller fleste mobilnumre. Grunnen til at det er varchar og ikke int er siden et telefonnummer er en streng av sifre for å identifisere en bruker, ikke ett tall man skal regne med
- Alle start og slutt_stasjon er 
- utleie_start og utleie_slutt har timestamp for å regne ut tiden mellom hverandre
- utleiebeløp NUMERIC(8,2), slik at vi får to desimaltall.
]

**`CHECK`-constraints:**

[Skriv ditt svar her - list opp alle CHECK-constraints du har lagt til og forklar hvorfor de er nødvendige
Bruker
- Epost på inneholde "@".
- Navn (fornavn og etternavn) må være lengre enn 0.
CHECK (LENGTH(fornavn) > 0)
- Telefonnummer bør ha en passe lengde
CHECK (LENGTH(telefonnummer) BETWEEN 7 AND 15)


Sykkel
- Sjekke at en sykkel har enten både lås og stasjon når den er levert, men ingen av delene når den er  utleid. 
  CHECK ((lås_id IS NULL AND stasjon_id IS NULL) OR (lås_id IS NOT NULL AND stasjon_id IS NOT NULL))

Stasjon
- Sted kan ikke være tomt
CHECK (LENGTH(sted) > 0)

Utleie
- Utleie-tidspunktene. Sjekker at utleietidspunktet skjer før innleveringstidspunktet.
CHECK (utleie_slutt IS NULL OR utleie_slutt >= utleie_start)
- Brukeren kan ikke tjene på å leie en sykkel.
CHECK (Utleiebeløp >= 0)
]

**ER-diagram:**

[erDiagram
    sykler {
        int sykkel_id
        int lås_id
        varchar(50) sykkel_modell
        timestamp sykkel_innkjøpsdato
    }
    låser {
        int lås_id
        int stasjon_id
    }
    brukere {
        int bruker_id
        varchar(50) fornavn
        varchar(50) etternavn
        varchar(100) epost
        varchar(15) telefonnummer
    }
    stasjoner {
        int stasjon_id
        varchar(100) sted
        varchar(50) addresse
    }
    utleie {
        int utleie_id
        int sykkel_id
        int bruker_id
        int start_stasjon_id
        int slutt_stasjon_id
        timestamp utleie_start
        timestamp utleie_slutt
        numeric leiebelop
    }]

---

### Oppgave 1.3: Primærnøkler

**Valgte primærnøkler og begrunnelser:**

[Primærnøklen til hver entitet er sin ID, for eksempel bruker har PK bruker_id. Hver trenger en indikator slik at hver rad kan skilles tydelig.]

**Naturlige vs. surrogatnøkler:**

[Alle primærnøklene jeg brukte har "_id". De er stabile og unike. Kunne brukt telefonnummer eller epost, men de kan endres eller kanskje det kunne oppstått duplikater.]

**Oppdatert ER-diagram:**

[erDiagram
    sykler {
        int sykkel_id PK
        int lås_id
        varchar(50) sykkel_modell
        timestamp sykkel_innkjøpsdato
    }
    låser {
        int lås_id PK
        int stasjon_id
    }
    brukere {
        int bruker_id PK
        varchar(50) fornavn
        varchar(50) etternavn
        varchar(100) epost
        varchar(15) telefonnummer
    }
    stasjoner {
        int stasjon_id PK
        varchar(100) sted
        varchar(50) addresse
    }
    utleie {
        int utleie_id PK
        int sykkel_id
        int bruker_id
        int start_stasjon_id
        int slutt_stasjon_id
        timestamp utleie_start
        timestamp utleie_slutt
        numeric leiebelop
    }]

---

### Oppgave 1.4: Forhold og fremmednøkler

**Identifiserte forhold og kardinalitet:**

[
  - Stasjon til lås er det 1 til mange siden en stasjon kan ha mange låser, men en lås kan bare være på en stasjon
  - Samme med stasjon til sykler. En sykkel kan bare være på en stasjon om gangen, men en stasjon kan oppbevare mange sykler
  - brukere til utleie er en til mange siden en bruker kan ha flere utleier, men hver utleie kan bare bli gjort av en bruker
  - Sykler til utleie er en til mange siden en sykkel kan bli leid ut flere ganger, men en spesifikk utleie gjøres bare med en sykkel
  - Låser til sykler er en til en siden en lås kan bare holde en sykkel, og en sykkel kan bare bli låst av en lås om gangen
  ]

**Fremmednøkler:**

[I hver entitet er alle FK de andre attributtene (i dette tilfellet _id) som referer til tilsvarende PK i en annen tabell. Hver FK viser til mange siden i i ett 1-til-mange forhold. La oss ta låser til stasjoner som et eksempel. låser.stasjoner_id er FK som referer til stasjoner.stasjoner_id. Dette betyr at lås_1 og lås_2 kan begge peke til stasjon_1. Dermed kan en stasjon ha mange låser, men en lås kan bare være på en stasjon.
Lås-sykler er litt annerledes. Det er den eneste som er en-til-en. Man kan tenke at den burde være mange-til-mange siden en lås kan låse mange sykler over tid, og en sykkel kan bli låst av flere låser over tid. Isteden må man tenke at det er i et spesifikk øyeblikk. Hvis en lås blir brukt å å låse en sykkel, da kan den ikke låse noen andre. Og en sykkel som allerede er låst trenger ikke å bli låst av flere låser av gangen. For å få til dette må sykler.lås_id være UNIQUE slik at det blir en-til-en.
]

**Oppdatert ER-diagram:**

[erDiagram
    sykler {
        int sykkel_id PK
        int lås_id FK UNIQUE
        varchar(50) sykkel_modell
        date sykkel_innkjøpsdato
    }
    låser {
        int lås_id PK
        int stasjon_id FK
    }
    brukere {
        int bruker_id PK
        varchar(50) fornavn
        varchar(50) etternavn
        varchar(100) epost
        varchar(15) telefonnummer
    }
    stasjoner {
        int stasjon_id PK
        varchar(100) sted
        varchar(50) addresse
    }
    utleie {
        int utleie_id PK
        int sykkel_id FK
        int bruker_id FK
        int start_stasjon_id FK
        int slutt_stasjon_id FK
        timestamp utleie_start
        timestamp utleie_slutt
        numeric leiebelop
    }

    stasjoner ||--o{ sykler : "har"
    brukere ||--o{ utleie : "har"
    sykler ||--o{ utleie : "leies"
    låser }o--|| stasjoner : "er på"
    låser ||--|| sykler : "låser"]

---

### Oppgave 1.5: Normalisering

**Vurdering av 1. normalform (1NF):**

[Skriv ditt svar her - forklar om datamodellen din tilfredsstiller 1NF og hvorfor
Den tilfredstiller 1NF. Grunner til dette er:
- Det er bare atomiske verdier, for eksempel har vi splittet navn og etternavn til to forskjellige kolonner
- Den har ingen lister med verdier
- Det er ingen repeterende grupper
- Alle dataene i den samme kolonnen har lik datatype
]

**Vurdering av 2. normalform (2NF):**

[Skriv ditt svar her - forklar om datamodellen din tilfredsstiller 2NF og hvorfor
Den tilfredstiller 2NF:
- Den er i 1NF
- Det er ingen sammensatte nøkler, noe som gjør at det ikke kan oppstå partielle avhengigheter. Alle ikke-nøkkel-attributter er fullt avhengig av primærnøkkelen i sin tabell.]

**Vurdering av 3. normalform (3NF):**

[Skriv ditt svar her - forklar om datamodellen din tilfredsstiller 3NF og hvorfor
Den tilfredstiller 3NF:
- Den er i 2NF
- Alle ikke-nøkkel-attributter er bare avhengig av primærnøkkelen i sin tabell. 
]

**Eventuelle justeringer:**

[Skriv ditt svar her - hvis modellen ikke var på 3NF, forklar hvilke justeringer du har gjort]

---

## Del 2: Database-implementering

### Oppgave 2.1: SQL-skript for database-initialisering

**Plassering av SQL-skript:**

[Bekreft at du har lagt SQL-skriptet i `init-scripts/01-init-database.sql`
Bekreftet]

**Antall testdata:**

- Kunder: [5]
- Sykler: [100]
- Sykkelstasjoner: [5]
- Låser: [l00]
- Utleier: [50]

---

### Oppgave 2.2: Kjøre initialiseringsskriptet

**Dokumentasjon av vellykket kjøring:**

[Skriv ditt svar her - f.eks. skjermbilder eller output fra terminalen som viser at databasen ble opprettet uten feil
Først funket ikke docker-compose exec siden første testdata kunne lett få overlapp med utleie CHECK-en. Måtte endre for at det skulle funke. Viste uansett at CHECK-en funket.

oblig01=# \dt
               List of relations
 Schema |         Name         | Type  | Owner
--------+----------------------+-------+-------
 public | bruker_kunde_mapping | table | admin
 public | brukere              | table | admin
 public | låser                | table | admin
 public | stasjoner            | table | admin
 public | sykler               | table | admin
 public | utleie               | table | admin
(6 rows)

oblig01=# SELECT COUNT(*) FROM brukere;
 count
-------
     5
(1 row)

oblig01=# SELECT COUNT(*) FROM sykler;
 count
-------
   100
(1 row)

oblig01=#
oblig01=# SELECT * FROM utleie LIMIT 5;
 utleie_id | sykkel_id | bruker_id | start_stasjon_id | slutt_stasjon_id |        utleie_start        |        utleie_slutt        | leiebelop
-----------+-----------+-----------+------------------+------------------+----------------------------+----------------------------+-----------
         1 |         1 |         1 |                1 |                4 | 2026-03-02 06:57:04.25633  | 2026-03-02 08:49:14.732848 |     69.72
         2 |         2 |         4 |                2 |                3 | 2026-03-01 21:42:50.254351 | 2026-03-01 22:38:36.105621 |     73.84
         3 |         3 |         2 |                3 |                3 | 2026-03-02 08:28:34.852943 | 2026-03-02 09:07:10.181716 |     12.54
         4 |         4 |         2 |                4 |                2 | 2026-03-02 00:44:47.704401 | 2026-03-02 01:14:56.18119  |     48.49
         5 |         5 |         3 |                5 |                3 | 2026-03-01 19:57:14.658301 | 2026-03-01 21:06:10.639971 |     16.83

oblig01=# SELECT COUNT(*) FROM låser;
 count
-------
   100
(1 row)

oblig01=# SELECT COUNT(*) FROM stasjoner;
 count
-------
     5
(1 row)
]

**Spørring mot systemkatalogen:**

```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public' 
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

**Resultat:**

```
[Skriv resultatet av spørringen her - list opp alle tabellene som ble opprettet
oblig01=# SELECT table_name
oblig01-# FROM information_schema.tables
oblig01-# WHERE table_schema = 'public'
oblig01-#   AND table_type = 'BASE TABLE'
oblig01-# ORDER BY table_name;
      table_name
----------------------
 bruker_kunde_mapping
 brukere
 låser
 stasjoner
 sykler
 utleie
(6 rows)]
```

---

## Del 3: Tilgangskontroll

### Oppgave 3.1: Roller og brukere

**SQL for å opprette rolle:**

```sql
[Skriv din SQL-kode for å opprette rollen 'kunde' her
CREATE ROLE kunde;
]
```

**SQL for å opprette bruker:**

```sql
[Skriv din SQL-kode for å opprette brukeren 'kunde_1' her
CREATE USER kunde_1 WITH PASSWORD 'kunde123';
GRANT kunde TO kunde_1;]
```

**SQL for å tildele rettigheter:**

```sql
[Skriv din SQL-kode for å tildele rettigheter til rollen her
GRANT SELECT ON brukere TO kunde;
GRANT SELECT ON utleie TO kunde;
GRANT SELECT ON sykler TO kunde;
GRANT SELECT ON stasjoner TO kunde;]
```

---

### Oppgave 3.2: Begrenset visning for kunder

**SQL for VIEW:**

```sql
CREATE TABLE bruker_kunde_mapping (
    brukernavn TEXT PRIMARY KEY,
    kunde_id INT REFERENCES brukere(bruker_id)
)

INSERT INTO bruker_kunde_mapping VALUES ('bruker_1', 1);
INSERT INTO bruker_kunde_mapping VALUES ('bruker_2', 2);
INSERT INTO bruker_kunde_mapping VALUES ('bruker_3', 3);

[Skriv din SQL-kode for VIEW her
CREATE VIEW kunde_self_view
SELECT brukere.*
FROM brukere 
WHERE bruker_id = (
    SELECT kunde_id FROM bruker_kunde_mapping 
    WHERE brukernavn = current_user
)
]
```

**Ulempe med VIEW vs. POLICIES:**

[Skriv ditt svar her - diskuter minst én ulempe med å bruke VIEW for autorisasjon sammenlignet med POLICIES
VIEW funker bare hvis brukeren ikke har tilgang til originaltabellen]

---

## Del 4: Analyse og Refleksjon

### Oppgave 4.1: Lagringskapasitet

**Gitte tall for utleierate:**

- Høysesong (mai-september): 20000 utleier/måned
- Mellomsesong (mars, april, oktober, november): 5000 utleier/måned
- Lavsesong (desember-februar): 500 utleier/måned

**Totalt antall utleier per år:**

[Skriv din utregning her
Høysesong 20000 * 5 = 100 000 utleier
Mellomsesong 5000 * 4 = 20 000 utleier
Lavsesong 500 * 3 = 1500 utleier
Totalt = 121 500 utleier]

**Estimat for lagringskapasitet:**

[Skriv din utregning her - vis hvordan du har beregnet lagringskapasiteten for hver tabell

Utleie:
utleie_id serial = 4 Bytes
sykkel_id int = 4 bytes
bruker_id int = 4 bytes
start_stasjon_id int = 4 bytes
slutt_stasjon_id int = 4 bytes
utleie_start timestamp = 4 bytes
utleie_slutt timestamp = 4 bytes
leiebeløp Numeric = 5 bytes
= 33 bytes/utleie

Stasjoner:
stasjon_id serial = 4 bytes
sted varchar(100) = MAXIMUM 102 bytes
adresse varchar(100) = MAXIMUM 102 bytes
total = Maximum of 208 bytes/stasjon

brukere:
bruker_id serial = 4 bytes
fornavn varchar(50) = Maximum 52 bytes
etternavn varchar(50) = Maximum 52 bytes
epost varchar(100) = MAXIMUM 102 bytes
telefonnummer varchar(15) = Maximum 17 bytes
total = 225 bytes/bruker

låser:
lås_id serial = 4 bytes
stasjon_id int = 4 bytes
total = 8 bytes/lås

sykler:
sykkel_id serial = 4 bytes
lås_id int = 4 bytes
sykkel_modell varchar(50) = 52 bytes
sykkel_innkjopsdato date = 3 bytes
total = 63 bytes/sykkel
]

**Totalt for første år:**

[
utleie = 33 bytes/utleie * 121500 utleie/år = 4009500 bytes/år
= 4MB/år

La oss si det er 10 000 brukere
brukere = 225 bytes/bruker * 10 000 brukere = 2,25MB
Mange av de som er registrert i år vil nok også bruke syklene neste år også, så det vil nok ikke økt så fort de neste årene muligens.
Og dette er maximalt av hva som kreves hvis alle brukerne har ekstremt lange navn, adresser, og eposter. Så mest sannsynlig ikke så mye lagringsplass hvis det er så mange som 10 000 brukere.

Stasjoner, låser, og sykler er basically ubrukelig å sjekke siden de tar så liten lagringsplass.
Stasjoner krever nesten like mange maksimale bytes per enhet, men det er langt færre av dem. Låser krever nesten ingenting og med mindre det er flere tusener sykler vil de ikke kreve så mye de heller. Til sammen vil disse tre ha mindre 1MB total lagringsplass.

Den totale lagringskapasiteten som kreves er 5-8MB det første året. Moderne lagringskapasitet skal ikke ha noe problem med dette lagringskravet. 




]

---

### Oppgave 4.2: Flat fil vs. relasjonsdatabase

**Analyse av CSV-filen (`data/utleier.csv`):**

**Problem 1: Redundans**

[Skriv ditt svar her - gi konkrete eksempler fra CSV-filen som viser redundans
Brukerdata blir gjentatt flere ganger. Kari og Ole blir nevnt. ]

**Problem 2: Inkonsistens**

[Skriv ditt svar her - forklar hvordan redundans kan føre til inkonsistens med eksempler
Hvis Ole bytter telefonnummer må alle radene endres. Hvis ikke får Ole flere telefonnumre, noe som ikke skal være mulig i denne modellen. ]

**Problem 3: Oppdateringsanomalier**

[Skriv ditt svar her - diskuter slette-, innsettings- og oppdateringsanomalier
Litt samme som i forrige med telefonnummrene med oppdatering
Sletting - Hvis alle radene med en person blir slettet blir brukeren effektivt borte
Innsetting - Hvis vi vil ha en ny stasjon må vi vente til noen setter sykkelen der]

**Fordeler med en indeks:**

[Skriv ditt svar her - forklar hvorfor en indeks ville gjort spørringen mer effektiv
Oppslag blir mye kjappere. Hvis vi tar en indeks på en spesifikk sykkel på utleie for å se alle utleiene som blir brukt med den sykkelen, da istedenfor å måtte gå gjennom alle utleiene og sjekke kan vi slå opp direkte i indeksen.  
]

**Case 1: Indeks passer i RAM**

[Skriv ditt svar her - forklar hvordan indeksen fungerer når den passer i minnet
RAM er ekstremt mye raskere enn en harddisk. Hvis indeksen er i minnet(RAM) vil den være mye kjappere siden den da kan indeksen søke direkte i minnet og uten å lese fra disken.
]

**Case 2: Indeks passer ikke i RAM**

[Skriv ditt svar her - forklar hvordan flettesortering kan brukes
Hvis indeksen ikke passer i RAM må deler av den være i RAM og deler i harddisken. Da går det ekstra tid til å flytte data mellom dem.
Flettesortering (mergesort) kan funke siden den deler opp dataen som kan da sorteres i mennet. De sorterte delene kan da skrives til disken. 
]

**Datastrukturer i DBMS:**

[Skriv ditt svar her - diskuter B+-tre og hash-indekser
B+-tre er oftere brukt i relasjonsdatabaser. Hash-indekser er veldig kjappe når man skal finne noe eksakt, men tregere ved intervallsøk siden dataen da ikke er sortert. 

]

---

### Oppgave 4.3: Datastrukturer for logging

**Foreslått datastruktur:**

[Skriv ditt svar her - f.eks. heap-fil, LSM-tree, eller annen egnet datastruktur
Jeg ville valgt et LSM-tre. 
]

**Begrunnelse:**

**Skrive-operasjoner:**

[Skriv ditt svar her - forklar hvorfor datastrukturen er egnet for mange skrive-operasjoner
Dette er siden det er veldig effektivt vet innsetting, noe som skjer veldig ofte i dette databasesystemet. 
Ny data blir satt inn sekvensielt og etter så og så mange blir de flushet til disken i større blokker. Dette gjør at det trengs færre skrivinger til disken. Basically slik som forklart i forrige oppgave.]

**Lese-operasjoner:**

[Skriv ditt svar her - forklar hvordan datastrukturen håndterer sjeldne lese-operasjoner
Den vil først sjekke dataen i minnet siden det går veldig kjapt. Hvis den ikke finner dataen vil den deretter sjekke de sorterte filene på disken. Litt tregere enn en annen datastruktur som er optimalisert for lese-operasjoner, men ikke så ille siden det ikke skjer så ofte. 
]

---

### Oppgave 4.4: Validering i flerlags-systemer

**Hvor bør validering gjøres:**

[Skriv ditt svar her - argumenter for validering i ett eller flere lag
Validering bør skje på flere lag. 
Starter med frontend/nettleseren. Deretter applikasjonslaget, før databaselaget til slutt.
]

**Validering i nettleseren:**

[Skriv ditt svar her - diskuter fordeler og ulemper
Her bør det gi kjapp tilbakemelding til brukeren, for eksempel ved å sjekke at eposten har riktig format eller at et telefonnummer har riktig antall tall. Dette er mer for å forbedre brukeropplevelsen, men skal ikke stoles fullt på siden det kan manipuleres og omgås.]

**Validering i applikasjonslaget:**

[Skriv ditt svar her - diskuter fordeler og ulemper
Applikasjonslaget er der det er viktigst med validering. Det tar hånd om logikken, for eksempel at en sykel som leies, ikke kan leies på nytt samtidig. Dette er et bra sted siden det ikke kan bli manipulert av brukeren. Kan være vanskelig å vedlikeholde med kompleks kode etterhvert.
]

**Validering i databasen:**

[Skriv ditt svar her - diskuter fordeler og ulemper
Databaselaget er der man bruker SQL constraints for å sikre at ugyldig data ikke kan lagres selv om de slipper gjennom tidligere lag. Dette skjer ganske seint i databasen, så kan være litt dårlig for brukeropplevelsen hvis brukeren får en feilmelding litt senere.]

**Konklusjon:**

[Skriv ditt svar her - oppsummer hvor validering bør gjøres og hvorfor
Burde nok bruke en kombinasjon av validering i flere lag i systemet. Nettleseren gir rask tilbakemelding til brukeren, applikasjonslaget håndterer logikken for å sjekke om forespørsler er gyldige, mens databasen sikrer dataintegritet ved bruk av constraints. Ved bruk av alle lagene får man bedre sikkerhet, bedre ytelse, og mer pålitelig data.
]

---

### Oppgave 4.5: Refleksjon over læringsutbytte

**Hva har du lært så langt i emnet:**

[Skriv din refleksjon her - diskuter sentrale konsepter du har lært
Jeg har lært hvordan Relasjonsdatabaser strukturer data ved bruk av tabeller, primær og fremmednøkler. Lært også hvordan man bruker SQL til å opprette tabeller og sette inn data. Hvordan ER-modellering funker.
Lært mer om hvordan indekser funker og hvorfor de er viktige for effektivisering. Hvor validering bør gjøres. 
]

**Hvordan har denne oppgaven bidratt til å oppnå læringsmålene:**

[Skriv din refleksjon her - koble oppgaven til læringsmålene i emnet

]

Se oversikt over læringsmålene i en PDF-fil i Canvas https://oslomet.instructure.com/courses/33293/files/folder/Plan%20v%C3%A5ren%202026?preview=4370886

Linken var utilgjengelig.
Fant dette på faget på oslomet sine nettsider.
Læringsutbytte
Etter å ha gjennomført dette emnet har studenten følgende læringsutbytte definert i form av kunnskap, ferdigheter og generell kompetanse:

Kunnskap

Studenten kan:

gjøre rede for hva et databasesystem er og hvilke deler det består av
gjøre rede for hva nosql-databaser er og hvor dette benyttes
forklare hva transaksjoner er og hvordan de utføres
gjøre rede for bruk av indekser og ulike måter å lagre filene fysisk
forklare hva et datavarehus er og hvordan dette skiller seg fra et databasesystem
gjøre rede for hvordan ER-modellering kombinert med normalformer gir relasjonsdatabaser med god struktur
Ferdigheter

Studenten kan:

designe databaser ved hjelp av ER-modellering
opprette databaser og benytte disse ved hjelp av språket SQL
opprette tabeller, håndtere data i databaser, håndtere brukere og rettigheter ved hjelp av SQL
utføre select og subselect spørringer ved hjelp av SQL
tegne ER-modeller og generere databasescript ved bruk av software
Generell kompetanse

Studenten kan:

formidle hvordan databaser dokumenteres og designes med ER-modeller

Mitt svar:
Jeg har fått en bedre forståelse av
- Hvordan et databasesystem er satt sammen
- Bruker ER-modellering
- Kunne lese og opprette databaser ved bruk av SQL

**Hva var mest utfordrende:**

[Skriv din refleksjon her - diskuter hvilke deler av oppgaven som var mest krevende
Jeg syntes at selve SQL-kodinga var vanskelig 
]

**Hva har du lært om databasedesign:**

[Skriv din refleksjon her - reflekter over prosessen med å designe en database fra bunnen av
Det er ganske mange steg som må tas hensyn til. Først er det jo å lage en god modell. Jeg ser hvor viktig det er å lage en god modell fra starten av.]


---

## Del 5: SQL-spørringer og Automatisk Testing

**Plassering av SQL-spørringer:**

[Bekreft at du har lagt SQL-spørringene i `test-scripts/queries.sql`

YESSIR
]


**Eventuelle feil og rettelser:**

[Skriv ditt svar her - hvis noen tester feilet, forklar hva som var feil og hvordan du rettet det. 

---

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
