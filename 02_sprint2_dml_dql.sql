INSERT INTO regioes (id_regiao, nome_regiao) VALUES
  (1, 'sudeste'),
  (2, 'Sul'),
  (3, 'Nordeste');
  
  INSERT INTO filiais (id_filial, nome_loja, cidade, nome_regiao) VALUES
(10, 'TechMart SP Centro', 'São Paulo', 1),
(20, 'TechMart RJ Beira Mar', 'Rio de Janeiro', 1),
(30, 'TechMart Curitiba Batel', 'Curitiba', 2),
(40, 'TechMart Recife Antigo', 'Recife', 3);

 select * from filiais;
INSERT INTO departamentos (id_departamentos, nome) VALUES
(1, 'TI & Inovação'),
(2, 'Comercial & Vendas'),
(3, 'Recursos Humanos'),
(4, 'Logística & Suprimentos');

INSERT INTO colaboradores (matricula, nome, email, cargo, salario, id_filial,  id_departamento, id_supervisor) VALUES
(1, 'Fernando Silva', 'fernando@techmart.com', 'Diretor', 12.000, 10, 2 ,null),
(2, 'Roberto Costa', 'roberto@techmart.com', 'Lider de TI', 8.500, 10, 1, 1 ),
(3, 'Mariana Souza', 'mariana@techmart.com', 'Analista de Sistemas', 5.800, 10, 1, 2 ),
(4, 'Lucas Oliveira', 'lucas@techmart.com', 'Executivo de Vendas', 4.200, 10, 2, 1),
(5, 'Camilla Rocha', 'camilla@techmart.com', 'Gerente Regional', 9.000, 20, 2, 1),
(6, 'Gabriel Santos', 'gabriel@techmart.com', 'Vendedor Pleno', 3.400, 20, 2, 5),
(7, 'Patricia Melo', 'patricia@techmart.com', 'Analsta de RH', 4.600, 30, 3, 5),
(8, 'Diego Ferreira', 'diego@techmart.com', 'Trainee Corporativo', 2.100, 40,null ,3);

INSERT INTO clientes (id_cliente, nome, tipo_cliente, cidade, documento) VALUES
(101,'Alpha Tech Solutions SA', 'PJ', 'São Paulo', '11.222.333/0001-01'),
(102, 'Ana Beatriz Nogueira', 'PF', 'São Paulo', '123.456.789-00'),
(103, 'Carlos Eduardo Lopes', 'PF', 'Rio de Janeiro', '234.567.890-11'),
(104, 'SulVarejo Comércio LTDA', 'PJ', 'Curitiba', '44.555.666/0001-99'),
(105, 'Fernanda Vasconcelos', 'PF', 'Belo Horizonte', '345.678.901-22'),
(106, 'Nordeste Digital ME', 'PJ', 'Recife', '77.888.999/0001-55');

INSERT INTO categoria (id_categoria, nome) VALUES
(1, 'Hardware & Notebooks'),
(2, 'Periféricos & Acessórios'),
(3, 'Redes & Servidores'),
(4, 'Mobiliário Corporativo');

INSERT INTO produtos (id_produto, nome_produto, preco, estoque, id_categoria) VALUES
(1001, 'Notebook Pro Workstation', 6000.00, 20, 1),
(1002, 'SSD NVMe 1TB Ultra', 500.00 , 40, 1),
(1003, 'Mouse Vertical Ergonômico', 200.00 , 60, 2),
(1004, 'Teclado Mecânicoa RGB', 400.00 , 35, 2),
(1005, 'Switch Gigabit 24 Portas', 1500.00 , 12, 3),
(1006, 'Roteador Wi-Fi 6 Mesh', 800.00, 25, 3);

INSERT INTO pedidos (id_pedido, data_compra, id_filial, matricula, id_cliente, valor_total) VALUES
(5001, '2026-10-01 00:00:00', 10, 4, 101, 13000.00),
(5002, '2026-10-03 00:00:00', 10, 4, 102, 600.00),
(5003, '2026-10-05 00:00:00', 20, 6, 103, 3000.00),
(5004, '2026-10-10 00:00:00', 30, 7, 104, 1600.00),
(5005, '2026-10-12 00:00:00', 10, 4, 101, 1500.00),
(5006, '2026-10-15 00:00:00', 20, 6, null, 400.00);

