USE PizzariaMNK;
GO

DECLARE @NovoPedidoId INT;
DECLARE @BordaCatupiry INT = (SELECT id FROM bordas_recheadas WHERE nome = N'Catupiry');

EXEC sp_CriarPedido
    @cliente_id = 1,
    @cep_destino = '08970100',
    @endereco_entrega = N'Rua Exemplo, 123',
    @pedido_id = @NovoPedidoId OUTPUT;

EXEC sp_AdicionarItemPedido
    @pedido_id = @NovoPedidoId,
    @tipo_item = 'PIZZA',
    @tamanho = 'GRANDE',
    @sabor_1_id = 1,
    @sabor_2_id = 3,
    @borda_id = @BordaCatupiry,
    @quantidade = 1;

EXEC sp_AdicionarItemPedido @pedido_id = @NovoPedidoId, @tipo_item = 'BEBIDA', @produto_id = 3, @quantidade = 1;
EXEC sp_AdicionarItemPedido @pedido_id = @NovoPedidoId, @tipo_item = 'BEBIDA', @produto_id = 5, @quantidade = 2;

EXEC sp_ConsultarPedido @pedido_id = @NovoPedidoId;

EXEC sp_AtualizarPedido
    @pedido_id = @NovoPedidoId,
    @novo_cep = '08710000',
    @novo_endereco = N'Av. Nova, 456',
    @novo_status = 'EM_PREPARO';

EXEC sp_ConsultarPedido @pedido_id = @NovoPedidoId;

-- Descomente para limpar o pedido de teste:
-- EXEC sp_ExcluirPedido @pedido_id = @NovoPedidoId;
GO