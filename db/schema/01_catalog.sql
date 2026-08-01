-- ============================================================
-- Domena: KATALOG PRODUKTOW (modele, warianty, kolory, media)
-- Konwencja: prefiks aplikacji AS_, kolumny prefiksowane 3-literowym
-- kodem tabeli. Wartosci enumow (statusy, typy) wielkimi literami.
-- Zobacz docs/konwencje-nazewnictwa.md po pelny opis reguł.
-- ============================================================

CREATE TABLE as_categories (
    cat_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cat_cat_id  NUMBER,
    cat_name    VARCHAR2(120) NOT NULL,
    cat_slug    VARCHAR2(140) NOT NULL,
    CONSTRAINT uq_cat_slug UNIQUE (cat_slug),
    CONSTRAINT fk_cat_cat FOREIGN KEY (cat_cat_id)
        REFERENCES as_categories (cat_id)
);

COMMENT ON TABLE as_categories IS 'Kategorie produktow (drzewo, self-referencing)';
COMMENT ON COLUMN as_categories.cat_id IS 'Identyfikator kategorii (PK)';
COMMENT ON COLUMN as_categories.cat_cat_id IS 'Kategoria nadrzedna (self-FK), NULL = kategoria glowna';
COMMENT ON COLUMN as_categories.cat_name IS 'Nazwa kategorii';
COMMENT ON COLUMN as_categories.cat_slug IS 'Unikalny slug kategorii do adresu URL';


CREATE TABLE as_colors (
    col_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    col_name  VARCHAR2(80) NOT NULL,
    col_hex   VARCHAR2(7),
    CONSTRAINT uq_col_name UNIQUE (col_name)
);

COMMENT ON TABLE as_colors IS 'Slownik kolorow dostepnych dla wariantow produktow';
COMMENT ON COLUMN as_colors.col_id IS 'Identyfikator koloru (PK)';
COMMENT ON COLUMN as_colors.col_name IS 'Nazwa koloru';
COMMENT ON COLUMN as_colors.col_hex IS 'Kod HEX koloru, np. #FF5733';


CREATE TABLE as_product (
    pro_id          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pro_cat_id      NUMBER,
    pro_name        VARCHAR2(200) NOT NULL,
    pro_slug        VARCHAR2(220) NOT NULL,
    pro_desc        CLOB,
    pro_status      VARCHAR2(20) DEFAULT 'DRAFT' NOT NULL,
    pro_created_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    pro_updated_at  TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
    CONSTRAINT uq_pro_slug UNIQUE (pro_slug),
    CONSTRAINT ck_pro_status CHECK (pro_status IN ('DRAFT', 'PUBLISHED', 'ARCHIVED')),
    CONSTRAINT fk_pro_cat FOREIGN KEY (pro_cat_id)
        REFERENCES as_categories (cat_id)
);

COMMENT ON TABLE as_product IS 'Produkty (modele 3D) katalogu';
COMMENT ON COLUMN as_product.pro_id IS 'Identyfikator produktu (PK)';
COMMENT ON COLUMN as_product.pro_cat_id IS 'Kategoria produktu (FK do as_categories)';
COMMENT ON COLUMN as_product.pro_name IS 'Nazwa produktu';
COMMENT ON COLUMN as_product.pro_slug IS 'Unikalny slug produktu do adresu URL';
COMMENT ON COLUMN as_product.pro_desc IS 'Opis produktu';
COMMENT ON COLUMN as_product.pro_status IS 'Status publikacji: DRAFT, PUBLISHED, ARCHIVED';
COMMENT ON COLUMN as_product.pro_created_at IS 'Data utworzenia rekordu';
COMMENT ON COLUMN as_product.pro_updated_at IS 'Data ostatniej modyfikacji rekordu';


CREATE TABLE as_variants (
    var_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    var_pro_id     NUMBER NOT NULL,
    var_col_id     NUMBER,
    var_sku        VARCHAR2(60) NOT NULL,
    var_price      NUMBER(10, 2),
    var_stock_qty  NUMBER DEFAULT 0 NOT NULL,
    var_active     NUMBER(1) DEFAULT 1 NOT NULL,
    CONSTRAINT uq_var_sku UNIQUE (var_sku),
    CONSTRAINT ck_var_active CHECK (var_active IN (0, 1)),
    CONSTRAINT fk_var_pro FOREIGN KEY (var_pro_id)
        REFERENCES as_product (pro_id) ON DELETE CASCADE,
    CONSTRAINT fk_var_col FOREIGN KEY (var_col_id)
        REFERENCES as_colors (col_id)
);

COMMENT ON TABLE as_variants IS 'Warianty produktu - sprzedawalna kombinacja produkt + kolor';
COMMENT ON COLUMN as_variants.var_id IS 'Identyfikator wariantu (PK)';
COMMENT ON COLUMN as_variants.var_pro_id IS 'Produkt, do ktorego nalezy wariant (FK do as_product)';
COMMENT ON COLUMN as_variants.var_col_id IS 'Kolor wariantu (FK do as_colors)';
COMMENT ON COLUMN as_variants.var_sku IS 'Unikalny SKU wariantu';
COMMENT ON COLUMN as_variants.var_price IS 'Cena wariantu';
COMMENT ON COLUMN as_variants.var_stock_qty IS 'Stan magazynowy';
COMMENT ON COLUMN as_variants.var_active IS 'Czy wariant jest aktywny (1) czy wycofany (0)';


CREATE TABLE as_media (
    med_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    med_pro_id  NUMBER NOT NULL,
    med_var_id  NUMBER,
    med_type    VARCHAR2(20) DEFAULT 'PHOTO' NOT NULL,
    med_path    VARCHAR2(500) NOT NULL,
    med_alt     VARCHAR2(200),
    med_sort    NUMBER DEFAULT 0,
    CONSTRAINT ck_med_type CHECK (med_type IN ('PHOTO', 'MODEL_3D', 'VIDEO')),
    CONSTRAINT fk_med_pro FOREIGN KEY (med_pro_id)
        REFERENCES as_product (pro_id) ON DELETE CASCADE,
    CONSTRAINT fk_med_var FOREIGN KEY (med_var_id)
        REFERENCES as_variants (var_id) ON DELETE CASCADE
);

COMMENT ON TABLE as_media IS 'Zdjecia, modele 3D i wideo produktow/wariantow';
COMMENT ON COLUMN as_media.med_id IS 'Identyfikator pliku medialnego (PK)';
COMMENT ON COLUMN as_media.med_pro_id IS 'Produkt, ktorego dotyczy plik (FK do as_product)';
COMMENT ON COLUMN as_media.med_var_id IS 'Wariant, ktorego dotyczy plik, jesli specyficzny dla koloru (FK do as_variants)';
COMMENT ON COLUMN as_media.med_type IS 'Typ pliku: PHOTO, MODEL_3D, VIDEO';
COMMENT ON COLUMN as_media.med_path IS 'Sciezka/URL do pliku w Object Storage';
COMMENT ON COLUMN as_media.med_alt IS 'Tekst alternatywny (alt) dla zdjecia';
COMMENT ON COLUMN as_media.med_sort IS 'Kolejnosc wyswietlania w galerii';


CREATE INDEX ix_pro_cat ON as_product (pro_cat_id);
CREATE INDEX ix_var_pro ON as_variants (var_pro_id);
CREATE INDEX ix_med_pro ON as_media (med_pro_id);
CREATE INDEX ix_med_var ON as_media (med_var_id);
