# AxisStudioKatalog DB

Backend danych dla katalogu produktów Axis Studio: modele 3D, ich opisy, warianty kolorystyczne,
zdjęcia — oparty o Oracle Autonomous Database, wystawiany na stronę WWW przez ORDS (REST API
wbudowany w bazę).

Oprócz katalogu produktowego, baza przechowuje:

- **dane produkcyjne (BOM)** — zużycie filamentu, czas druku, dodatkowe części (śrubki, tuleje,
  pręty itd.) dla każdego modelu,
- **analitykę ruchu** ze strony — odwiedziny, kliknięcia w produkty, zamówienia/zakupy.

## Struktura repozytorium

```
.
├── README.md               ← ten plik
├── CLAUDE.md                 ← kontekst projektu dla Claude Code
├── .env.example                ← wzór zmiennych środowiskowych (skopiuj do .env)
├── docs/
│   ├── architektura.md           ← jak to wszystko się ze sobą łączy
│   └── schemat-bazy-danych.md      ← opis tabel i relacji
├── db/
│   ├── schema/                       ← DDL — tabele, w kolejności uruchamiania
│   ├── migrations/                     ← przyszłe zmiany schematu (numerowane pliki)
│   ├── seed/                             ← dane przykładowe/testowe
│   └── wallet/                             ← portfel Autonomous DB (NIE commitowany)
├── api/
│   └── ords/                                ← definicje REST API wystawianego z bazy (ORDS)
└── scripts/                                   ← skrypty pomocnicze (połączenie, import danych)
```

## Status

Projekt w fazie startowej — przygotowana jest struktura repo i pierwsza wersja robocza schematu
bazy danych (`db/schema/`). Kolejne kroki: założenie instancji Autonomous DB, uruchomienie
schematu, ustalenie kształtu REST API dla strony WWW.

## Pierwsze kroki

1. Załóż instancję Oracle Autonomous Database (Always Free wystarczy na start) w OCI.
2. Pobierz portfel (wallet) i wrzuć zawartość do `db/wallet/` (patrz [`db/wallet/README.md`](db/wallet/README.md)).
3. Skopiuj `.env.example` do `.env` i uzupełnij danymi połączenia.
4. Uruchom skrypty z `db/schema/` w kolejności numerycznej (patrz [`db/schema/00_README.md`](db/schema/00_README.md)).
