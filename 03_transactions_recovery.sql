-- =====================================================
-- 03_transactions_recovery.sql
-- Desafio DIO: Transações, Recovery e Backup
-- Parte 1: Transações e Recovery
-- =====================================================

-- =====================================================
-- CENÁRIO 1
-- Transação manual com INSERT / SELECT / UPDATE / DELETE
-- =====================================================

USE transactionExample;

-- Desabilita autocommit para controle manual da transação
SET autocommit = 0;

-- Inicia transação
START TRANSACTION;

-- INSERT na tabela orders
INSERT INTO orders (orderNumbers, orderDate, requiredDate, shippedDate, orderStatus, customerNumber)
VALUES (1001, '2025-03-01', '2025-03-10', '2025-03-05', 'EM PROGRESSO', 1);

-- INSERT na tabela ordersDetails
INSERT INTO ordersDetails (orderNumbers, productCode, quantityOrder, price)
VALUES (1001, 'PROD_001', 2, '150.00');

-- SELECT para visualizar os dados inseridos dentro da transação
SELECT * FROM orders WHERE orderNumbers = 1001;
SELECT * FROM ordersDetails WHERE orderNumbers = 1001;

-- UPDATE dentro da transação
UPDATE orders
SET orderStatus = 'DESPACHADO'
WHERE orderNumbers = 1001;

-- SELECT para verificar atualização
SELECT * FROM orders WHERE orderNumbers = 1001;

-- DELETE dentro da transação
DELETE FROM ordersDetails
WHERE orderNumbers = 1001
  AND productCode = 'PROD_001';

-- SELECT para verificar remoção
SELECT * FROM ordersDetails WHERE orderNumbers = 1001;

-- ROLLBACK para desfazer tudo que foi executado acima
ROLLBACK;

-- Verificação após rollback
SELECT * FROM orders WHERE orderNumbers = 1001;
SELECT * FROM ordersDetails WHERE orderNumbers = 1001;


-- =====================================================
-- CENÁRIO 2
-- Transação com COMMIT
-- =====================================================

START TRANSACTION;

INSERT INTO orders (orderNumbers, orderDate, requiredDate, shippedDate, orderStatus, customerNumber)
VALUES (1002, '2025-03-02', '2025-03-12', '2025-03-06', 'EM PROGRESSO', 2);

INSERT INTO ordersDetails (orderNumbers, productCode, quantityOrder, price)
VALUES (1002, 'PROD_002', 3, '200.00');

UPDATE orders
SET orderStatus = 'DESPACHADO'
WHERE orderNumbers = 1002;

COMMIT;

-- Verificação após commit
SELECT * FROM orders WHERE orderNumbers = 1002;
SELECT * FROM ordersDetails WHERE orderNumbers = 1002;


-- =====================================================
-- CENÁRIO 3
-- Transação com SAVEPOINT e rollback parcial
-- =====================================================

START TRANSACTION;

INSERT INTO orders (orderNumbers, orderDate, requiredDate, shippedDate, orderStatus, customerNumber)
VALUES (1003, '2025-03-03', '2025-03-15', '2025-03-07', 'EM PROGRESSO', 3);

SAVEPOINT sp_order_created;

INSERT INTO ordersDetails (orderNumbers, productCode, quantityOrder, price)
VALUES (1003, 'PROD_003', 5, '99.90');

SAVEPOINT sp_detail_created;

-- Simulando erro lógico: remoção do detalhe
DELETE FROM ordersDetails
WHERE orderNumbers = 1003
  AND productCode = 'PROD_003';

-- Rollback parcial: volta para o ponto onde o detalhe existia
ROLLBACK TO sp_detail_created;

-- Finaliza salvando a transação
COMMIT;

-- Verificação final
SELECT * FROM orders WHERE orderNumbers = 1003;
SELECT * FROM ordersDetails WHERE orderNumbers = 1003;


-- =====================================================
-- CENÁRIO 4
-- Stored Procedure com controle transacional
-- Regras:
-- - Em caso de erro: rollback total
-- - Em caso de erro após savepoint: rollback parcial
-- =====================================================

USE transactionExample;

DROP PROCEDURE IF EXISTS sp_insert_order_transaction;

DELIMITER //

CREATE PROCEDURE sp_insert_order_transaction(
    IN p_orderNumber INT,
    IN p_orderDate DATE,
    IN p_requiredDate DATE,
    IN p_shippedDate DATE,
    IN p_orderStatus VARCHAR(50),
    IN p_customerNumber INT,
    IN p_productCode VARCHAR(255),
    IN p_quantity INT,
    IN p_price VARCHAR(255)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'Erro na transação. Executado ROLLBACK total.' AS mensagem;
    END;

    START TRANSACTION;

    INSERT INTO orders (orderNumbers, orderDate, requiredDate, shippedDate, orderStatus, customerNumber)
    VALUES (p_orderNumber, p_orderDate, p_requiredDate, p_shippedDate, p_orderStatus, p_customerNumber);

    SAVEPOINT sp_after_order;

    INSERT INTO ordersDetails (orderNumbers, productCode, quantityOrder, price)
    VALUES (p_orderNumber, p_productCode, p_quantity, p_price);

    COMMIT;

    SELECT 'Transação concluída com sucesso.' AS mensagem;
END//

DELIMITER ;

-- TESTE DA PROCEDURE
CALL sp_insert_order_transaction(
    1004,
    '2025-03-04',
    '2025-03-14',
    '2025-03-08',
    'EM PROGRESSO',
    4,
    'PROD_004',
    10,
    '300.00'
);

SELECT * FROM orders WHERE orderNumbers = 1004;
SELECT * FROM ordersDetails WHERE orderNumbers = 1004;


-- =====================================================
-- CENÁRIO 5
-- Procedure com SAVEPOINT + rollback parcial controlado
-- =====================================================

DROP PROCEDURE IF EXISTS sp_insert_order_with_savepoint;

DELIMITER //

CREATE PROCEDURE sp_insert_order_with_savepoint(
    IN p_orderNumber INT,
    IN p_productCode VARCHAR(255),
    IN p_quantity INT,
    IN p_price VARCHAR(255)
)
BEGIN
    DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK TO sp_order_only;
        COMMIT;
        SELECT 'Erro na inserção do detalhe. Pedido mantido e detalhe desfeito.' AS mensagem;
    END;

    START TRANSACTION;

    INSERT INTO orders (orderNumbers, orderDate, requiredDate, shippedDate, orderStatus, customerNumber)
    VALUES (p_orderNumber, CURDATE(), CURDATE(), CURDATE(), 'EM PROGRESSO', 1);

    SAVEPOINT sp_order_only;

    INSERT INTO ordersDetails (orderNumbers, productCode, quantityOrder, price)
    VALUES (p_orderNumber, p_productCode, p_quantity, p_price);

    COMMIT;

    SELECT 'Pedido e detalhe inseridos com sucesso.' AS mensagem;
END//

DELIMITER ;

-- TESTE
CALL sp_insert_order_with_savepoint(1005, 'PROD_005', 2, '120.00');

SELECT * FROM orders WHERE orderNumbers = 1005;
SELECT * FROM ordersDetails WHERE orderNumbers = 1005;


-- =====================================================
-- Reativando autocommit ao final
-- =====================================================
SET autocommit = 1;