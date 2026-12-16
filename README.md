# bd-agromet-cerrado

Banco de dados agrometeorológico do Cerrado (MT e TO) em PostgreSQL. Trabalho da disciplina Modelagem e Armazenamento de Dados (prof. Gustavo Stangherlin Cantarelli), pós-graduação em Ciência de Dados e Inteligência Artificial, UniSENAI – SC. Autor: Lucas Pablo de Sousa Costa.

## Origem dos dados

Os dados são um recorte do projeto de dissertação de mestrado do autor no Programa de Pós-Graduação em Engenharia Agrícola (PPGEAgri) da Universidade Federal de Rondonópolis (UFR). Título da dissertação: *Modelagem preditiva do balanço hídrico e do risco de estresse hídrico da macaúba (Acrocomia aculeata) no Cerrado de Mato Grosso e Tocantins utilizando sensoriamento remoto e redes neurais: subsídios à reconversão de pastagens degradadas.* A modelagem, o banco e as consultas foram feitos para a unidade curricular. Os números das consultas são exploratórios e não são resultados da dissertação.

## Conteúdo

| Pasta/arquivo | O que é |
|---|---|
| `bd_agromet_cerrado.ipynb` | Notebook do Colab com o projeto completo |
| `modelo_logico.png` | Modelo lógico (diagrama) |
| `sql/01_ddl.sql` | Criação das tabelas (PKs, FKs, CHECKs) |
| `sql/02_inserts.sql` | Carga por INSERT (regiao, uf, mes) |
| `sql/03_consultas.sql` | As 10 consultas |
| `dados/*.csv`, `dados/*.json` | Arquivos carregados no banco |

## Fontes dos dados

- INMET / BDMEP: estações automáticas A907 (Rondonópolis-MT), A009 (Palmas-TO) e A020 (Pedro Afonso-TO), de 2015 a 2025, agregadas em valores diários. A ETo foi calculada pelo método FAO-56 Penman-Monteith.
- CHIRPS v2.0: chuva diária estimada por satélite no pixel de cada estação.
