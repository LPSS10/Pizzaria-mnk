# Pizzaria MNK — Mogiana Bora Kaqui

[![Demonstração Online](https://img.shields.io/badge/🌐_Acessar_Demonstração_Online-FF6B00?style=for-the-badge)](https://lpss10.github.io/Pizzaria-mnk/Frontend/)

Projeto de estudo e portfólio focado em **modelagem relacional, CRUD e regras de negócio em SQL Server (T-SQL)** integradas a uma interface web interativa para montagem de pedidos, cálculo de frete por CEP e gestão de itens.

---

## Demonstração do Sistema

> Clique no botão acima ou acesse diretamente: **[https://lpss10.github.io/Pizzaria-mnk/Frontend/](https://lpss10.github.io/Pizzaria-mnk/Frontend/)**

| Tela Inicial & Cadastro | Montador de Pizza Meio a Meio |
| :---: | :---: |
| ![Demonstração 1](assets/demo1.png) | ![Demonstração 2](assets/demo2.png) |

| Catálogo e Filtro de Bebidas | Carrinho, Frete por CEP e Resumo |
| :---: | :---: |
| ![Demonstração 3](assets/demo3.png) | ![Demonstração 4](assets/demo4.png) |

---

## Destaques Técnicos (SQL Server & Banco de Dados)

* **Modelagem relacional normalizada:** tabelas para `clientes`, `cep_entrega`, `sabores_pizza`, `bordas_recheadas`, `produtos`, `pedidos` e `itens_pedido`, com chaves estrangeiras e `ON DELETE CASCADE` na exclusão de pedidos.
* **Integridade de dados via constraints:** regras de domínio (`CHECK`) para validar `status`, `tipo_item`, `tamanho`, `categoria`, faixas de CEP e valores não negativos/positivos.
* **Índices e visualização analítica:** índice composto em `cep_entrega`, índices de consulta em `pedidos` e `itens_pedido`, além da `VIEW vw_resumo_pedidos` para consolidação de subtotal, frete e total geral.
* **Encapsulamento com Stored Procedures:**
  * `sp_CriarPedido` — com parâmetro `OUTPUT` e cálculo automático de frete por faixa de CEP
  * `sp_AdicionarItemPedido` — regra de pizza meio a meio pelo maior sabor + adicional de borda
  * `sp_ConsultarPedido` — retorno detalhado do pedido e seus itens
  * `sp_AtualizarPedido` — atualização de endereço/CEP com recálculo de frete
  * `sp_AtualizarQuantidadeItem` e `sp_RemoverItemPedido` — gestão de itens
  * `sp_ExcluirPedido` — remoção em cascata
* **Tratamento de falhas e transações:** uso de `SET NOCOUNT ON`, `SET XACT_ABORT ON`, `TRY/CATCH` e `THROW` com códigos de erro customizados.
* **Consultas e filtros:** buscas por categoria de bebida, status de pedido, intervalos de CEP e agregações com `JOIN` e `GROUP BY`.

---

## Stack Utilizada

| Camada | Tecnologias | Papel no Projeto |
| :--- | :--- | :--- |
| **Banco de Dados** | Microsoft SQL Server, T-SQL | Schema, constraints, índices, `VIEW`, `SEED`, CRUD e Stored Procedures |
| **Frontend** | HTML5, CSS3, JavaScript (ES6+), Vue 3 (CDN) | Cadastro de cliente, montador meio a meio, filtro de bebidas e cálculo de frete |
| **Persistência Local** | Web Storage API (`localStorage`) | Manutenção do rascunho de pedido e dados do cliente no navegador |
| **Hospedagem** | GitHub Pages | Publicação gratuita da interface estática |
| **Ambiente / Ferramentas** | VS Code (extensão SQL Server / Live Server) | Edição, execução de scripts `.sql` e visualização local |

> **Transparência arquitetural:** nesta etapa do projeto, não há camada de API/backend conectando o navegador diretamente ao SQL Server; o T-SQL e o Vue 3 compartilham as mesmas regras de negócio (frete por CEP, meio a meio pelo maior valor, bordas e bebidas) para demonstração online. A coluna `senha_hash` já está prevista no schema para evolução futura com autenticação e *hash* seguro.

---

## Estrutura de Pastas

```text
Pizzaria-mnk/
├── README.md
├── .gitignore
├── assets/
│   ├── demo1.png
│   ├── demo2.png
│   ├── demo3.png
│   └── demo4.png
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

---

## Como Executar Localmente no VS Code

1. **Banco de Dados (SQL Server):** conecte sua instância pela extensão do SQL Server no VS Code e execute os scripts na ordem:
   * `pizzaria-crud-sql/01_schema.sql`
   * `pizzaria-crud-sql/02_seed.sql`
   * `pizzaria-crud-sql/04_procedures.sql`
   * `pizzaria-crud-sql/03_crud_pedidos.sql`
   * `pizzaria-crud-sql/05_testes_procedures.sql`
2. **Interface Web:** abra `Frontend/index.html` com o **Live Server** (ou servidor estático equivalente).

---

## Próximos Passos Planejados

* Implementar uma API REST (ex.: Node.js/Express, Python/FastAPI ou .NET) consumindo as *stored procedures* do `PizzariaMNK`.
* Substituir dados estáticos do `app.js` por endpoints dinâmicos de cardápio, bordas e faixas de CEP.
* Adicionar autenticação com *hash* de senha e painel operacional para atualização de `status` dos pedidos.