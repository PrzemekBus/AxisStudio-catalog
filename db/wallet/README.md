# Wallet (Oracle Autonomous Database)

Tu wrzucaj rozpakowany portfel (wallet) pobrany z panelu OCI dla Twojej instancji Autonomous DB
(przycisk **DB Connection → Download Wallet**).

Zawartość tego folderu (poza tym plikiem) jest ignorowana przez git — **nigdy nie commituj portfela**,
zawiera dane potrzebne do połączenia się z bazą.

Oczekiwane pliki po rozpakowaniu:

```
db/wallet/
├── cwallet.sso
├── ewallet.p12
├── keystore.jks
├── ojdbc.properties
├── sqlnet.ora
├── tnsnames.ora
└── truststore.jks
```

Ścieżkę do tego folderu podajesz w `.env` jako `ORACLE_WALLET_LOCATION`.
