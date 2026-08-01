-- ============================================================
-- Domena: KLIENCI, ANALITYKA RUCHU I ZAMOWIENIA
-- ============================================================

CREATE TABLE as_customers (
    cus_id             NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cus_name           VARCHAR2(150) NOT NULL,
    cus_email          VARCHAR2(200) NOT NULL,
    cus_phone          VARCHAR2(30),
    cus_address_line1  VARCHAR2(200),
    cus_address_line2  VARCHAR2(200),
    cus_city           VARCHAR2(100),
    cus_postal_code    VARCHAR2(20),
    cus_country        VARCHAR2(100),
    cus_created_at     TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT uq_cus_email UNIQUE (cus_email)
);

COMMENT ON TABLE as_customers IS 'Klienci sklepu - dane kontaktowe i adres wysylki';
COMMENT ON COLUMN as_customers.cus_id IS 'Identyfikator klienta (PK)';
COMMENT ON COLUMN as_customers.cus_name IS 'Imie i nazwisko / nazwa klienta';
COMMENT ON COLUMN as_customers.cus_email IS 'Adres e-mail klienta (unikalny)';
COMMENT ON COLUMN as_customers.cus_phone IS 'Numer telefonu';
COMMENT ON COLUMN as_customers.cus_address_line1 IS 'Adres wysylki - linia 1 (ulica, numer)';
COMMENT ON COLUMN as_customers.cus_address_line2 IS 'Adres wysylki - linia 2 (opcjonalnie)';
COMMENT ON COLUMN as_customers.cus_city IS 'Miasto';
COMMENT ON COLUMN as_customers.cus_postal_code IS 'Kod pocztowy';
COMMENT ON COLUMN as_customers.cus_country IS 'Kraj';
COMMENT ON COLUMN as_customers.cus_created_at IS 'Data utworzenia rekordu klienta';


CREATE TABLE as_sessions (
    ses_id          VARCHAR2(64) PRIMARY KEY,
    ses_visitor_id  VARCHAR2(64),
    ses_started_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    ses_ended_at    TIMESTAMP,
    ses_referrer    VARCHAR2(500),
    ses_user_agent  VARCHAR2(500),
    ses_ip_hash     VARCHAR2(128)
);

COMMENT ON TABLE as_sessions IS 'Sesje odwiedzajacych strone (generowane po stronie frontendu)';
COMMENT ON COLUMN as_sessions.ses_id IS 'Identyfikator sesji (PK, np. UUID z cookie)';
COMMENT ON COLUMN as_sessions.ses_visitor_id IS 'Trwalszy identyfikator odwiedzajacego, jesli sledzony miedzy sesjami';
COMMENT ON COLUMN as_sessions.ses_started_at IS 'Poczatek sesji';
COMMENT ON COLUMN as_sessions.ses_ended_at IS 'Koniec sesji';
COMMENT ON COLUMN as_sessions.ses_referrer IS 'Adres strony odsylajacej';
COMMENT ON COLUMN as_sessions.ses_user_agent IS 'User-Agent przegladarki';
COMMENT ON COLUMN as_sessions.ses_ip_hash IS 'Hash adresu IP (nigdy surowy adres)';


CREATE TABLE as_page_views (
    pgv_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pgv_ses_id     VARCHAR2(64) NOT NULL,
    pgv_url        VARCHAR2(500) NOT NULL,
    pgv_viewed_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT fk_pgv_ses FOREIGN KEY (pgv_ses_id)
        REFERENCES as_sessions (ses_id) ON DELETE CASCADE
);

COMMENT ON TABLE as_page_views IS 'Odslony podstron w ramach sesji';
COMMENT ON COLUMN as_page_views.pgv_id IS 'Identyfikator odslony (PK)';
COMMENT ON COLUMN as_page_views.pgv_ses_id IS 'Sesja, w ramach ktorej nastapila odslona (FK do as_sessions)';
COMMENT ON COLUMN as_page_views.pgv_url IS 'Adres URL wyswietlonej podstrony';
COMMENT ON COLUMN as_page_views.pgv_viewed_at IS 'Czas wyswietlenia podstrony';


CREATE TABLE as_events (
    evt_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    evt_ses_id  VARCHAR2(64) NOT NULL,
    evt_pro_id  NUMBER NOT NULL,
    evt_var_id  NUMBER,
    evt_type    VARCHAR2(30) NOT NULL,
    evt_at      TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT ck_evt_type CHECK (evt_type IN ('VIEW', 'CLICK', 'ADD_TO_CART', 'PURCHASE')),
    CONSTRAINT fk_evt_ses FOREIGN KEY (evt_ses_id)
        REFERENCES as_sessions (ses_id) ON DELETE CASCADE,
    CONSTRAINT fk_evt_pro FOREIGN KEY (evt_pro_id)
        REFERENCES as_product (pro_id),
    CONSTRAINT fk_evt_var FOREIGN KEY (evt_var_id)
        REFERENCES as_variants (var_id)
);

