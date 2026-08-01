-- ============================================================
-- Domena: PRODUKCJA / BOM (filament, czas druku, dodatkowe czesci)
-- ============================================================

CREATE TABLE as_filaments (
    fil_id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    fil_material  VARCHAR2(30) NOT NULL,
    fil_col_id    NUMBER,
    fil_name      VARCHAR2(120),
    fil_price_kg  NUMBER(10, 2),
    CONSTRAINT fk_fil_col FOREIGN KEY (fil_col_id)
        REFERENCES as_colors (col_id)
);

COMMENT ON TABLE as_filaments IS 'Rodzaje filamentu uzywane do druku';
COMMENT ON COLUMN as_filaments.fil_id IS 'Identyfikator filamentu (PK)';
COMMENT ON COLUMN as_filaments.fil_material IS 'Material: PLA, PETG, ABS, TPU...';
COMMENT ON COLUMN as_filaments.fil_col_id IS 'Kolor filamentu (FK do as_colors)';
COMMENT ON COLUMN as_filaments.fil_name IS 'Nazwa handlowa filamentu';
COMMENT ON COLUMN as_filaments.fil_price_kg IS 'Cena za kilogram';


CREATE TABLE as_print_specs (
    prs_id          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    prs_pro_id      NUMBER NOT NULL,
    prs_var_id      NUMBER,
    prs_fil_id      NUMBER,
    prs_fil_grams   NUMBER(10, 2),
    prs_time_min    NUMBER,
    prs_layer_h     NUMBER(4, 2),
    prs_infill_pct  NUMBER(5, 2),
    prs_notes       VARCHAR2(500),
    CONSTRAINT fk_prs_pro FOREIGN KEY (prs_pro_id)
        REFERENCES as_product (pro_id) ON DELETE CASCADE,
    CONSTRAINT fk_prs_var FOREIGN KEY (prs_var_id)
        REFERENCES as_variants (var_id) ON DELETE CASCADE,
    CONSTRAINT fk_prs_fil FOREIGN KEY (prs_fil_id)
        REFERENCES as_filaments (fil_id)
);

COMMENT ON TABLE as_print_specs IS 'Specyfikacja druku 3D dla produktu/wariantu (zuzycie filamentu, czas druku)';
COMMENT ON COLUMN as_print_specs.prs_id IS 'Identyfikator specyfikacji druku (PK)';
COMMENT ON COLUMN as_print_specs.prs_pro_id IS 'Produkt, ktorego dotyczy specyfikacja (FK do as_product)';
COMMENT ON COLUMN as_print_specs.prs_var_id IS 'Wariant, jesli specyfikacja rozni sie miedzy kolorami (FK do as_variants)';
COMMENT ON COLUMN as_print_specs.prs_fil_id IS 'Uzyty filament (FK do as_filaments)';
COMMENT ON COLUMN as_print_specs.prs_fil_grams IS 'Zuzycie filamentu w gramach';
COMMENT ON COLUMN as_print_specs.prs_time_min IS 'Czas druku w minutach';
COMMENT ON COLUMN as_print_specs.prs_layer_h IS 'Wysokosc warstwy w mm';
COMMENT ON COLUMN as_print_specs.prs_infill_pct IS 'Wypelnienie w procentach';
COMMENT ON COLUMN as_print_specs.prs_notes IS 'Dodatkowe uwagi dotyczace druku';


CREATE TABLE as_components (
    cmp_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    cmp_name  VARCHAR2(120) NOT NULL,
    cmp_type  VARCHAR2(40),
    cmp_cost  NUMBER(10, 2),
    CONSTRAINT uq_cmp_name UNIQUE (cmp_name)
);

COMMENT ON TABLE as_components IS 'Slownik dodatkowych czesci: srubki, tuleje, prety, magnesy itp.';
COMMENT ON COLUMN as_components.cmp_id IS 'Identyfikator czesci (PK)';
COMMENT ON COLUMN as_components.cmp_name IS 'Nazwa czesci, np. sruba M3x10';
COMMENT ON COLUMN as_components.cmp_type IS 'Typ czesci: screw, sleeve, rod, magnet, bearing...';
COMMENT ON COLUMN as_components.cmp_cost IS 'Koszt jednostkowy czesci';


-- Tabela posrednia (junction) miedzy produktem a slownikiem czesci
CREATE TABLE as_product_components (
    poco_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    poco_pro_id  NUMBER NOT NULL,
    poco_var_id  NUMBER,
    poco_cmp_id  NUMBER NOT NULL,
    poco_qty     NUMBER NOT NULL,
    CONSTRAINT fk_poco_pro FOREIGN KEY (poco_pro_id)
        REFERENCES as_product (pro_id) ON DELETE CASCADE,
    CONSTRAINT fk_poco_var FOREIGN KEY (poco_var_id)
        REFERENCES as_variants (var_id) ON DELETE CASCADE,
    CONSTRAINT fk_poco_cmp FOREIGN KEY (poco_cmp_id)
        REFERENCES as_components (cmp_id)
);

COMMENT ON TABLE as_product_components IS 'Tabela posrednia: ile sztuk danej czesci potrzeba do produktu/wariantu (BOM)';
COMMENT ON COLUMN as_product_components.poco_id IS 'Identyfikator wpisu (PK)';
COMMENT ON COLUMN as_product_components.poco_pro_id IS 'Produkt (FK do as_product)';
COMMENT ON COLUMN as_product_components.poco_var_id IS 'Wariant, jesli zuzycie rozni sie miedzy kolorami (FK do as_variants)';
COMMENT ON COLUMN as_product_components.poco_cmp_id IS 'Czesc (FK do as_components)';
COMMENT ON COLUMN as_product_components.poco_qty IS 'Ilosc sztuk czesci potrzebna do produktu';


CREATE INDEX ix_prs_pro ON as_print_specs (prs_pro_id);
CREATE INDEX ix_poco_pro ON as_product_components (poco_pro_id);
CREATE INDEX ix_poco_cmp ON as_product_components (poco_cmp_id);
