const { createApp, ref, computed, watch } = Vue;

const STORAGE_KEY = 'mnk_pedido_rascunho_v1';

createApp({
  setup() {
    const anoAtual = new Date().getFullYear();

    const faixasCep = [
      { inicio: '08970000', fim: '08979999', regiao: 'Centro / Próximo', valor: 6.00 },
      { inicio: '08700000', fim: '08799999', regiao: 'Região Intermediária', valor: 10.00 },
      { inicio: '08800000', fim: '08899999', regiao: 'Região Estendida', valor: 15.00 }
    ];

    const sabores = ref([
      { id: 1, nome: 'Calabresa', broto: 32.00, media: 44.00, grande: 56.00 },
      { id: 2, nome: 'Mussarela', broto: 30.00, media: 42.00, grande: 52.00 },
      { id: 3, nome: 'Frango com Catupiry', broto: 35.00, media: 48.00, grande: 62.00 },
      { id: 4, nome: 'Portuguesa', broto: 36.00, media: 50.00, grande: 64.00 }
    ]);

    const bordas = [
      { nome: 'Sem borda', adicional: 0.00 },
      { nome: 'Catupiry', adicional: 8.00 },
      { nome: 'Cheddar', adicional: 8.00 }
    ];

    const bebidas = ref([
      { id: 1, nome: 'Coca-Cola Lata', categoria: 'REFRIGERANTE_LATA', volume: '350ml', preco: 6.50 },
      { id: 2, nome: 'Guaraná Antarctica Lata', categoria: 'REFRIGERANTE_LATA', volume: '350ml', preco: 6.00 },
      { id: 3, nome: 'Coca-Cola Garrafa', categoria: 'REFRIGERANTE_2L', volume: '2L', preco: 14.00 },
      { id: 4, nome: 'Guaraná Antarctica Garrafa', categoria: 'REFRIGERANTE_2L', volume: '2L', preco: 12.00 },
      { id: 5, nome: 'Heineken Long Neck', categoria: 'CERVEJA', volume: '330ml', preco: 11.00 },
      { id: 6, nome: 'Brahma Duplo Malte Lata', categoria: 'CERVEJA', volume: '350ml', preco: 5.50 }
    ]);

    const categoriasBebida = [
      { valor: 'TODAS', label: 'Todas' },
      { valor: 'REFRIGERANTE_LATA', label: 'Refri Lata' },
      { valor: 'REFRIGERANTE_2L', label: 'Refri 2L' },
      { valor: 'CERVEJA', label: 'Cervejas' }
    ];
    const filtroCategoria = ref('TODAS');

    const bebidasFiltradas = computed(() => {
      if (filtroCategoria.value === 'TODAS') return bebidas.value;
      return bebidas.value.filter(b => b.categoria === filtroCategoria.value);
    });

    const salvo = (() => {
      try {
        return JSON.parse(localStorage.getItem(STORAGE_KEY) || 'null');
      } catch {
        return null;
      }
    })();

    const cliente = ref(salvo?.cliente || { nome: '', email: '', telefone: '' });
    const clienteLogado = ref(Boolean(salvo?.clienteLogado));

    const novaPizza = ref({
      tamanho: 'GRANDE',
      sabor1Id: 1,
      sabor2Id: null,
      borda: 'Sem borda'
    });
    const editandoItemId = ref(null);

    const itensPedido = ref(Array.isArray(salvo?.itensPedido) ? salvo.itensPedido : []);
    let proximoId = itensPedido.value.reduce((max, i) => Math.max(max, i.id || 0), 0) + 1;

    const entrega = ref(
      salvo?.entrega || {
        cep: '',
        endereco: '',
        regiao: '',
        valorFrete: 0,
        freteValido: false
      }
    );
    const mensagemFrete = ref('');
    const mensagemPedido = ref('');

    watch(
      [cliente, clienteLogado, itensPedido, entrega],
      () => {
        try {
          localStorage.setItem(
            STORAGE_KEY,
            JSON.stringify({
              cliente: cliente.value,
              clienteLogado: clienteLogado.value,
              itensPedido: itensPedido.value,
              entrega: entrega.value
            })
          );
        } catch {
          // Ignora falha de armazenamento em modo privado
        }
      },
      { deep: true }
    );

    function precoSabor(sabor, tamanho) {
      if (tamanho === 'BROTO') return sabor.broto;
      if (tamanho === 'MEDIA') return sabor.media;
      return sabor.grande;
    }

    function adicionalBorda(nomeBorda) {
      const encontrada = bordas.find(b => b.nome === nomeBorda);
      return encontrada ? encontrada.adicional : 0;
    }

    function labelCategoria(categoria) {
      if (categoria === 'REFRIGERANTE_LATA') return 'Refri Lata';
      if (categoria === 'REFRIGERANTE_2L') return 'Refri 2L';
      return 'Cerveja';
    }

    const precoPizzaAtual = computed(() => {
      const s1 = sabores.value.find(s => s.id === novaPizza.value.sabor1Id);
      const s2 = novaPizza.value.sabor2Id
        ? sabores.value.find(s => s.id === novaPizza.value.sabor2Id)
        : null;

      const p1 = s1 ? precoSabor(s1, novaPizza.value.tamanho) : 0;
      const p2 = s2 ? precoSabor(s2, novaPizza.value.tamanho) : 0;
      return Math.max(p1, p2) + adicionalBorda(novaPizza.value.borda);
    });

    const totalItens = computed(() =>
      itensPedido.value.reduce((acc, item) => acc + item.quantidade, 0)
    );

    const subtotalItens = computed(() =>
      itensPedido.value.reduce((acc, item) => acc + item.quantidade * item.precoUnitario, 0)
    );

    const totalGeral = computed(() => subtotalItens.value + entrega.value.valorFrete);

    function salvarCliente() {
      clienteLogado.value = true;
    }

    function adicionarPizza() {
      const s1 = sabores.value.find(s => s.id === novaPizza.value.sabor1Id);
      const s2 = novaPizza.value.sabor2Id
        ? sabores.value.find(s => s.id === novaPizza.value.sabor2Id)
        : null;

      const titulo = s2
        ? `Pizza ${novaPizza.value.tamanho} (${s1.nome} / ${s2.nome})`
        : `Pizza ${novaPizza.value.tamanho} (${s1.nome})`;

      const valorBorda = adicionalBorda(novaPizza.value.borda);
      const detalhes =
        valorBorda > 0
          ? `Borda: ${novaPizza.value.borda} (+ R$ ${valorBorda.toFixed(2)})`
          : `Borda: ${novaPizza.value.borda}`;
      const precoUnitario = precoPizzaAtual.value;

      if (editandoItemId.value) {
        const alvo = itensPedido.value.find(i => i.id === editandoItemId.value);
        if (alvo) {
          alvo.titulo = titulo;
          alvo.detalhes = detalhes;
          alvo.precoUnitario = precoUnitario;
          alvo.config = { ...novaPizza.value };
        }
        editandoItemId.value = null;
      } else {
        itensPedido.value.push({
          id: proximoId++,
          tipo: 'PIZZA',
          titulo,
          detalhes,
          quantidade: 1,
          precoUnitario,
          config: { ...novaPizza.value }
        });
      }

      mensagemPedido.value = '';
    }

    function editarPizza(item) {
      novaPizza.value = { ...item.config };
      editandoItemId.value = item.id;
      document.getElementById('montar').scrollIntoView({ behavior: 'smooth' });
    }

    function cancelarEdicao() {
      editandoItemId.value = null;
      novaPizza.value = { tamanho: 'GRANDE', sabor1Id: 1, sabor2Id: null, borda: 'Sem borda' };
    }

    function adicionarBebida(bebida) {
      const existente = itensPedido.value.find(
        i => i.tipo === 'BEBIDA' && i.bebidaId === bebida.id
      );

      if (existente) {
        existente.quantidade++;
      } else {
        itensPedido.value.push({
          id: proximoId++,
          tipo: 'BEBIDA',
          bebidaId: bebida.id,
          titulo: bebida.nome,
          detalhes: `${labelCategoria(bebida.categoria)} • ${bebida.volume}`,
          quantidade: 1,
          precoUnitario: bebida.preco
        });
      }
      mensagemPedido.value = '';
    }

    function alterarQuantidade(item, delta) {
      item.quantidade += delta;
      if (item.quantidade <= 0) {
        excluirItem(item.id);
      }
    }

    function excluirItem(id) {
      itensPedido.value = itensPedido.value.filter(i => i.id !== id);
    }

    function excluirPedido() {
      itensPedido.value = [];
      entrega.value = { cep: '', endereco: '', regiao: '', valorFrete: 0, freteValido: false };
      mensagemFrete.value = '';
      mensagemPedido.value = '';
      try {
        localStorage.removeItem(STORAGE_KEY);
      } catch {
        // Ignora
      }
    }

    function calcularFrete() {
      const cepLimpo = entrega.value.cep.replace(/\D/g, '').slice(0, 8);
      entrega.value.cep = cepLimpo;
      const faixa = faixasCep.find(f => cepLimpo >= f.inicio && cepLimpo <= f.fim);

      if (faixa) {
        entrega.value.regiao = faixa.regiao;
        entrega.value.valorFrete = faixa.valor;
        entrega.value.freteValido = true;
        mensagemFrete.value = `Entrega disponível para ${faixa.regiao}: R$ ${faixa.valor.toFixed(2)}`;
      } else {
        entrega.value.regiao = '';
        entrega.value.valorFrete = 0;
        entrega.value.freteValido = false;
        mensagemFrete.value = 'CEP fora da área de entrega cadastrada.';
      }
    }

    function finalizarPedido() {
      if (!clienteLogado.value) {
        mensagemPedido.value = 'Faça o cadastro na Área do Cliente antes de confirmar o pedido.';
        return;
      }
      if (!entrega.value.freteValido) {
        mensagemPedido.value = 'Calcule um CEP válido para finalizar o pedido.';
        return;
      }
      mensagemPedido.value = `Pedido confirmado para ${cliente.value.nome}! Total: R$ ${totalGeral.value.toFixed(2)} (Entrega em ${entrega.value.endereco || entrega.value.cep}).`;
    }

    return {
      anoAtual,
      sabores,
      bordas,
      bebidas,
      categoriasBebida,
      filtroCategoria,
      bebidasFiltradas,
      cliente,
      clienteLogado,
      novaPizza,
      editandoItemId,
      itensPedido,
      entrega,
      mensagemFrete,
      mensagemPedido,
      precoSabor,
      labelCategoria,
      precoPizzaAtual,
      totalItens,
      subtotalItens,
      totalGeral,
      salvarCliente,
      adicionarPizza,
      editarPizza,
      cancelarEdicao,
      adicionarBebida,
      alterarQuantidade,
      excluirItem,
      excluirPedido,
      calcularFrete,
      finalizarPedido
    };
  }
}).mount('#app');