INSERT INTO regiao (sigla, nome) VALUES
    ('CO', 'Centro-Oeste'),
    ('N',  'Norte');

INSERT INTO uf (sigla, nome, sigla_regiao) VALUES
    ('MT', 'Mato Grosso', 'CO'),
    ('TO', 'Tocantins',   'N');

INSERT INTO mes (numero, nome, periodo) VALUES
    (1,  'Janeiro',   'chuvoso'),
    (2,  'Fevereiro', 'chuvoso'),
    (3,  'Março',     'chuvoso'),
    (4,  'Abril',     'chuvoso'),
    (5,  'Maio',      'seco'),
    (6,  'Junho',     'seco'),
    (7,  'Julho',     'seco'),
    (8,  'Agosto',    'seco'),
    (9,  'Setembro',  'seco'),
    (10, 'Outubro',   'chuvoso'),
    (11, 'Novembro',  'chuvoso'),
    (12, 'Dezembro',  'chuvoso');
