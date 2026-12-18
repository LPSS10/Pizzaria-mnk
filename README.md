# Pizzaria MNK — Mogiana Bora Kaqui

Projeto de estudo e portfólio focado em **modelagem relacional, CRUD e regras de negócio em SQL Server (T-SQL)** integradas a uma interface web interativa para montagem de pedidos, cálculo de frete por CEP e gestão de itens[cite: 1, 2, 3, 4, 5, 6, 7, 8].

## Destaques Técnicos (SQL Server & Banco de Dados)

* **Modelagem relacional normalizada:** tabelas para `clientes`, `cep_entrega`, `sabores_pizza`, `bordas_recheadas`, `produtos`, `pedidos` e `itens_pedido`, com chaves estrangeiras e `ON DELETE CASCADE` na exclusão de pedidos[cite: 1, 2].
* **Integridade de dados via constraints:** regras de domínio (`CHECK`) para validar `status`, `tipo_item`, `tamanho`, `categoria`, faixas de CEP e valores não negativos/positivos.
* **Índices e visualização analítica:** índice composto em `cep_entrega`, índices de consulta em `pedidos` e `itens_pedido`, além da `VIEW vw_resumo_pedidos` para consolidação de subtotal, frete e total geral.
* **Encapsulamento com Stored Procedures:** `sp_CriarPedido` (com parâmetro `OUTPUT` e cálculo automático de frete por faixa de CEP), `sp_AdicionarItemPedido` (regra de pizza meio a meio pelo maior sabor + borda), `sp_ConsultarPedido`, `sp_AtualizarPedido` (com recálculo de frete), `sp_AtualizarQuantidadeItem`, `sp_RemoverItemPedido` e `sp_ExcluirPedido`[cite: 4, 5].
* **Tratamento de falhas e transações:** uso de `SET NOCOUNT ON`, `SET XACT_ABORT ON`, `TRY/CATCH` e `THROW` com códigos de erro customizados.
* **Consultas e filtros:** buscas por categoria de bebida, status de pedido, intervalos de CEP e agregações com `JOIN` e `GROUP BY`[cite: 1, 3, 4].

## Stack Utilizada

| Camada | Tecnologias | Papel no Projeto |
| :--- | :--- | :--- |
| **Banco de Dados** | Microsoft SQL Server, T-SQL | Schema, constraints, índices, `VIEW`, `SEED`, CRUD e Stored Procedures[cite: 1, 2, 3, 4, 5] |
| **Frontend** | HTML5, CSS3, JavaScript (ES6+), Vue 3 (CDN) | Cadastro de cliente, montador meio a meio, filtro de bebidas e cálculo de frete[cite: 6, 7, 8] |
| **Persistência Local** | Web Storage API (`localStorage`) | Manutenção do rascunho de pedido e dados do cliente no navegador[cite: 6, 7] |
| **Ambiente / Ferramentas** | VS Code (extensão SQL Server / Live Server) | Edição, execução de scripts `.sql` e visualização local |

> **Transparência arquitetural:** nesta etapa do projeto, não há camada de API/backend conectando o navegador diretamente ao SQL Server; o T-SQL e o Vue 3 compartilham as mesmas regras de negócio (frete por CEP, meio a meio pelo maior valor, bordas e bebidas) para demonstração local[cite: 2, 4, 6, 7]. A coluna `senha_hash` está prevista no schema para evolução futura com autenticação e *hash* seguro[cite: 1].

## Estrutura de Pastas

```text
pizzaria-mnk/
├── README.md
├── pizzaria-crud-sql/
│   ├── 01_schema.sql
│   ├── 02_seed.sql
│   ├── 03_crud_pedidos.sql
│   ├── 04_procedures.sql
│   └── 05_testes_procedures.sql
└── Frontend/
    ├── index.html
    ├── style.css
    └── app.js
```

## Como Executar no VS Code

1. **Banco de Dados (SQL Server):** conecte sua instância pela extensão do SQL Server no VS Code e execute os scripts na ordem:
   * `pizzaria-crud-sql/01_schema.sql`[cite: 1]
   * `pizzaria-crud-sql/02_seed.sql`[cite: 2]
   * `pizzaria-crud-sql/04_procedures.sql`[cite: 4]
   * `pizzaria-crud-sql/03_crud_pedidos.sql`[cite: 3]
   * `pizzaria-crud-sql/05_testes_procedures.sql`[cite: 5]
2. **Interface Web:** abra `Frontend/index.html` com o **Live Server** (ou servidor estático equivalente)[cite: 7].

## Próximos Passos Planejados

* Implementar uma API REST (ex.: Node.js/Express, Python/FastAPI ou .NET) consumindo as *stored procedures* do `PizzariaMNK`[cite: 1, 4].
* Substituir dados estáticos do `app.js` por endpoints dinâmicos de cardápio, bordas e faixas de CEP[cite: 2, 6, 7].
* Adicionar autenticação com *hash* de senha e painel operacional para atualização de `status` dos pedidos[cite: 1, 4].