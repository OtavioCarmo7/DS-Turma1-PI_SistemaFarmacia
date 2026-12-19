-- ================================= BANCO DE DADOS =================================
CREATE DATABASE IF NOT EXISTS dbSannus; -- Cria o banco se não existit ainda dbSannus

USE dbSannus;

-- ================================= APAGAR TABELAS =================================

DROP TABLE IF EXISTS Tbl_Produto_Venda;
DROP TABLE IF EXISTS Tbl_Pagamento_Venda;
DROP TABLE IF EXISTS Tbl_Venda;
DROP TABLE IF EXISTS Tbl_Estoque;
DROP TABLE IF EXISTS Tbl_Lote;
DROP TABLE IF EXISTS Tbl_Produto_Compra;
DROP TABLE IF EXISTS Tbl_Compra;
DROP TABLE IF EXISTS Tbl_Produto;
DROP TABLE IF EXISTS Tbl_Cliente_Endereco;
DROP TABLE IF EXISTS Tbl_Fornecedor_Endereco;
DROP TABLE IF EXISTS Tbl_Endereco;
DROP TABLE IF EXISTS Tbl_Funcionario;
DROP TABLE IF EXISTS Tbl_Cliente;
DROP TABLE IF EXISTS Tbl_Telefone_Usuario;
DROP TABLE IF EXISTS Tbl_Usuario;
DROP TABLE IF EXISTS Tbl_Telefone_Fornecedor;
DROP TABLE IF EXISTS Tbl_Fornecedor;

SET FOREIGN_KEY_CHECKS = 1;

-- ================================= TABELAS =================================

-- TABELAS Fornecedor, Telefone

CREATE TABLE Tbl_Fornecedor 
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nome VARCHAR(255) NOT NULL,
	cnpj CHAR(14) NOT NULL,
	email VARCHAR(255) UNIQUE NOT NULL
);

CREATE TABLE Tbl_Telefone_Fornecedor
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Fornecedor INT NOT NULL,
	telefone VARCHAR(14),
	FOREIGN KEY (id_Fornecedor) REFERENCES Tbl_Fornecedor(id)
);

-- TABELAS Usuario, Telefone_Usuario, Cliente e Funcionario

CREATE TABLE Tbl_Usuario 
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nome VARCHAR(255) NOT NULL,
	cpf CHAR(11) NOT NULL,
	email VARCHAR(255) UNIQUE NOT NULL,
	senha VARCHAR(65) NOT NULL,
	data_Nasc DATE NOT NULL,
    foto_perfil VARCHAR(500)
);

CREATE TABLE Tbl_Telefone_Usuario
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Usuario INT NOT NULL,
	telefone CHAR(14) NOT NULL,
	FOREIGN KEY (id_Usuario) REFERENCES Tbl_Usuario(id)
);

CREATE TABLE Tbl_Cliente 
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Usuario INT NOT NULL,
	aceita_Ofertas BIT,
    status ENUM('ativo','deletado') NOT NULL DEFAULT 'ativo',
	FOREIGN KEY (id_Usuario) REFERENCES Tbl_Usuario(id)
);

CREATE TABLE Tbl_Funcionario 
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Usuario INT NOT NULL,
	data_Admissao DATE NOT NULL,
	cargo ENUM('administrador', 'gerente', 'atendente', 'farmacêutico') NOT NULL,
	situacao ENUM('ativo', 'afastado', 'demitido', 'pendente') NOT NULL DEFAULT 'pendente',
	FOREIGN KEY (id_Usuario) REFERENCES Tbl_Usuario(id)
);

-- TABELAS Endereço, Fornecedor_Endereço, Cliente_Endereço

CREATE TABLE Tbl_Endereco
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	cep VARCHAR(9) NOT NULL,
	logradouro VARCHAR(50) NOT NULL,
	bairro VARCHAR(50) NOT NULL,
	cidade VARCHAR(100) NOT NULL,
	uf CHAR(2) NOT NULL
);

CREATE TABLE Tbl_Fornecedor_Endereco 
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Fornecedor INT NOT NULL,
	id_Endereco INT NOT NULL,
	numero VARCHAR(5) NOT NULL,
	complemento VARCHAR(20),
	referencia VARCHAR(100),
	FOREIGN KEY (id_Endereco) REFERENCES Tbl_Endereco(id),
	FOREIGN KEY (id_Fornecedor) REFERENCES Tbl_Fornecedor(id)
);
 
