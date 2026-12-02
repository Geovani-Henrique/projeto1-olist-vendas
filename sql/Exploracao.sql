-- =====================================================
-- ANALISE EXPLORATORIA - E-COMMERCE BRASILEIRO (OLIST)
-- Projeto de Analise de Dados | SQL + MySQL Workbench
-- Autor: Geovani Henrique
-- =====================================================
-- Objetivo: Responder perguntas de negocio a partir da base Olist,
-- usando SELECT, JOIN, agregacoes, GROUP BY e funcoes de data.
-- Base: Olist - pedidos, itens, clientes e avaliacoes.
-- Ferramentas: MySQL Workbench, SQL.
-- =====================================================
-- PERGUNTA 1: Quais categorias mais vendem e quais geram mais receita?
-- =====================================================

-- 1A - Categoria que mais vende em quantidade
SELECT
  categoria,
  COUNT(*) AS qtd_vendida,
  ROUND(SUM(preco), 2) AS receita,
  ROUND(AVG(preco), 2) AS preco_medio
FROM itens
GROUP BY categoria
ORDER BY qtd_vendida DESC
LIMIT 10;

-- 1B - Categoria que mais gera receita
SELECT
  categoria,
  COUNT(*) AS qtd_vendida,
  ROUND(SUM(preco), 2) AS receita,
  ROUND(AVG(preco), 2) AS preco_medio
FROM itens
GROUP BY categoria
ORDER BY receita DESC
LIMIT 10;

-- 1C - Top 10 juntas, ordenadas por receita
SELECT
  categoria,
  COUNT(*) AS qtd_vendida,
  ROUND(SUM(preco), 2) AS receita,
  ROUND(AVG(preco), 2) AS preco_medio
FROM itens
GROUP BY categoria
ORDER BY receita DESC
LIMIT 10;

-- 1D - Das 10 categorias que mais vendem em quantidade, qual tem o menor preco medio?
-- Versao para comparar no olho as 10
SELECT
  categoria,
  COUNT(*) AS qtd_vendida,
  ROUND(SUM(preco), 2) AS receita,
  ROUND(AVG(preco), 2) AS preco_medio
FROM itens
GROUP BY categoria
ORDER BY qtd_vendida DESC
LIMIT 10;

-- 1D - Versao com subconsulta, devolvendo so a vencedora
SELECT *
FROM (
  SELECT
    categoria,
    COUNT(*) AS qtd_vendida,
    ROUND(SUM(preco), 2) AS receita,
    ROUND(AVG(preco), 2) AS preco_medio
  FROM itens
  GROUP BY categoria
  ORDER BY qtd_vendida DESC
  LIMIT 10
) AS top10_mais_vendidas
ORDER BY preco_medio ASC
LIMIT 1;

-- INSIGHT PERGUNTA 1: cama_mesa_banho e a categoria que mais vende em quantidade.
-- beleza_saude e a categoria que mais gera receita.
-- Das 10 que mais vendem, telefonia tem o menor preco medio: 71.21.

-- =====================================================
-- PERGUNTA 2: Como o tempo de entrega impacta a nota de avaliacao?
-- =====================================================
-- Conversao definitiva da coluna de data (feita antes das consultas):
-- CREATE TABLE pedidos_backup AS SELECT * FROM pedidos;
-- CREATE TABLE pedidos_novo AS
-- SELECT order_id, customer_id,
--   STR_TO_DATE(data_compra, '%d/%m/%Y %H:%i') AS data_compra,
--   STR_TO_DATE(data_entrega, '%d/%m/%Y %H:%i') AS data_entrega,
--   STR_TO_DATE(prazo_estimado, '%d/%m/%Y %H:%i') AS prazo_estimado
-- FROM pedidos;
-- DROP TABLE pedidos;
-- RENAME TABLE pedidos_novo TO pedidos;
-- Apos a conversao, data_compra, data_entrega e prazo_estimado ficaram como DATETIME, preservando a hora.

-- 2A - Quantos pedidos tem nota e qual a nota media geral?
SELECT
  COUNT(*) AS qtd_pedido_com_nota,
  ROUND(AVG(a.nota_avaliacao), 2) AS media_geral_avaliacao
FROM pedidos p
JOIN avaliacao a ON a.order_id = p.order_id
WHERE a.nota_avaliacao IS NOT NULL;

-- 2B - Calcular o tempo de entrega
SELECT
  order_id,
  data_compra,
  data_entrega,
  DATEDIFF(data_entrega, data_compra) AS dias_entrega
FROM pedidos;

-- 2C - Modo simples, 4 queries, uma por faixa
-- 2C-1 - 0 a 7 dias
SELECT COUNT(*) AS qtd_pedidos, ROUND(AVG(a.nota_avaliacao), 2) AS media_nota
FROM pedidos p
JOIN avaliacao a ON a.order_id = p.order_id
WHERE DATEDIFF(p.data_entrega, p.data_compra) BETWEEN 0 AND 7;

-- 2C-2 - 8 a 15 dias
SELECT COUNT(*) AS qtd_pedidos, ROUND(AVG(a.nota_avaliacao), 2) AS media_nota
FROM pedidos p
JOIN avaliacao a ON a.order_id = p.order_id
WHERE DATEDIFF(p.data_entrega, p.data_compra) BETWEEN 8 AND 15;

-- 2C-3 - 16 a 30 dias
SELECT COUNT(*) AS qtd_pedidos, ROUND(AVG(a.nota_avaliacao), 2) AS media_nota
FROM pedidos p
JOIN avaliacao a ON a.order_id = p.order_id
WHERE DATEDIFF(p.data_entrega, p.data_compra) BETWEEN 16 AND 30;

-- 2C-4 - mais de 30 dias
SELECT COUNT(*) AS qtd_pedidos, ROUND(AVG(a.nota_avaliacao), 2) AS media_nota
FROM pedidos p
JOIN avaliacao a ON a.order_id = p.order_id
WHERE DATEDIFF(p.data_entrega, p.data_compra) > 30;

-- 2C - Versao com CASE WHEN, 1 query so, com campo faixa_entrega visivel
SELECT
  CASE
    WHEN DATEDIFF(p.data_entrega, p.data_compra) BETWEEN 0 AND 7 THEN 'Rapido'
    WHEN DATEDIFF(p.data_entrega, p.data_compra) BETWEEN 8 AND 15 THEN 'Normal'
    WHEN DATEDIFF(p.data_entrega, p.data_compra) BETWEEN 16 AND 30 THEN 'Demorado'
    ELSE 'Mais de 30 dias'
  END AS faixa_entrega,
  COUNT(*) AS qtd_pedido_com_nota,
  ROUND(AVG(a.nota_avaliacao), 2) AS media_geral_avaliacao
FROM pedidos p
JOIN avaliacao a ON a.order_id = p.order_id
WHERE a.nota_avaliacao IS NOT NULL
GROUP BY faixa_entrega
ORDER BY media_geral_avaliacao;

-- INSIGHT PERGUNTA 2: O tempo de entrega impacta diretamente a nota de avaliacao do cliente (escala de 1 a 5).
-- Pedidos entregues em 0 a 7 dias tem nota media de avaliacao de 4.40.
-- Pedidos com mais de 30 dias caem para nota media de avaliacao de 2.19.
-- Conclusao: Atraso nao e so logistica, e satisfacao.
-- Recomendacao: priorizar entregas rapidas e avisar o cliente em caso de atraso,
-- pois a demora derruba a nota de avaliacao e a chance de recompra.
