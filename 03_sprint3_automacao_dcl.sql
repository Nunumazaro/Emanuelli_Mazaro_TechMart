DELIMITER //

-- quando ta 'sp'é uma procedure e não uma trigger
CREATE PROCEDURE sp_aplicar_desconto_categoria(
    IN p_id_categoria INT,
    IN p_percentual_desconto DECIMAL(5,2)
)
BEGIN
    DECLARE v_qtd_afetados INT DEFAULT 0;

    -- 1. Trava de segurança: valida se o desconto está entre 0.01% e 50%
    IF p_percentual_desconto <= 0 OR p_percentual_desconto > 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: O percentual de desconto deve ser maior que 0% e no máximo 50%.';
    ELSE
        -- 2. Reduz o preço de todos os produtos da categoria informada
        UPDATE produtos
        SET preco = preco - (preco * (p_percentual_desconto / 100))
        WHERE id_categoria = p_id_categoria;

        -- 3. Captura quantos produtos tiveram o preço alterado
        SET v_qtd_afetados = ROW_COUNT();

        -- 4. Registra a operação na tabela de auditoria
        INSERT INTO log_auditoria_operacoes (descricao, data_operacao)
        VALUES (
            CONCAT('Desconto de ', p_percentual_desconto, '% aplicado na categoria ', p_id_categoria, '. Produtos remarcados: ', v_qtd_afetados),
            NOW()
        );
    END IF;
END //

DELIMITER ;


DELIMITER //

CREATE FUNCTION fn_classificar_fidelidade_cliente (id_cliente INT)
RETURNS VARCHAR(20)
READS SQL DATA          
BEGIN
    DECLARE valor_total DECIMAL(10,2) DEFAULT 0.00;
    DECLARE fidelidade VARCHAR(20);
    
   
    SELECT COALESCE(SUM(valor), 0.00) INTO valor_total
    FROM pedidos
    WHERE id_cliente = id_cliente;
    
   
    IF valor_total > 1000000 THEN
        SET fidelidade = 'Diamante';
    ELSEIF valor_total BETWEEN 2000.00 AND 10000.00 THEN
        SET fidelidade = 'Ouro';
	ELSEIF valor_total BETWEEN 1.00 AND 1999.90 THEN
		SET fidelidade = 'Prata';
    ELSE
        SET fidelidade = 'PROSPECT (SEM COMPRAS)';
    END IF;
    
    RETURN v_categoria;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_antes_inserir_item
BEFORE INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    DECLARE v_estoque_atual INT;
    DECLARE v_preco_tabela DECIMAL(10,2);

    -- Busca o estoque e o preço oficial do produto
    SELECT estoque, preco INTO v_estoque_atual, v_preco_tabela
    FROM produtos
    WHERE id_produto = NEW.id_produto;

    -- Bloqueia se não houver estoque suficiente
    IF NEW.quantidade > v_estoque_atual THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: Quantidade solicitada excede o estoque disponível na prateleira.';
    END IF;

    -- Preenche com o preço oficial se vier zerado ou vazio (NULL)
    IF NEW.preco_unitario IS NULL OR NEW.preco_unitario <= 0 THEN
        SET NEW.preco_unitario = v_preco_tabela;
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_apos_inserir_item
AFTER INSERT ON itens_pedido
FOR EACH ROW
BEGIN
    -- 1. Desconta a quantidade do estoque do produto
    UPDATE produtos
    SET estoque = estoque - NEW.quantidade
    WHERE id_produto = NEW.id_produto;

    -- 2. Soma o valor do item no total do pedido
    UPDATE pedidos
    SET valor_total = COALESCE(valor_total, 0) + (NEW.quantidade * NEW.preco_unitario)
    WHERE id_pedido = NEW.id_pedido;

    -- 3. Registra a baixa na auditoria
    INSERT INTO log_auditoria_operacoes (descricao, data_operacao)
    VALUES (
        CONCAT('Baixa de estoque: ', NEW.quantidade, ' un. do produto ID ', NEW.id_produto, ' no pedido ID ', NEW.id_pedido),
        NOW()
    );
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_apos_deletar_item
AFTER DELETE ON itens_pedido
FOR EACH ROW
BEGIN
    -- 1. Devolve as unidades para o estoque
    UPDATE produtos
    SET estoque = estoque + OLD.quantidade
    WHERE id_produto = OLD.id_produto;

    -- 2. Abate o valor do item no total do pedido
    UPDATE pedidos
    SET valor_total = valor_total - (OLD.quantidade * OLD.preco_unitario)
    WHERE id_pedido = OLD.id_pedido;

    -- 3. Registra o estorno na auditoria
    INSERT INTO log_auditoria_operacoes (descricao, data_operacao)
    VALUES (
        CONCAT('Estorno de item: ', OLD.quantidade, ' un. do produto ID ', OLD.id_produto, ' removidas do pedido ID ', OLD.id_pedido),
        NOW()
    );
END //

DELIMITER ;


-- 1. Criação dos 3 usuários locais
CREATE USER 'admin_dba'@'localhost' IDENTIFIED BY 'Dba@Tech2026';
CREATE USER 'gerente_comercial'@'localhost' IDENTIFIED BY 'Gerente@2026';
CREATE USER 'operador_pdv'@'localhost' IDENTIFIED BY 'Pdv@Tech2026';

-- 2. Permissões do Administrador do Banco (Controle total + repasse de permissões)
GRANT ALL PRIVILEGES ON db_techmart.* TO 'admin_dba'@'localhost' WITH GRANT OPTION;

-- 3. Permissões iniciais do Gerente Comercial
GRANT SELECT ON db_techmart.* TO 'gerente_comercial'@'localhost';
GRANT INSERT, UPDATE, DELETE ON db_techmart.produtos TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON PROCEDURE db_techmart.sp_aplicar_desconto_categoria TO 'gerente_comercial'@'localhost';
GRANT EXECUTE ON FUNCTION db_techmart.fn_classificar_fidelidade_cliente TO 'gerente_comercial'@'localhost';

-- 4. Permissões do Operador de Caixa (Apenas leitura e inserção no frente de caixa)
GRANT SELECT ON db_techmart.produtos TO 'operador_pdv'@'localhost';
GRANT SELECT ON db_techmart.clientes TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.pedidos TO 'operador_pdv'@'localhost';
GRANT SELECT, INSERT ON db_techmart.itens_pedido TO 'operador_pdv'@'localhost';

-- 5. Ajuste de Auditoria: Remove a alteração direta na tabela produtos do gerente
REVOKE INSERT, UPDATE, DELETE ON db_techmart.produtos FROM 'gerente_comercial'@'localhost';

-- Aplica as alterações de privilégios imediatamente
FLUSH PRIVILEGES;