COMMENT ON TABLE as_events IS 'Eventy interakcji z produktem: wyswietlenie, klikniecie, dodanie do koszyka, zakup';
COMMENT ON COLUMN as_events.evt_id IS 'Identyfikator eventu (PK)';
COMMENT ON COLUMN as_events.evt_ses_id IS 'Sesja, w ktorej wystapil event (FK do as_sessions)';
COMMENT ON COLUMN as_events.evt_pro_id IS 'Produkt, ktorego dotyczy event (FK do as_product)';
COMMENT ON COLUMN as_events.evt_var_id IS 'Wariant, ktorego dotyczy event (FK do as_variants)';
COMMENT ON COLUMN as_events.evt_type IS 'Typ eventu: VIEW, CLICK, ADD_TO_CART, PURCHASE';
COMMENT ON COLUMN as_events.evt_at IS 'Czas wystapienia eventu';


CREATE TABLE as_orders (
    ord_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ord_cus_id  NUMBER NOT NULL,
    ord_ses_id  VARCHAR2(64),
    ord_date    TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    ord_status  VARCHAR2(30) DEFAULT 'PENDING' NOT NULL,
    ord_total   NUMBER(10, 2),
    CONSTRAINT ck_ord_status CHECK (ord_status IN ('PENDING', 'PAID', 'SHIPPED', 'CANCELLED')),
    CONSTRAINT fk_ord_cus FOREIGN KEY (ord_cus_id)
        REFERENCES as_customers (cus_id),
    CONSTRAINT fk_ord_ses FOREIGN KEY (ord_ses_id)
        REFERENCES as_sessions (ses_id)
);

COMMENT ON TABLE as_orders IS 'Zamowienia klientow';
COMMENT ON COLUMN as_orders.ord_id IS 'Identyfikator zamowienia (PK)';
COMMENT ON COLUMN as_orders.ord_cus_id IS 'Klient skladajacy zamowienie (FK do as_customers)';
COMMENT ON COLUMN as_orders.ord_ses_id IS 'Sesja, w ktorej zlozono zamowienie (FK do as_sessions), jesli znana';
COMMENT ON COLUMN as_orders.ord_date IS 'Data zlozenia zamowienia';
COMMENT ON COLUMN as_orders.ord_status IS 'Status zamowienia: PENDING, PAID, SHIPPED, CANCELLED';
COMMENT ON COLUMN as_orders.ord_total IS 'Wartosc calkowita zamowienia';


CREATE TABLE as_order_items (
    oit_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    oit_ord_id  NUMBER NOT NULL,
    oit_pro_id  NUMBER NOT NULL,
    oit_var_id  NUMBER,
    oit_qty     NUMBER DEFAULT 1 NOT NULL,
    oit_price   NUMBER(10, 2),
    CONSTRAINT fk_oit_ord FOREIGN KEY (oit_ord_id)
        REFERENCES as_orders (ord_id) ON DELETE CASCADE,
    CONSTRAINT fk_oit_pro FOREIGN KEY (oit_pro_id)
        REFERENCES as_product (pro_id),
    CONSTRAINT fk_oit_var FOREIGN KEY (oit_var_id)
        REFERENCES as_variants (var_id)
);

COMMENT ON TABLE as_order_items IS 'Pozycje zamowienia';
COMMENT ON COLUMN as_order_items.oit_id IS 'Identyfikator pozycji zamowienia (PK)';
COMMENT ON COLUMN as_order_items.oit_ord_id IS 'Zamowienie, do ktorego nalezy pozycja (FK do as_orders)';
COMMENT ON COLUMN as_order_items.oit_pro_id IS 'Zamowiony produkt (FK do as_product)';
COMMENT ON COLUMN as_order_items.oit_var_id IS 'Zamowiony wariant (FK do as_variants)';
COMMENT ON COLUMN as_order_items.oit_qty IS 'Zamowiona ilosc';
COMMENT ON COLUMN as_order_items.oit_price IS 'Cena jednostkowa w momencie zamowienia';


CREATE INDEX ix_pgv_ses ON as_page_views (pgv_ses_id);
CREATE INDEX ix_evt_pro ON as_events (evt_pro_id);
CREATE INDEX ix_evt_ses ON as_events (evt_ses_id);
CREATE INDEX ix_ord_cus ON as_orders (ord_cus_id);
CREATE INDEX ix_oit_ord ON as_order_items (oit_ord_id);
