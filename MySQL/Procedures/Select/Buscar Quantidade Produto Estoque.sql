-- ================================================
-- Stored Procedure: sp_ViewQuantidadeProduto
-- Descrição: Procedure para visualizar a quantidade total de um produto no estoque
-- Autor: Otávio Augusto Canola do Carmo
-- Data Criação: 20/07/2026
-- ================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_ViewQntProduto//

-- Criação Procedure
CREATE PROCEDURE sp_ViewQntProduto

(
	IN p_cod_Barras CHAR(14)
)

BEGIN

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
		ROLLBACK;
		RESIGNAL;
    END;
    
	START TRANSACTION;
		
    -- Cria uma tabela rascunho que armazena as informações do produto, não sendo armazenada no banco
    WITH EstoqueOrdenado AS (
    SELECT -- Todas as colunas que a tabela vai ter
		p.cod_barras,
        p.nome, 
        l.qnt, 
        e.posicao,
        l.cod,
        l.validade, 
        p.preco,
        SUM(l.qnt) OVER(PARTITION BY p.id) AS total_qnt, /* PARTITION ele vai fazer a soma de cada produto 
        separadamente, produto por produto, não todos os produtos de uma vez juntos, diferente do GROUP BY, 
        permitindo ler a informação de validade dos lotes com o OVER */
        ROW_NUMBER() OVER(PARTITION BY p.id ORDER BY l.validade ASC) AS ID_Ordem -- Ordena por validade mais próxima do produto
    FROM Tbl_Produto p 
    INNER JOIN Tbl_Produto_Compra pc ON p.id = pc.id_Produto 
    INNER JOIN Tbl_Lote l            ON pc.id = l.id_Produto_Compra 
    INNER JOIN Tbl_Estoque e         ON l.id = e.id_Lote            
    WHERE p.cod_barras = p_cod_Barras
)
	SELECT
		cod_barras,
		nome,
		total_qnt AS qnt, -- Quantidade total somada de todos os lotes
		posicao,          -- Posição real do lote que vai vencer primeiro
		validade,         -- Menor validade
        cod AS cod_Lote,
		preco AS valor_Unitario
	FROM EstoqueOrdenado
	WHERE ID_Ordem = 1; -- Filtra para trazer apenas os dados do lote mais próximo de vencer
	
    COMMIT;
    
	END;
END //
