-- Q1: Cadastro completo das estações (JOIN de 4 tabelas + ORDER BY)
SELECT e.codigo, e.nome AS estacao, m.nome AS municipio, u.sigla AS uf,
       r.nome AS regiao, e.latitude, e.longitude, e.altitude_m, e.data_fundacao
FROM estacao e
JOIN municipio m ON m.id_municipio = e.id_municipio
JOIN uf u        ON u.sigla        = m.sigla_uf
JOIN regiao r    ON r.sigla        = u.sigla_regiao
WHERE e.tipo = 'Automática'
ORDER BY e.latitude DESC;

-- Q2: Estatísticas de temperatura por estação (funções de agregação)
SELECT codigo_estacao,
       COUNT(data)                     AS dias_observados,
       MIN(data)                    AS primeiro_dia,
       MAX(data)                    AS ultimo_dia,
       ROUND(AVG(tmax), 1)          AS tmax_media,
       MAX(tmax)                    AS tmax_recorde,
       ROUND(AVG(tmin), 1)          AS tmin_media,
       MIN(tmin)                    AS tmin_recorde,
       ROUND(AVG(tmax - tmin), 1)   AS amplitude_media
FROM observacao_diaria
WHERE data >= '2015-01-01'
GROUP BY codigo_estacao
ORDER BY tmax_media DESC;

-- Q3: Dias críticos (quente E seco OU muito ventoso) - operadores aritméticos, relacionais e lógicos
SELECT codigo_estacao, data, tmax, tmin, (tmax - tmin) AS amplitude,
       ea_kpa, u2_ms, eto_mm
FROM observacao_diaria
WHERE tmax >= 39
  AND (ea_kpa < 1.2 OR u2_ms > 2.0)
  AND NOT codigo_estacao = 'A020'
ORDER BY eto_mm DESC
LIMIT 10;

-- Q4: Chuva anual por estação e fonte (2016 em diante), só anos com pelo menos 330 dias de dado (JOIN + SUM + GROUP BY + HAVING + ORDER BY)
SELECT p.codigo_estacao, f.sigla AS fonte,
       EXTRACT(YEAR FROM p.data)::INT AS ano,
       COUNT(p.data)                     AS dias_com_dado,
       SUM(p.chuva_mm)                AS chuva_total_mm
FROM precipitacao_diaria p
JOIN fonte_dado f ON f.id_fonte = p.id_fonte
WHERE EXTRACT(YEAR FROM p.data) >= 2016
GROUP BY p.codigo_estacao, f.sigla, EXTRACT(YEAR FROM p.data)
HAVING COUNT(p.data) >= 330
ORDER BY p.codigo_estacao, ano, fonte;

-- Q5: ETo no período seco de 2019 (BETWEEN)
SELECT codigo_estacao,
       COUNT(data)              AS dias,
       ROUND(AVG(eto_mm), 2) AS eto_media_mm_dia,
       SUM(eto_mm)           AS eto_total_mm,
       MAX(eto_mm)           AS eto_maxima
FROM observacao_diaria
WHERE data BETWEEN '2019-05-01' AND '2019-09-30'
GROUP BY codigo_estacao
ORDER BY eto_total_mm DESC;

-- Q6: Início do período chuvoso - chuva média de setembro, outubro e novembro no CHIRPS (IN)
SELECT p.codigo_estacao,
       EXTRACT(MONTH FROM p.data)::INT         AS mes,
       COUNT(DISTINCT EXTRACT(YEAR FROM p.data)) AS anos,
       ROUND(SUM(p.chuva_mm) / COUNT(DISTINCT EXTRACT(YEAR FROM p.data)), 1)
                                               AS chuva_media_mensal_mm
FROM precipitacao_diaria p
WHERE p.id_fonte = 2
  AND EXTRACT(MONTH FROM p.data) IN (9, 10, 11)
GROUP BY p.codigo_estacao, EXTRACT(MONTH FROM p.data)
ORDER BY p.codigo_estacao, mes;

-- Q7: Municípios que começam com 'P' e quantos dias de chuva têm no banco (LIKE + LEFT JOIN)
SELECT m.nome AS municipio, m.sigla_uf, e.codigo,
       COUNT(p.data) AS registros_de_chuva
FROM municipio m
JOIN estacao e                  ON e.id_municipio  = m.id_municipio
LEFT JOIN precipitacao_diaria p ON p.codigo_estacao = e.codigo
WHERE m.nome LIKE 'P%'
GROUP BY m.nome, m.sigla_uf, e.codigo
ORDER BY registros_de_chuva DESC;

-- Q8: Anos com mais de 200 dias sem chuva no pluviômetro do INMET (HAVING)
SELECT codigo_estacao,
       EXTRACT(YEAR FROM data)::INT AS ano,
       COUNT(data)                     AS dias_sem_chuva
FROM precipitacao_diaria
WHERE id_fonte = 1
  AND chuva_mm = 0
GROUP BY codigo_estacao, EXTRACT(YEAR FROM data)
HAVING COUNT(data) > 200
ORDER BY dias_sem_chuva DESC;

-- Q9: INMET x CHIRPS - comparação dia a dia (auto-junção da mesma tabela)
SELECT i.codigo_estacao,
       COUNT(i.data)                           AS dias_pareados,
       SUM(i.chuva_mm)                         AS total_inmet_mm,
       SUM(c.chuva_mm)                         AS total_chirps_mm,
       ROUND((SUM(c.chuva_mm) - SUM(i.chuva_mm)) / (SUM(i.chuva_mm) / 100), 1)
                                               AS vies_percentual,
       ROUND(AVG(ABS(c.chuva_mm - i.chuva_mm)), 2) AS erro_absoluto_medio_mm
FROM precipitacao_diaria i
JOIN precipitacao_diaria c
  ON  c.codigo_estacao = i.codigo_estacao
  AND c.data           = i.data
JOIN fonte_dado fi ON fi.id_fonte = i.id_fonte
JOIN fonte_dado fc ON fc.id_fonte = c.id_fonte
WHERE fi.sigla = 'INMET'
  AND fc.sigla = 'CHIRPS'
GROUP BY i.codigo_estacao
ORDER BY i.codigo_estacao;

-- Q10: Balanço climático mensal (chuva - ETo) por período, só meses com déficit (JOIN de 3 tabelas + HAVING)
SELECT o.codigo_estacao, ms.numero, ms.nome AS mes, ms.periodo,
       COUNT(o.data)                                  AS dias_pareados,
       ROUND(AVG(p.chuva_mm), 2)                 AS chuva_media_mm_dia,
       ROUND(AVG(o.eto_mm), 2)                   AS eto_media_mm_dia,
       ROUND(AVG(p.chuva_mm - o.eto_mm), 2)      AS saldo_medio_mm_dia
FROM observacao_diaria o
JOIN precipitacao_diaria p
  ON  p.codigo_estacao = o.codigo_estacao
  AND p.data           = o.data
JOIN mes ms ON ms.numero = EXTRACT(MONTH FROM o.data)
WHERE p.id_fonte = 1
GROUP BY o.codigo_estacao, ms.numero, ms.nome, ms.periodo
HAVING AVG(p.chuva_mm - o.eto_mm) < 0
ORDER BY o.codigo_estacao, ms.numero;
