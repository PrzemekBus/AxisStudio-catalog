# CLAUDE.md

Ten plik ładuje się automatycznie na starcie każdej sesji Claude Code w tym repo — to tutaj
trzymamy trwały kontekst projektu (w odróżnieniu od pamięci globalnej Claude, która żyje poza
repozytorium). Aktualizuj go, gdy zapadają nowe decyzje architektoniczne albo zmienia się zakres
projektu.

## Co to za projekt

Baza danych (Oracle Autonomous Database) pod katalog produktów Axis Studio — modele 3D drukowane
na zamówienie. Właściciel: Grzegorz (gramp.fot@gmail.com). Trzy domeny danych w jednej bazie:

1. **Katalog** — produkty, warianty kolorystyczne, zdjęcia/modele 3D. Konsumowany przez stronę WWW.
2. **Produkcja/BOM** — zużycie filamentu, czas druku, dodatkowe części (śrubki, tuleje, pręty).
   Dane wewnętrzne, do liczenia kosztów produkcji.
3. **Analityka** — ruch na stronie: odwiedziny, kliknięcia w produkty, zamówienia.

Pełny opis architektury: [`docs/architektura.md`](docs/architektura.md).
Pełny opis schematu: [`docs/schemat-bazy-danych.md`](docs/schemat-bazy-danych.md).

## Kluczowe decyzje podjęte do tej pory

- **ORDS zamiast osobnego backendu** — Autonomous DB ma wbudowany REST (ORDS), więc na start
  strona WWW pobiera dane bezpośrednio z bazy przez REST, bez pośredniego serwera aplikacyjnego.
- **Zdjęcia/modele 3D nie w bazie** — w `as_media` trzymamy tylko ścieżkę/URL (`med_path`), pliki
  mają siedzieć w Object Storage / CDN, nie jako BLOB.
- **IP nigdy w formie jawnej** — w analityce (`as_sessions.ses_ip_hash`) trzymamy tylko hash IP,
  nie surowy adres.
- **Konwencja nazewnictwa bazy (ustalona 2026-08-01)** — prefiks `as_` na tabelach, 3-literowe
  kody tabel jako prefiks kolumn (np. `as_product` → `pro_id`), wartości enum wielkimi literami
  (`'DRAFT'`, `'PHOTO'`...), komentarze na każdej tabeli/kolumnie. Pełne zasady i mapa kodów:
  [`docs/konwencje-nazewnictwa.md`](docs/konwencje-nazewnictwa.md) — **zawsze sprawdzaj ten plik
  przed dodaniem nowej tabeli**, żeby nie zdublować kodu.
- **`as_customers` dodane do `03_analytics.sql`** — zamówienia (`as_orders`) są powiązane z
  klientem (`ord_cus_id`), nie tylko z anonimową sesją.

## Otwarte pytania (jeszcze nierozstrzygnięte)

- Dokładny stack strony WWW (żeby wiedzieć, czy ORDS wystarczy, czy potrzebny pośredni backend).
- Gdzie lądują zdjęcia/modele 3D (OCI Object Storage vs. istniejący hosting).
- Jak dokładnie zbierane będą eventy analityczne (własny tracker JS vs. gotowe narzędzie).
- Czy potrzebna jest automatyczna kalkulacja kosztu produkcji (filament + części + czas) czy to na
  razie tylko dane referencyjne.

Odłożone na później (świadomie pominięte na razie): kody rabatowe/promocje, tagi produktów, pola
SEO, osobny `payment_status` niezależny od statusu realizacji zamówienia.

## Konwencje w repo

- Identyfikatory w kodzie/SQL po angielsku (Oracle + przyszła integracja), dokumentacja i komentarze
  po polsku — tak jak dotychczas.
- Zmiany schematu po uruchomieniu bazy na produkcji: nowy numerowany plik w `db/migrations/`, nie
  edycja istniejących plików w `db/schema/`.
- Sekrety (`.env`, `db/wallet/`) nigdy nie trafiają do gita — patrz `.gitignore`.

## Status

Faza startowa: struktura repo + pierwsza wersja robocza schematu SQL gotowe. Baza jeszcze nie
założona w OCI. Brak jeszcze definicji ORDS i integracji ze stroną WWW.
