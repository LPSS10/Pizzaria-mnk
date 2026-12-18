USE PizzariaMNK;
GO

-- READ com filtro: bebidas por categoria
SELECT id, nome, categoria, volume, preco
FROM produtos
WHERE ativo = 1 AND categoria = 'CERVEJA'
ORDER BY preco;

-- READ com filtro: pedidos ativos por status
SELECT *
FROM vw_resumo_pedidos
WHERE status IN ('ABERTO', 'EM_PREPARO')
ORDER BY criado_em DESC;

-- CREATE: pedido de exemplo com borda e bebidas
DECLARE @PedidoId INT;
DECLARE @BordaCatupiry INT = (SELECT id FROM bordas_recheadas WHERE nome = N'Catupiry');
DECLARE @BordaCheddar INT = (SELECT id FROM bordas_recheadas WHERE nome = N'Cheddar');

EXEC sp_CriarPedido
    @cliente_id = 1,
    @cep_destino = '08970100',
    @endereco_entrega = N'Rua Exemplo, 123',
    @pedido_id = @PedidoId OUTPUT;

EXEC sp_AdicionarItemPedido
    @pedido_id = @PedidoId,
    @tipo_item = 'PIZZA',
    @tamanho = 'GRANDE',
    @sabor_1_id = 1,
    @sabor_2_id = 3,
    @borda_id = @BordaCatupiry,
    @quantidade = 1;

EXEC sp_AdicionarItemPedido
    @pedido_id = @PedidoId,
    @tipo_item = 'BEBIDA',
    @produto_id = 3,
    @quantidade = 1;

-- READ: resumo do pedido criado
SELECT * FROM vw_resumo_pedidos WHERE pedido_id = @PedidoId;

-- UPDATE: troca borda do item de pizza e recalcula frete/endereço
UPDATE itens_pedido
SET borda_id = @BordaCheddar,
    preco_unitario = preco_unitario - 8.00 + 8.00
WHERE pedido_id = @PedidoId AND tipo_item = 'PIZZA';

EXEC sp_AtualizarPedido
    @pedido_id = @PedidoId,
    @novo_cep = '08710000',
    @novo_endereco = N'Av. Nova, 456',
    @novo_status = 'EM_PREPARO';

-- DELETE: remove um item específico e depois o pedido de teste
DELETE FROM itens_pedido
WHERE pedido_id = @PedidoId AND tipo_item = 'BEBIDA' AND produto_id = 3;

EXEC sp_ExcluirPedido @pedido_id = @PedidoId;
GO