CREATE TABLE Tbl_Cliente_Endereco
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Endereco INT NOT NULL,
	id_Cliente INT NOT NULL,
	numero VARCHAR(5) NOT NULL,
	complemento VARCHAR(20),
	referencia VARCHAR(100),
	FOREIGN KEY (id_Endereco) REFERENCES Tbl_Endereco(id),
	FOREIGN KEY (id_Cliente) REFERENCES Tbl_Cliente(id)
);

-- TABELAS Produto, Compra, Lote, Estoque, ProdutoVenda, Venda, Forma de Pagamento

CREATE TABLE Tbl_Produto
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	nome VARCHAR(100) NOT NULL,
	descricao VARCHAR(255) NOT NULL,
	preco DECIMAL(7,2) NOT NULL,
	tarja ENUM('isenta', 'amarela', 'vermelha', 'preta') DEFAULT 'isenta' NOT NULL,
    cod_barras CHAR(14) NOT NULL,
    foto_produto MEDIUMBLOB NULL,
	status ENUM('disponivel','indisponivel')
);

CREATE TABLE Tbl_Compra
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Fornecedor INT NOT NULL,
	data_Compra DATE NOT NULL,
	total_Compra DECIMAL (10,2),
	FOREIGN KEY (id_Fornecedor) REFERENCES Tbl_Fornecedor(id)
);

CREATE TABLE Tbl_Produto_Compra
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Produto INT NOT NULL,
	id_Compra INT NOT NULL,
	qnt INT NOT NULL,
	valor_Unitario DECIMAL (8,2) NOT NULL,
	FOREIGN KEY (id_Produto) REFERENCES Tbl_Produto(id),
	FOREIGN KEY (id_Compra) REFERENCES Tbl_Compra(id)
);

CREATE TABLE Tbl_Lote
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Produto_Compra INT NOT NULL,
	cod VARCHAR(10) NOT NULL,
	qnt INT NOT NULL,
	validade DATE NOT NULL,
	FOREIGN KEY (id_Produto_Compra) REFERENCES Tbl_Produto_Compra(id)
);

CREATE TABLE Tbl_Estoque
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Lote INT NOT NULL,
	posicao VARCHAR(30) NOT NULL,
	FOREIGN KEY (id_Lote) REFERENCES Tbl_Lote(id)
);

CREATE TABLE Tbl_Venda
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Cliente INT NOT NULL,
	id_Funcionario INT NULL,
	nfe VARCHAR(100) NULL,
	valor DECIMAL(8,2) NOT NULL,
	data_Venda DATETIME NOT NULL,
	canal_Venda ENUM('presencial', 'aplicativo', 'site', 'pendente') NOT NULL DEFAULT 'pendente',
    status_pagamento VARCHAR(24) NOT NULL DEFAULT 'pending',
    referencia VARCHAR(36) DEFAULT NULL,
	mp_payment_id VARCHAR(100) DEFAULT NULL,
	FOREIGN KEY (id_Cliente) REFERENCES Tbl_Cliente(id),
	FOREIGN KEY (id_Funcionario) REFERENCES Tbl_Funcionario(id)
);

CREATE TABLE Tbl_Pagamento_Venda
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Venda INT NOT NULL,
	forma_Pagamento VARCHAR(9) NOT NULL,
	valor_Pago DECIMAL (10,2) NOT NULL,-- Quanto essa forma de pagamento supriu do valor da venda
	valor_Recebido DECIMAL(10,2), -- Só preenchido quando 'forma_Pagamento' = 'dinheiro'
	troco DECIMAL(10,2), -- troco = valor_Recebido - valor_Pago, só calculado quando valor_Recebido não é nulo
	situacao VARCHAR(8) NOT NULL,
	FOREIGN KEY (id_Venda) REFERENCES Tbl_Venda(id)
);

CREATE TABLE Tbl_Produto_Venda
(
	id INT PRIMARY KEY AUTO_INCREMENT,
	id_Venda INT NOT NULL,
	id_Produto INT NOT NULL,
	qnt INT NOT NULL,
	valor_Unitario DECIMAL(8,2) NOT NULL,
	FOREIGN KEY (id_Venda) REFERENCES Tbl_Venda (id),
	FOREIGN KEY (id_Produto) REFERENCES Tbl_Produto (id)
);

-- ================================= TESTANDO PROCEDURES =================================

-- === AddFornecedor ==
CALL sp_AddFornecedor ('Andre', '09090909090991', 'andra@gmail.com', '99999999999999', 1, '223233456', 'a', 'a', 'a', 'a', 'a', 'a', 'a');

