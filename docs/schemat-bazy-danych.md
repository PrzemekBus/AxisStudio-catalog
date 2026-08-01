# Schemat bazy danych — opis relacji

Zobacz źródło DDL w [`db/schema/`](../db/schema/) oraz zasady nazewnictwa w
[`konwencje-nazewnictwa.md`](konwencje-nazewnictwa.md). Poniżej skrócony opis tabel i relacji.

## Katalog (`01_catalog.sql`)

| Tabela             | Kod   | Opis                                                                    |
|----------------------|-------|--------------------------------------------------------------------------|
| `as_categories`         | `cat` | Kategorie produktów, self-referencing (drzewo kategorii/podkategorii) |
| `as_colors`               | `col` | Słownik kolorów (nazwa + hex)                                        |
| `as_product`                | `pro` | Model 3D: nazwa, opis, slug, status (DRAFT/PUBLISHED/ARCHIVED)     |
| `as_variants`                 | `var` | Konkretna sprzedawalna kombinacja produkt + kolor, z SKU i ceną   |
| `as_media`                      | `med` | Zdjęcia / modele 3D / wideo, powiązane z produktem lub wariantem |

`as_product 1 --- N as_variants`, `as_product 1 --- N as_media`,
`as_variants 1 --- N as_media` (media mogą być per-wariant, np. to samo zdjęcie w innym kolorze).

## Produkcja / BOM (`02_manufacturing.sql`)

| Tabela                     | Kod    | Opis                                                                |
|------------------------------|--------|------------------------------------------------------------------------|
| `as_filaments`                   | `fil`  | Rodzaje filamentu (materiał, kolor, cena/kg)                        |
| `as_print_specs`                     | `prs`  | Zużycie filamentu (g) i czas druku (min) dla produktu/wariantu     |
| `as_components`                         | `cmp`  | Słownik dodatkowych części: śrubki, tuleje, pręty, magnesy itd.  |
| `as_product_components` (junction)         | `poco` | Ile sztuk danej części potrzeba do konkretnego produktu/wariantu |

Te dane są opcjonalnie per-wariant — jeśli zużycie filamentu/części jest takie samo dla wszystkich
kolorów danego modelu, `*_var_id` zostaje `NULL` i wpis dotyczy całego produktu.

## Klienci / Analityka (`03_analytics.sql`)

| Tabela             | Kod   | Opis                                                                       |
|----------------------|-------|-------------------------------------------------------------------------------|
| `as_customers`          | `cus` | Klient sklepu: imię, e-mail, telefon, adres wysyłki                       |
| `as_sessions`             | `ses` | Sesja odwiedzającego (generowana po stronie frontendu)                   |
| `as_page_views`             | `pgv` | Odsłony podstron w ramach sesji                                         |
| `as_events`                   | `evt` | Eventy powiązane z produktem: VIEW, CLICK, ADD_TO_CART, PURCHASE      |
| `as_orders`                      | `ord` | Zamówienia, powiązane z klientem (`ord_cus_id`)                      |
| `as_order_items`                    | `oit` | Pozycje zamówienia (produkt + wariant + ilość + cena)               |

`as_customers 1 --- N as_orders`, `as_sessions 1 --- N as_page_views`,
`as_sessions 1 --- N as_events`, `as_orders 1 --- N as_order_items`.

## Status

To jest **pierwsza wersja robocza** schematu — wystarczająca, żeby zacząć ładować dane testowe i
budować REST API. Ustalona konwencja nazewnictwa (prefiks `as_`, kody tabel, komentarze na
tabelach/kolumnach) obowiązuje od 2026-08-01 — patrz [`konwencje-nazewnictwa.md`](konwencje-nazewnictwa.md).

Rzeczy odłożone na później (do rozważenia w kolejnych iteracjach): kody rabatowe/promocje, tagi
produktów, pola SEO, osobny `payment_status` niezależny od statusu realizacji zamówienia.
