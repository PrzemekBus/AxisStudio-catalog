# ORDS — REST API wystawiany bezpośrednio z bazy

Oracle Autonomous Database ma wbudowany ORDS (Oracle REST Data Services), więc do wystawienia danych
na potrzeby strony WWW **nie musisz stawiać osobnego serwera** — REST endpointy można zdefiniować
bezpośrednio na poziomie schematu bazy.

## Dwa podejścia (do wyboru później)

1. **AutoREST** — najszybsze na start. Włączasz REST na tabeli/widoku jedną komendą
   (`ORDS.ENABLE_OBJECT`) i dostajesz gotowe endpointy CRUD pod
   `https://.../ords/<schema>/<obiekt>/`. Dobre do szybkiego podpięcia katalogu produktów.
2. **Custom moduły ORDS** (`ORDS.DEFINE_MODULE` + `ORDS.DEFINE_HANDLER`) — własne endpointy z
   dokładnie takim JSON-em, jaki potrzebuje strona (np. `/products` łączący produkt + warianty +
   media w jednym zapytaniu), oraz endpoint POST do zbierania eventów analitycznych
   (`/events/track`).

## Planowana struktura tego folderu

```
api/ords/
├── modules/          -- definicje modułów ORDS (SQL) per zasób, np. products.sql, events.sql
└── privileges/        -- ograniczenia dostępu / role ORDS (np. tylko GET publiczny na katalog)
```

Na razie folder jest pusty — wypełnimy go, gdy ustalimy dokładny kształt odpowiedzi JSON dla strony.