SELECT * FROM Tbl_Endereco;
SELECT * FROM Tbl_Fornecedor;
SELECT * FROM Tbl_Telefone_Fornecedor;

-- == AddFuncionario ==
CALL sp_AddFuncionario ('Fábio', 12312312234, 'fabio@gmail.com', 11992180909, '09-11-21', 88877765456789, '07-06-24', 'gerente', 'Ativo');

SELECT * FROM Tbl_Usuario;
SELECT * FROM Tbl_Telefone_Usuario;
SELECT * FROM Tbl_Funcionario;

-- == ReporEstoque ==

-- Para repor o estoque tenho que 

CALL sp_ReporEstoque 
(
	1, 
    1195.00, 
    '[{"id_Produto": 4, "qnt": 2, "valor_Unitario": 20.00, "cod": "L004", "validade": "2027-01-05", "posicao": "A1-P5"}]'
);

SELECT * FROM Tbl_Compra ORDER BY id DESC;
SELECT * FROM Tbl_Produto_Compra ORDER BY id DESC;
SELECT * FROM Tbl_Lote ORDER BY id DESC;
SELECT * FROM Tbl_Estoque ORDER BY id DESC;

-- == AddCliente ==

CALL sp_AddCliente 
(
	'Otávio', 
    '99999999999', 
    'otavio.augusto@gmail.com', 
    'Ota_01', 
    '2006-10-02', 
    '11992181212', 
    1
);

SELECT * FROM Tbl_Cliente;
SELECT * FROM Tbl_Usuario;
SELECT * FROM Tbl_Telefone_Usuario;

-- == realizarVenda ==

-- Confirme que já existe fornecedor/produto/cliente/funcionário cadastrados antes de testar
SELECT * FROM Tbl_Produto;
SELECT * FROM Tbl_Cliente;
SELECT * FROM Tbl_Funcionario;
INSERT INTO Tbl_Produto (nome, descricao, preco, tarja, foto_produto, cod_barras) VALUES
('teste', 'remedio teste', 0.1, 'isenta', '', '23456789012345');

-- ===== TESTE 1: venda com 2 produtos, pagamento em dinheiro com troco =====

CALL sp_realizarVenda 
(
	2, 
	1, 
    'NFE-0001', 
    'presencial', 
    'dinheiro', 
    50.90, 
    60.00, 
    'pago', 
    '[{"id_Produto": 1, "qnt": 2, "valor_Unitario": 12.50}]'
);

-- Confere os resultados
SELECT * FROM Tbl_Venda ORDER BY id DESC;
SELECT * FROM Tbl_Produto_Venda ORDER BY id DESC;
SELECT * FROM Tbl_Pagamento_Venda ORDER BY id DESC;

-- == ViewVendas ==
CALL sp_ViewVendas;

CALL sp_ViewVendaId(1);

-- == ViewContaCliente ==

CALL sp_ViewContaCliente (7);

-- == ViewCliente

CALL sp_ViewCliente (7);

-- == ViewEstoque

CALL sp_ViewQntProduto('23456789012344');

-- == anonimizarCliente
SELECT * FROM Tbl_Cliente;
SELECT * FROM Tbl_Usuario;
CALL sp_anonimizarCliente (12);

SET time_zone = '-03:00';
-- Ou, se o servidor tiver as tabelas de fuso carregadas:
SET time_zone = 'America/Sao_Paulo';

SELECT
            c.id,
            u.nome,
            u.email,
            u.cpf,
            e.logradouro,
            te.telefone
        FROM Tbl_Cliente c
        INNER JOIN Tbl_Usuario u ON u.id = c.id_Usuario 
        INNER JOIN Tbl_Cliente_Endereco ce ON c.id = ce.id_Cliente  
        INNER JOIN Tbl_Endereco e ON e.id = ce.id_Endereco 
        INNER JOIN Tbl_Telefone_Usuario te ON te.id_usuario = u.id
        ORDER BY u.nome;
SELECT * FROM Tbl_Cliente;
SELECT * FROM Tbl_Usua;

INSERT INTO Tbl_Endereco(cep, logradouro, bairro, cidade, uf) VALUES
('05767350', 'Rua Doutor Renato Bueno Neto', 'Jardim Catanduva', 'São Paulo', 'SP');

INSERT INTO Tbl_Cliente_Endereco(id_Endereco, id_Cliente, numero, complemento, referencia) VALUES
(1, 1, '595', 'Casa', 'Rua da feira');

INSERT INTO Tbl_Telefone_Usuario(id_Usuario, telefone) VALUES
(1, '11992181212');
