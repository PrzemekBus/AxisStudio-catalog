# Schemat bazy danych

Skrypty DDL uruchamiaj w kolejności numerycznej (dependencje FK idą w tę stronę):

1. `01_catalog.sql` — produkty, warianty, kolory, media (zdjęcia/modele 3D)
2. `02_manufacturing.sql` — filament, czas druku, dodatkowe części (BOM)
3. `03_analytics.sql` — klienci, sesje, odsłony, kliknięcia, zamówienia

Wszystkie tabele mają prefiks `as_` i 3-literowe kody kolumn (np. `as_product` → `pro_id`,
`pro_name`...) — pełne zasady w [`../../docs/konwencje-nazewnictwa.md`](../../docs/konwencje-nazewnictwa.md).

## Jak uruchomić (SQLcl / SQL Developer)

```sql
CONNECT twoj_schemat/haslo@nazwa_polaczenia
@db/schema/01_catalog.sql
@db/schema/02_manufacturing.sql
@db/schema/03_analytics.sql
```

Zobacz [`docs/schemat-bazy-danych.md`](../../docs/schemat-bazy-danych.md) po opis relacji między tabelami.

To jest **pierwsza wersja robocza** — traktuj jako punkt wyjścia do dalszej rozmowy, nie ostateczny projekt. Kolejne zmiany schematu powinny trafiać do `db/migrations/` jako osobne, numerowane pliki (nie edytuj tych plików wstecznie, jeśli baza już działa na produkcji).