INSERT INTO itens_pedido (id_pedido, id_produto, quantidade, preco_unitario) VALUES
(5001, 1001, 2, 6000.00),
(5001, 1002, 2, 500.00),
(5002, 1003, 1, 200.00),
(5002, 1004, 1, 400.00),
(5003, 1005, 2, 1500.00),
(5004, 1006, 2, 800.00),
(5005, 1002, 3, 500.00),
(5006, 1003, 2, 200.00);

SELECT
    f.nome_loja AS filial,
    COUNT(p.id_pedido) AS qtd_pedidos,
    COALESCE(SUM(p.valor_total), 0) AS total_faturado,
    COALESCE(ROUND(AVG(p.valor_total), 2), 0) AS ticket_medio
FROM filiais f
LEFT JOIN pedidos p ON f.id_filial = p.id_filial
GROUP BY f.id_filial, f.nome_loja
ORDER BY total_faturado DESC;

SELECT
    c.nome AS categoria,
    COUNT(pr.id_produto) AS produtos_diferentes,
    SUM(pr.preco * pr.estoque) AS valor_total_estoque
FROM categoria c
INNER JOIN produtos pr ON c.id_categoria = pr.id_categoria
GROUP BY c.id_categoria, c.nome
HAVING SUM(pr.preco * pr.estoque) > 25000.00;

SELECT
    p.id_pedido AS numero_pedido,
    p.data_compra,
    cl.nome AS cliente,
    cl.tipo_cliente,
    f.nome_loja AS filial,
    co.nome AS vendedor,
    p.valor_total
FROM pedidos p
INNER JOIN clientes cl ON p.id_cliente = cl.id_cliente
INNER JOIN filiais f ON p.id_filial = f.id_filial
INNER JOIN colaboradores co ON p.matricula = co.matricula;

SELECT
    d.nome AS departamento,
    COUNT(c.matricula) AS qtd_funcionarios,
    COALESCE(SUM(c.salario), 0) AS custo_total_folha
FROM departamentos d
LEFT JOIN colaboradores c ON d.id_departamentos = c.id_departamento
GROUP BY d.id_departamentos, d.nome;

SELECT
    c.nome AS categoria,
    p.nome_produto AS produto,
    p.preco
FROM produtos p
RIGHT JOIN categoria c ON p.id_categoria = c.id_categoria;

SELECT
    c.nome AS colaborador,
    c.cargo AS cargo_colaborador,
    c.salario,
    s.nome AS supervisor,
    s.cargo AS cargo_supervisor
FROM colaboradores c
LEFT JOIN colaboradores s ON c.id_supervisor = s.matricula;

SELECT
    c.nome AS colaborador,
    c.cargo,
    c.salario,
    f.nome_loja AS filial
FROM colaboradores c
INNER JOIN filiais f ON c.id_filial = f.id_filial
WHERE c.salario > (SELECT AVG(salario) FROM colaboradores);

SELECT
    c.id_cliente AS codigo,
    c.nome,
    c.cidade
FROM clientes c
WHERE EXISTS (
    SELECT 1
    FROM pedidos p
    WHERE p.id_cliente = c.id_cliente
);

SELECT
    c.id_cliente AS codigo,
    c.nome,
    c.cidade
FROM clientes c
WHERE NOT EXISTS (
    SELECT 1
    FROM pedidos p
    WHERE p.id_cliente = c.id_cliente
);

SELECT
    nome,
    cidade,
    'Cliente' AS origem
FROM clientes
UNION ALL
SELECT
    nome_loja,
    cidade,
    'Filial' AS origem
FROM filiais;

WITH total_vendas_vendedor AS (
    SELECT
        c.matricula,
        c.nome AS vendedor,
        SUM(p.valor_total) AS total_vendido
    FROM colaboradores c
    INNER JOIN pedidos p ON c.matricula = p.matricula
    GROUP BY c.matricula, c.nome
)
SELECT
    matricula,
    vendedor,
    total_vendido
FROM total_vendas_vendedor
WHERE total_vendido > (SELECT AVG(total_vendido) FROM total_vendas_vendedor);

