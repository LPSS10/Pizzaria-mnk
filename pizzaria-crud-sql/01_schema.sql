IF DB_ID(N'PizzariaMNK') IS NULL
    CREATE DATABASE PizzariaMNK;
GO

USE PizzariaMNK;
GO

CREATE TABLE clientes (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome NVARCHAR(120) NOT NULL,
    email NVARCHAR(120) NOT NULL UNIQUE,
    telefone VARCHAR(20) NOT NULL,
    senha_hash NVARCHAR(255) NOT NULL,
    criado_em DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
);

CREATE TABLE cep_entrega (
    id INT IDENTITY(1,1) PRIMARY KEY,
    cep_inicio CHAR(8) NOT NULL,
    cep_fim CHAR(8) NOT NULL,
    regiao NVARCHAR(80) NOT NULL,
    valor_frete DECIMAL(10, 2) NOT NULL,
    CONSTRAINT CK_cep_intervalo CHECK (cep_inicio <= cep_fim),
    CONSTRAINT CK_cep_frete CHECK (valor_frete >= 0)
);

CREATE TABLE sabores_pizza (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome NVARCHAR(80) NOT NULL UNIQUE,
    descricao NVARCHAR(255) NULL,
    preco_broto DECIMAL(10, 2) NOT NULL,
    preco_media DECIMAL(10, 2) NOT NULL,
    preco_grande DECIMAL(10, 2) NOT NULL,
    ativo BIT NOT NULL DEFAULT 1,
    CONSTRAINT CK_sabores_precos CHECK (preco_broto > 0 AND preco_media >= preco_broto AND preco_grande >= preco_media)
);

CREATE TABLE bordas_recheadas (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome NVARCHAR(50) NOT NULL UNIQUE,
    preco_adicional DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    CONSTRAINT CK_borda_preco CHECK (preco_adicional >= 0)
);

CREATE TABLE produtos (
    id INT IDENTITY(1,1) PRIMARY KEY,
    nome NVARCHAR(100) NOT NULL,
    categoria VARCHAR(40) NOT NULL,
    volume VARCHAR(30) NOT NULL,
    preco DECIMAL(10, 2) NOT NULL,
    ativo BIT NOT NULL DEFAULT 1,
    CONSTRAINT CK_produtos_categoria CHECK (categoria IN ('REFRIGERANTE_LATA', 'REFRIGERANTE_2L', 'CERVEJA')),
    CONSTRAINT CK_produtos_preco CHECK (preco > 0)
);

CREATE TABLE pedidos (
    id INT IDENTITY(1,1) PRIMARY KEY,
    cliente_id INT NOT NULL,
    cep_destino CHAR(8) NOT NULL,
    endereco_entrega NVARCHAR(200) NOT NULL,
    valor_frete DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    status VARCHAR(30) NOT NULL DEFAULT 'ABERTO',
    criado_em DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    atualizado_em DATETIME2 NULL,
    CONSTRAINT FK_pedidos_clientes FOREIGN KEY (cliente_id) REFERENCES clientes(id),
    CONSTRAINT CK_pedidos_status CHECK (status IN ('ABERTO', 'EM_PREPARO', 'SAIU_ENTREGA', 'ENTREGUE', 'CANCELADO')),
    CONSTRAINT CK_pedidos_frete CHECK (valor_frete >= 0)
);

CREATE TABLE itens_pedido (
    id INT IDENTITY(1,1) PRIMARY KEY,
    pedido_id INT NOT NULL,
    tipo_item VARCHAR(20) NOT NULL,
    tamanho VARCHAR(20) NULL,
    sabor_1_id INT NULL,
    sabor_2_id INT NULL,
    borda_id INT NULL,
    produto_id INT NULL,
    quantidade INT NOT NULL DEFAULT 1,
    preco_unitario DECIMAL(10, 2) NOT NULL,
    CONSTRAINT FK_itens_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
    CONSTRAINT FK_itens_sabor1 FOREIGN KEY (sabor_1_id) REFERENCES sabores_pizza(id),
    CONSTRAINT FK_itens_sabor2 FOREIGN KEY (sabor_2_id) REFERENCES sabores_pizza(id),
    CONSTRAINT FK_itens_borda FOREIGN KEY (borda_id) REFERENCES bordas_recheadas(id),
    CONSTRAINT FK_itens_produto FOREIGN KEY (produto_id) REFERENCES produtos(id),
    CONSTRAINT CK_itens_tipo CHECK (tipo_item IN ('PIZZA', 'BEBIDA')),
    CONSTRAINT CK_itens_tamanho CHECK (tamanho IS NULL OR tamanho IN ('BROTO', 'MEDIA', 'GRANDE')),
    CONSTRAINT CK_itens_qtd CHECK (quantidade > 0),
    CONSTRAINT CK_itens_preco CHECK (preco_unitario >= 0),
    CONSTRAINT CK_itens_pizza_bebida CHECK (
        (tipo_item = 'PIZZA' AND tamanho IS NOT NULL AND sabor_1_id IS NOT NULL AND produto_id IS NULL)
        OR
        (tipo_item = 'BEBIDA' AND produto_id IS NOT NULL AND sabor_1_id IS NULL AND sabor_2_id IS NULL)
    )
);
GO

CREATE INDEX IX_cep_entrega_faixa ON cep_entrega (cep_inicio, cep_fim);
CREATE INDEX IX_pedidos_cliente_status ON pedidos (cliente_id, status, criado_em DESC);
CREATE INDEX IX_itens_pedido_pedido ON itens_pedido (pedido_id);
GO

CREATE OR ALTER VIEW vw_resumo_pedidos
AS
SELECT
    p.id AS pedido_id,
    c.nome AS cliente,
    c.telefone,
    p.status,
    p.cep_destino,
    p.endereco_entrega,
    p.valor_frete,
    CAST(ISNULL(SUM(i.quantidade * i.preco_unitario), 0) AS DECIMAL(10, 2)) AS subtotal_itens,
    CAST(ISNULL(SUM(i.quantidade * i.preco_unitario), 0) + p.valor_frete AS DECIMAL(10, 2)) AS total_geral,
    p.criado_em,
    p.atualizado_em
FROM pedidos p
INNER JOIN clientes c ON c.id = p.cliente_id
LEFT JOIN itens_pedido i ON i.pedido_id = p.id
GROUP BY
    p.id, c.nome, c.telefone, p.status, p.cep_destino,
    p.endereco_entrega, p.valor_frete, p.criado_em, p.atualizado_em;
GO