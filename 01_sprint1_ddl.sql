DROP DATABASE IF EXISTS db_techmart;

CREATE DATABASE db_techmart;
USE db_techmart;

CREATE TABLE IF NOT EXISTS regioes(
id_regiao INT AUTO_INCREMENT PRIMARY KEY,
nome_regiao VARCHAR(100) NOT NULL 
);

CREATE TABLE IF NOT EXISTS filiais(
id_filial INT AUTO_INCREMENT PRIMARY KEY,
nome_loja VARCHAR(100) NOT NULL,
cidade VARCHAR (100) NOT NULL,
nome_regiao INT,
FOREIGN KEY(nome_regiao) REFERENCES regioes(id_regiao)
);

CREATE TABLE IF NOT EXISTS departamentos(
id_departamentos INT AUTO_INCREMENT PRIMARY KEY,
nome VARCHAR (100) NOT NULL UNIQUE
);

 CREATE TABLE IF NOT EXISTS colaboradores(
   matricula INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR (100) NOT NULL,
    email VARCHAR (150) NOT NULL,
    cargo VARCHAR(50) NOT NULL,
    salario DECIMAL(10, 2) NOT NULL,
    id_filial INT NOT NULL,
    id_departamento INT,
    id_supervisor INT,
    FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
    FOREIGN KEY(id_departamento)REFERENCES departamentos (id_departamentos),
	FOREIGN KEY (id_supervisor) REFERENCES colaboradores(matricula)
 );
 
 CREATE TABLE IF NOT EXISTS clientes(
 id_cliente INT AUTO_INCREMENT PRIMARY KEY,
 nome VARCHAR(150) NOT NULL,
 tipo_cliente ENUM('PF', 'PJ') NOT NULL,
 cidade VARCHAR (100) NOT NULL,
 documento VARCHAR(20)
 );
 
 CREATE TABLE IF NOT EXISTS categoria(
 id_categoria INT AUTO_INCREMENT PRIMARY KEY, 
 nome VARCHAR(50) NOT NULL
 );
 
 CREATE TABLE IF NOT EXISTS produtos(
 id_produto INT AUTO_INCREMENT PRIMARY KEY,
 nome_produto VARCHAR (100) NOT NULL,
 preco DECIMAL(10,2) NOT NULL,
 estoque INT NOT NULL DEFAULT 0,
 id_categoria INT NOT NULL,
 FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria)
 );
 
 CREATE TABLE IF NOT EXISTS pedidos(
id_pedido INT AUTO_INCREMENT PRIMARY KEY,
data_compra DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
id_filial INT NOT NULL,
matricula INT NOT NULL,
id_cliente INT,
valor_total DECIMAL(10,2) NOT NULL DEFAULT 0,
FOREIGN KEY (id_filial) REFERENCES filiais(id_filial),
FOREIGN KEY (matricula) REFERENCES colaboradores(matricula),
FOREIGN KEY (id_cliente)REFERENCES clientes(id_cliente)
 );
 
 CREATE TABLE IF NOT EXISTS itens_pedido(
 id_item INT AUTO_INCREMENT PRIMARY KEY,
 id_produto INT NOT NULL,
 id_pedido INT NOT NULL,
 quantidade INT NOT NULL,
 preco_unitario DECIMAL (10,2) NOT NULL,
 FOREIGN KEY (id_pedido) REFERENCES pedidos(id_pedido),
 FOREIGN KEY (id_produto) REFERENCES produtos(id_produto)
 );
 
 CREATE TABLE IF NOT EXISTS log_auditoria_operacoes(
id_log INT AUTO_INCREMENT PRIMARY KEY,
data_log DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
tipo_operacao VARCHAR (50) NOT NULL,
descricao TEXT NOT NULL,
usuario_banco VARCHAR (100) NOT NULL DEFAULT (CURRENT_USER())
);



