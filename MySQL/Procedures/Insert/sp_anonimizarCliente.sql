-- ================================================
-- Stored Procedure: sp_anonimizarCliente
-- Descrição: Procedure para fazer o processo anonimação do cliente
-- Autor: Otávio Augusto Canola do Carmo
-- Data Criação: 09/12/2026
-- ================================================

DELIMITER //

DROP PROCEDURE IF EXISTS sp_anonimizarCliente//

CREATE PROCEDURE sp_anonimizarCliente(
    IN p_idUsuario INT
)
BEGIN
	DECLARE v_idCliente INT;
    DECLARE v_cpf_anonimo CHAR(11);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

	-- Busca o id_Cliente vinculado ao usuário
    SELECT id INTO v_idCliente
    FROM Tbl_Cliente
    WHERE id_Usuario = p_idUsuario
    LIMIT 1;

    -- Gera um código numérico de 11 dígitos único e não reversível a partir de UUID + ID
    SET v_cpf_anonimo = LPAD(
        CAST(CONV(SUBSTRING(SHA2(CONCAT(UUID(), '-', p_idUsuario), 256), 1, 10), 16, 10) % 100000000000 AS CHAR),
        11,
        '0'
    );

    START TRANSACTION;

        -- 1. Substitui dados pessoais identificáveis por valores anonimizados irreversíveis
        UPDATE Tbl_Usuario
        SET
            nome = CONCAT('Titular Anonimizado #', id),
            cpf = v_cpf_anonimo,
            email = CONCAT('anon_', id, '_', SUBSTRING(SHA2(UUID(), 256), 1, 8), '@anonimizado.local'),
            senha = SHA2(CONCAT(UUID(), '-', id), 256),
            data_Nasc = '1900-01-01'
        WHERE id = p_idUsuario;

        -- 2. Remove dados de contato pessoal não necessários ao histórico de vendas
        DELETE FROM Tbl_Telefone_Usuario
        WHERE id_Usuario = p_idUsuario;

		-- 3. Trata endereços vinculados ao cliente (se existir cadastro de cliente)
        IF v_idCliente IS NOT NULL THEN
            -- Limpa complemento/referência/número no vínculo do cliente
            UPDATE Tbl_Cliente_Endereco
            SET
                numero = 'S/N',
                complemento = NULL,
                referencia = NULL
            WHERE id_Cliente = v_idCliente;
		END IF;
        
		UPDATE Tbl_Cliente
		SET
		status = 'deletado'
		WHERE id = v_idCliente;
            
         IF v_idCliente IS NOT NULL THEN
            -- Limpa complemento/referência/número no vínculo do cliente
            UPDATE Tbl_Cliente
            SET
                status = 'deletado'
            WHERE id = v_idCliente;
		END IF;

    COMMIT;
END //

DELIMITER ;