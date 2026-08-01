# Konwencje nazewnictwa bazy danych

Ustalone 2026-08-01. Obowiązują dla wszystkich obiektów w schemacie.

## Zasady ogólne

1. **Prefiks aplikacji**: każda tabela zaczyna się od `as_` (AxisStudio).
2. **Kod tabeli**: każda tabela (poza junction/pośrednimi) ma swój 3-literowy kod. Każda kolumna
   tej tabeli zaczyna się od tego kodu, np. `categories` → kod `cat` → `cat_id`, `cat_name`.
3. **Klucze obce**: nazwa kolumny FK = `<kod_lokalny>_<kod_docelowy>_id`, np. `var_pro_id` w
   `as_variants` wskazuje na `as_product`. Self-referencing FK: `cat_cat_id` w `as_categories`.
4. **Tabele pośrednie (junction)** łączące dwie inne tabele: pełna nazwa `as_<encja1>_<encja2>`
   (bez skracania), a kod kolumn to sklejenie kodów obu encji, np. `as_product_components` →
   kod `poco` (**p**roduct + **co**mponents) → `poco_id`, `poco_pro_id`, `poco_cmp_id`.
5. **Wielkość liter**: nazwy tabel/kolumn/ograniczeń — małymi literami. Wartości w kolumnach typu
   enum/status — WIELKIMI LITERAMI (np. `'DRAFT'`, `'PHOTO'`, `'MODEL_3D'`, `'PURCHASE'`).
   (Techniczna uwaga: Oracle i tak fałduje niecytowane identyfikatory do wielkich liter w
   słowniku danych — pisanie małymi literami w skryptach to tylko konwencja czytelności kodu.)
6. **Komentarze**: każda tabela i każda kolumna ma `COMMENT ON TABLE` / `COMMENT ON COLUMN`
   opisujący jej przeznaczenie (po polsku).
7. **Ograniczenia i indeksy**: `uq_<kod>_<kolumna>` (unique), `ck_<kod>_<kolumna>` (check),
   `fk_<kod>_<kod_docelowy>` (foreign key), `ix_<kod>_<kolumna>` (index). To konwencja techniczna,
   nie wymaga akceptacji przy każdej nowej tabeli — po prostu się jej trzymamy.

## Mapa tabel

| Domena | Tabela | Kod | Plik |
|---|---|---|---|
| Katalog | `as_categories` | `cat` | `db/schema/01_catalog.sql` |
| Katalog | `as_colors` | `col` | `db/schema/01_catalog.sql` |
| Katalog | `as_product` | `pro` | `db/schema/01_catalog.sql` |
| Katalog | `as_variants` | `var` | `db/schema/01_catalog.sql` |
| Katalog | `as_media` | `med` | `db/schema/01_catalog.sql` |
| Produkcja/BOM | `as_filaments` | `fil` | `db/schema/02_manufacturing.sql` |
| Produkcja/BOM | `as_print_specs` | `prs` | `db/schema/02_manufacturing.sql` |
| Produkcja/BOM | `as_components` | `cmp` | `db/schema/02_manufacturing.sql` |
| Produkcja/BOM | `as_product_components` (junction) | `poco` | `db/schema/02_manufacturing.sql` |
| Klienci/Analityka | `as_customers` | `cus` | `db/schema/03_analytics.sql` |
| Klienci/Analityka | `as_sessions` | `ses` | `db/schema/03_analytics.sql` |
| Klienci/Analityka | `as_page_views` | `pgv` | `db/schema/03_analytics.sql` |
| Klienci/Analityka | `as_events` | `evt` | `db/schema/03_analytics.sql` |
| Klienci/Analityka | `as_orders` | `ord` | `db/schema/03_analytics.sql` |
| Klienci/Analityka | `as_order_items` | `oit` | `db/schema/03_analytics.sql` |

Pełna lista kolumn dla każdej tabeli: zobacz [`schemat-bazy-danych.md`](schemat-bazy-danych.md) albo
bezpośrednio pliki DDL w `db/schema/`.

## Przy dodawaniu nowej tabeli w przyszłości

1. Wybierz nieużywany jeszcze 3-literowy kod (sprawdź tabelę wyżej, żeby uniknąć kolizji).
2. Dodaj wiersz do mapy tabel powyżej.
3. Zastosuj zasady 1–7 z sekcji "Zasady ogólne".
4. Zaktualizuj też `docs/schemat-bazy-danych.md`.
