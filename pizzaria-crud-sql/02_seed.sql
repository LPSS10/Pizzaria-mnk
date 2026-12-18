USE PizzariaMNK;
GO

IF NOT EXISTS (SELECT 1 FROM cep_entrega)
BEGIN
    INSERT INTO cep_entrega (cep_inicio, cep_fim, regiao, valor_frete) VALUES
    ('08970000', '08979999', N'Centro / Próximo', 6.00),
    ('08700000', '08799999', N'Região Intermediária', 10.00),
    ('08800000', '08899999', N'Região Estendida', 15.00);
END

IF NOT EXISTS (SELECT 1 FROM bordas_recheadas)
BEGIN
    INSERT INTO bordas_recheadas (nome, preco_adicional) VALUES
    (N'Sem borda', 0.00),
    (N'Catupiry', 8.00),
    (N'Cheddar', 8.00);
END

IF NOT EXISTS (SELECT 1 FROM sabores_pizza)
BEGIN
    INSERT INTO sabores_pizza (nome, descricao, preco_broto, preco_media, preco_grande) VALUES
    (N'Calabresa', N'Molho de tomate, mussarela, calabresa e cebola', 32.00, 44.00, 56.00),
    (N'Mussarela', N'Molho de tomate, mussarela e orégano', 30.00, 42.00, 52.00),
    (N'Frango com Catupiry', N'Molho, frango desfiado e catupiry', 35.00, 48.00, 62.00),
    (N'Portuguesa', N'Presunto, ovo, cebola, ervilha e mussarela', 36.00, 50.00, 64.00);
END

IF NOT EXISTS (SELECT 1 FROM produtos)
BEGIN
    INSERT INTO produtos (nome, categoria, volume, preco) VALUES
    (N'Coca-Cola Lata', 'REFRIGERANTE_LATA', '350ml', 6.50),
    (N'Guaraná Antarctica Lata', 'REFRIGERANTE_LATA', '350ml', 6.00),
    (N'Coca-Cola Garrafa', 'REFRIGERANTE_2L', '2L', 14.00),
    (N'Guaraná Antarctica Garrafa', 'REFRIGERANTE_2L', '2L', 12.00),
    (N'Heineken Long Neck', 'CERVEJA', '330ml', 11.00),
    (N'Brahma Duplo Malte Lata', 'CERVEJA', '350ml', 5.50);
END

IF NOT EXISTS (SELECT 1 FROM clientes WHERE email = N'joao@email.com')
BEGIN
    INSERT INTO clientes (nome, email, telefone, senha_hash) VALUES
    (N'João Silva', N'joao@email.com', '11999990000', N'hash_exemplo_123');
END
GO