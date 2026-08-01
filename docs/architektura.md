# Architektura (propozycja robocza)

## Cel projektu

Jedna baza danych (Oracle Autonomous Database) jako źródło prawdy dla trzech powiązanych, ale
oddzielnych domen:

1. **Katalog produktów** — modele 3D, ich opisy, warianty kolorystyczne, zdjęcia. Konsumowane przez
   stronę WWW (katalog produktów).
2. **Produkcja / BOM** — ile filamentu zużywa dany model, jak długo się drukuje, jakich dodatkowych
   części (śrubki, tuleje, pręty itp.) wymaga. To dane *wewnętrzne*, nie muszą trafiać na stronę,
   ale trzymane w tej samej bazie ułatwiają np. liczenie kosztu produkcji.
3. **Analityka ruchu** — odwiedziny, kliknięcia w produkty, zamówienia/zakupy ze strony WWW.

## Przepływ danych (docelowo)

```
                     ┌──────────────────────────────┐
                     │  Oracle Autonomous Database  │
                     │  (schemat: katalog / BOM /   │
                     │   analityka)                 │
                     └────────────────┬─────────────┘
                                      │ ORDS (REST wbudowany w ADB)
                     ┌────────────────┴─────────────────┐
                     │                                  │
              GET /products                     POST /events/track
                     │                                  │
                     ▼                                  ▲
          ┌───────────────────────┐          ┌────────────────────────┐
          │  Strona WWW           │          │  JS na stronie WWW     │
          │  (katalog produktów   │────────▶│  wysyła eventy:        │
          │   3D)                 │ klik/    │  page_view, product_   │
          │                       │ wejście  │  click, purchase itd.  │
          └───────────────────────┘          └────────────────────────┘
```

Zdjęcia i modele 3D **nie** siedzą jako BLOB w bazie — w `as_media.med_path` trzymany jest
tylko URL/ścieżka, a same pliki najlepiej trzymać w OCI Object Storage (albo innym CDN-ie). Baza
zostaje szybka, a duże pliki serwowane są bezpośrednio z storage/CDN.

Nazewnictwo tabel/kolumn (prefiks `as_`, 3-literowe kody, komentarze) opisane jest osobno w
[`konwencje-nazewnictwa.md`](konwencje-nazewnictwa.md).

## Dlaczego ORDS zamiast osobnego backendu

Autonomous Database ma wbudowany ORDS — REST API można wystawić bezpośrednio z bazy, bez stawiania
i utrzymywania osobnego serwera aplikacyjnego. To najszybsza droga na start. Jeśli w przyszłości
pojawi się potrzeba logiki, której nie da się łatwo wyrazić w SQL/PLSQL (np. integracja z płatnościami),
zawsze można dołożyć lekki backend (Node/Python) korzystający z tej samej bazy — struktura folderów
(`api/`) już to przewiduje.

## Otwarte decyzje (do ustalenia w kolejnej rozmowie)

- Jakim narzędziem strona WWW pobiera dane: bezpośrednio z ORDS, czy przez własny backend?
- Czy zdjęcia/modele 3D lądują w OCI Object Storage, czy gdzieś indziej (np. istniejący hosting)?
- Jak dokładnie zbierane będą eventy analityczne (własny tracker JS vs. gotowe narzędzie
  + eksport do tej bazy)?
- Czy potrzebny jest osobny obszar do liczenia kosztu produkcji (filament + części + czas) per
  produkt, czy to na razie tylko dane referencyjne?
