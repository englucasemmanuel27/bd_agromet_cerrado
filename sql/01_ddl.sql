DROP TABLE IF EXISTS precipitacao_diaria, observacao_diaria, estacao,
                     fonte_dado, municipio, uf, regiao, mes CASCADE;

-- Região geográfica do IBGE
CREATE TABLE regiao (
    sigla  CHAR(2)     PRIMARY KEY,
    nome   VARCHAR(20) NOT NULL UNIQUE
);

-- Unidade da Federação
CREATE TABLE uf (
    sigla         CHAR(2)     PRIMARY KEY,
    nome          VARCHAR(40) NOT NULL UNIQUE,
    sigla_regiao  CHAR(2)     NOT NULL,
    CONSTRAINT fk_uf_regiao FOREIGN KEY (sigla_regiao)
        REFERENCES regiao (sigla) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Município onde fica a estação
CREATE TABLE municipio (
    id_municipio  INTEGER     PRIMARY KEY,
    nome          VARCHAR(60) NOT NULL,
    sigla_uf      CHAR(2)     NOT NULL,
    bioma         VARCHAR(30) NOT NULL,
    CONSTRAINT uq_municipio UNIQUE (nome, sigla_uf),
    CONSTRAINT fk_municipio_uf FOREIGN KEY (sigla_uf)
        REFERENCES uf (sigla) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Estação meteorológica automática do INMET
CREATE TABLE estacao (
    codigo         CHAR(4)       PRIMARY KEY,
    nome           VARCHAR(40)   NOT NULL,
    id_municipio   INTEGER       NOT NULL,
    latitude       NUMERIC(10,6) NOT NULL CHECK (latitude  BETWEEN -90  AND 90),
    longitude      NUMERIC(10,6) NOT NULL CHECK (longitude BETWEEN -180 AND 180),
    altitude_m     NUMERIC(7,2),
    data_fundacao  DATE,
    tipo           VARCHAR(20)   NOT NULL DEFAULT 'Automática'
                   CHECK (tipo IN ('Automática', 'Convencional')),
    CONSTRAINT fk_estacao_municipio FOREIGN KEY (id_municipio)
        REFERENCES municipio (id_municipio) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Fonte do dado de chuva (estação ou satélite)
CREATE TABLE fonte_dado (
    id_fonte   SMALLINT     PRIMARY KEY,
    sigla      VARCHAR(10)  NOT NULL UNIQUE,
    nome       VARCHAR(120) NOT NULL,
    tipo       VARCHAR(40)  NOT NULL,
    resolucao  VARCHAR(30)
);

-- Tabela de apoio: meses e período climático do Cerrado
CREATE TABLE mes (
    numero   SMALLINT    PRIMARY KEY CHECK (numero BETWEEN 1 AND 12),
    nome     VARCHAR(10) NOT NULL UNIQUE,
    periodo  VARCHAR(10) NOT NULL CHECK (periodo IN ('chuvoso', 'seco'))
);

-- Observação meteorológica diária por estação (uma linha por estação e dia)
CREATE TABLE observacao_diaria (
    codigo_estacao  CHAR(4)      NOT NULL,
    data            DATE         NOT NULL,
    tmax            NUMERIC(4,1) NOT NULL,
    tmin            NUMERIC(4,1) NOT NULL,
    ea_kpa          NUMERIC(5,2) NOT NULL CHECK (ea_kpa > 0),
    u2_ms           NUMERIC(5,2) NOT NULL CHECK (u2_ms >= 0),
    rs_mj_m2        NUMERIC(5,2) NOT NULL CHECK (rs_mj_m2 >= 0),
    p_kpa           NUMERIC(6,2) NOT NULL,
    eto_mm          NUMERIC(5,2) NOT NULL CHECK (eto_mm >= 0),
    CONSTRAINT pk_observacao PRIMARY KEY (codigo_estacao, data),
    CONSTRAINT ck_temperatura CHECK (tmax >= tmin),
    CONSTRAINT fk_observacao_estacao FOREIGN KEY (codigo_estacao)
        REFERENCES estacao (codigo) ON UPDATE CASCADE ON DELETE CASCADE
);

-- Chuva diária por estação e por fonte (INMET medido e CHIRPS estimado)
CREATE TABLE precipitacao_diaria (
    codigo_estacao  CHAR(4)      NOT NULL,
    data            DATE         NOT NULL,
    id_fonte        SMALLINT     NOT NULL,
    chuva_mm        NUMERIC(6,1) NOT NULL CHECK (chuva_mm >= 0),
    horas_validas   SMALLINT     CHECK (horas_validas BETWEEN 0 AND 24),
    CONSTRAINT pk_precipitacao PRIMARY KEY (codigo_estacao, data, id_fonte),
    CONSTRAINT fk_precipitacao_estacao FOREIGN KEY (codigo_estacao)
        REFERENCES estacao (codigo) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_precipitacao_fonte FOREIGN KEY (id_fonte)
        REFERENCES fonte_dado (id_fonte) ON UPDATE CASCADE ON DELETE RESTRICT
);
