USE PizzariaMNK;
GO

CREATE OR ALTER PROCEDURE sp_CriarPedido
    @cliente_id INT,
    @cep_destino CHAR(8),
    @endereco_entrega NVARCHAR(200),
    @pedido_id INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        DECLARE @cep_limpo CHAR(8) = REPLACE(REPLACE(@cep_destino, '-', ''), ' ', '');
        DECLARE @valor_frete DECIMAL(10, 2);

        IF NOT EXISTS (SELECT 1 FROM clientes WHERE id = @cliente_id)
            THROW 50010, 'Cliente não encontrado.', 1;

        SELECT TOP 1 @valor_frete = valor_frete
        FROM cep_entrega
        WHERE @cep_limpo BETWEEN cep_inicio AND cep_fim;

        IF @valor_frete IS NULL
            THROW 50001, 'CEP fora da área de entrega cadastrada.', 1;

        INSERT INTO pedidos (cliente_id, cep_destino, endereco_entrega, valor_frete, status)
        VALUES (@cliente_id, @cep_limpo, @endereco_entrega, @valor_frete, 'ABERTO');

        SET @pedido_id = CAST(SCOPE_IDENTITY() AS INT);
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_AdicionarItemPedido
    @pedido_id INT,
    @tipo_item VARCHAR(20),
    @tamanho VARCHAR(20) = NULL,
    @sabor_1_id INT = NULL,
    @sabor_2_id INT = NULL,
    @borda_id INT = NULL,
    @produto_id INT = NULL,
    @quantidade INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @quantidade <= 0
            THROW 50004, 'Quantidade deve ser maior que zero.', 1;

        IF NOT EXISTS (SELECT 1 FROM pedidos WHERE id = @pedido_id)
            THROW 50005, 'Pedido inexistente.', 1;

        DECLARE @preco_unitario DECIMAL(10, 2);
        DECLARE @preco_borda DECIMAL(10, 2) = 0.00;

        IF @tipo_item = 'PIZZA'
        BEGIN
            IF @tamanho NOT IN ('BROTO', 'MEDIA', 'GRANDE') OR @sabor_1_id IS NULL
                THROW 50006, 'Tamanho e sabor principal são obrigatórios para pizza.', 1;

            SELECT @preco_unitario = MAX(
                CASE @tamanho
                    WHEN 'BROTO' THEN preco_broto
                    WHEN 'MEDIA' THEN preco_media
                    WHEN 'GRANDE' THEN preco_grande
                END
            )
            FROM sabores_pizza
            WHERE ativo = 1
              AND id IN (@sabor_1_id, ISNULL(@sabor_2_id, @sabor_1_id));

            IF @borda_id IS NOT NULL
            BEGIN
                SELECT @preco_borda = preco_adicional
                FROM bordas_recheadas
                WHERE id = @borda_id;

                IF @@ROWCOUNT = 0
                    THROW 50007, 'Borda recheada inválida.', 1;
            END

            SET @preco_unitario = @preco_unitario + @preco_borda;
        END
        ELSE IF @tipo_item = 'BEBIDA'
        BEGIN
            SELECT @preco_unitario = preco
            FROM produtos
            WHERE id = @produto_id AND ativo = 1;
        END
        ELSE
            THROW 50008, 'Tipo de item inválido.', 1;

        IF @preco_unitario IS NULL
            THROW 50002, 'Produto ou sabor inválido para adicionar ao pedido.', 1;

        INSERT INTO itens_pedido (
            pedido_id, tipo_item, tamanho, sabor_1_id, sabor_2_id,
            borda_id, produto_id, quantidade, preco_unitario
        )
        VALUES (
            @pedido_id, @tipo_item, @tamanho, @sabor_1_id, @sabor_2_id,
            @borda_id, @produto_id, @quantidade, @preco_unitario
        );

        UPDATE pedidos SET atualizado_em = SYSUTCDATETIME() WHERE id = @pedido_id;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_ConsultarPedido
    @pedido_id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM vw_resumo_pedidos WHERE pedido_id = @pedido_id;

    SELECT
        i.id AS item_id,
        i.tipo_item,
        i.tamanho,
        s1.nome AS sabor_1,
        s2.nome AS sabor_2,
        b.nome AS borda_recheada,
        b.preco_adicional AS valor_borda,
        pr.nome AS bebida,
        pr.volume,
        i.quantidade,
        i.preco_unitario,
        CAST(i.quantidade * i.preco_unitario AS DECIMAL(10, 2)) AS subtotal
    FROM itens_pedido i
    LEFT JOIN sabores_pizza s1 ON s1.id = i.sabor_1_id
    LEFT JOIN sabores_pizza s2 ON s2.id = i.sabor_2_id
    LEFT JOIN bordas_recheadas b ON b.id = i.borda_id
    LEFT JOIN produtos pr ON pr.id = i.produto_id
    WHERE i.pedido_id = @pedido_id
    ORDER BY i.id;
END;
GO

CREATE OR ALTER PROCEDURE sp_AtualizarPedido
    @pedido_id INT,
    @novo_cep CHAR(8) = NULL,
    @novo_endereco NVARCHAR(200) = NULL,
    @novo_status VARCHAR(30) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        DECLARE @cep_limpo CHAR(8) = CASE WHEN @novo_cep IS NULL THEN NULL ELSE REPLACE(REPLACE(@novo_cep, '-', ''), ' ', '') END;
        DECLARE @novo_frete DECIMAL(10, 2) = NULL;

        IF @cep_limpo IS NOT NULL
        BEGIN
            SELECT TOP 1 @novo_frete = valor_frete
            FROM cep_entrega
            WHERE @cep_limpo BETWEEN cep_inicio AND cep_fim;

            IF @novo_frete IS NULL
                THROW 50003, 'Novo CEP fora da área de entrega.', 1;
        END

        UPDATE pedidos
        SET
            cep_destino = ISNULL(@cep_limpo, cep_destino),
            endereco_entrega = ISNULL(@novo_endereco, endereco_entrega),
            valor_frete = ISNULL(@novo_frete, valor_frete),
            status = ISNULL(@novo_status, status),
            atualizado_em = SYSUTCDATETIME()
        WHERE id = @pedido_id;

        IF @@ROWCOUNT = 0
            THROW 50009, 'Pedido não encontrado para atualização.', 1;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE sp_AtualizarQuantidadeItem
    @item_id INT,
    @quantidade INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @quantidade <= 0
    BEGIN
        DELETE FROM itens_pedido WHERE id = @item_id;
        RETURN;
    END

    UPDATE itens_pedido
    SET quantidade = @quantidade
    WHERE id = @item_id;
END;
GO

CREATE OR ALTER PROCEDURE sp_RemoverItemPedido
    @item_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM itens_pedido WHERE id = @item_id;
END;
GO

CREATE OR ALTER PROCEDURE sp_ExcluirPedido
    @pedido_id INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM pedidos WHERE id = @pedido_id;
END;
GO