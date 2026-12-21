# Era da Ascensão · Parte F

**Seitas, profissões e economia** · 0.13.0-F · build interna 1306

![Banca na Praça das Lanternas](previas/bancaF.jpg)

## Primeira volta pelo Pavilhão

Na Praça, toque em **Pavilhão**, acima de Mundo. O mesmo painel abre em **Ações → Seitas e ofícios**. Pouse e termine o retiro antes de agir.

1. Abra **Seitas → Lótus Eterno → Iniciar prova**. Vá à Floresta pelo mapa e derrote uma fera.
2. Volte ao Pavilhão na Floresta, selecione Lótus e marque **Rota à sede**. Ao chegar, use **Ingressar**. Também vale entrar no interior da sede.
3. Ganhe dois méritos para virar discípulo externo e mais dois para aprender a Bênção do Vento. Equipe a técnica no Arsenal. A aula libera a técnica antes do reino habitual e devolve quatro de energia ao usá-la.
4. Para financiar a jornada, colha ervas, fabrique elixires e consulte os preços locais. A feira aceita anúncios mesmo longe das bancas.

## Oito escolas

![Prova de admissão e rota](previas/seitasF.jpg)

| Escola | Região | Nível mínimo | Prova na região | Ensinamento |
| --- | --- | ---: | --- | --- |
| Lótus Eterno | Floresta | 0 | 1 vitória | Bênção do Vento |
| Espada Celestial | Montanhas | 3 | 1 vitória | Lança das Brasas |
| Ferreiros Celestiais | Cidade Imperial | 6 | 1 vitória | Martelo da Montanha |
| Vale das Sombras | Ruínas | 9 | 2 ao ar livre | Passo do Bosque |
| Abismo Escarlate | Abismo | 12 | 2 em masmorra ou chefe | Pacto do Aço |
| Trovão Divino | Planícies | 15 | 2 ao ar livre | Juízo da Geada |
| Dragão de Jade | Deserto | 18 | 3 em masmorra ou chefe | Lobo do Trovão |
| Palácio Glacial | Pico | 21 | 3 contra chefe | Égide do Vazio |

O ingresso requer fama não negativa. Depois do juramento, cada vitória na região concede um mérito ao ar livre e três no interior. As promoções custam 2, 4, 6 e assim por diante até 16. O servidor ordena por grau, mérito restante e nome. O primeiro vice-patriarca ocupa o título de patriarca. Consulte **Posições** para atualizar. A disputa é por mérito, sem duelo direto.

Sair zera o grau e o mérito e exige dois minutos antes da próxima prova. Trair requer grau interno, concede quatro essências e custa oito de fama e 30 minutos de espera. Técnicas aprendidas ficam registradas. A escola não substitui o clã anterior nem uma organização criada por jogadores. **Criar seita** leva à gestão existente de fundação, alianças, construções e territórios.

## Nove profissões

![Receitas, nível e recargas](previas/oficiosF.jpg)

Cada ofício sobe um nível a cada cinco trabalhos, até o nível 10. Os ganhos variam conforme a profissão.

| Ofício | Resultado |
| --- | --- |
| Alquimista | Elixir com chance de unidade extra |
| Ferreiro | Relíquia com autoria, raridade variável, ataque e vida. Uma gema regional disponível é consumida para aumentar a qualidade. |
| Mestre de formações | Selos que restauram Qi |
| Criador de talismãs | Bônus de dano por 60 segundos |
| Domador de feras | Vínculo para o companheiro ativo |
| Cultivador de ervas | Ervas comuns e chance de erva rara |
| Minerador | Minérios e chance de gema regional |
| Comerciante | Caravana com destino e pagamento definidos no envio |
| Caçador de recompensas | Contrato de caça regional com pagamento na loja |

Use o balcão de chegada ou uma vila ou cidade para despachar duas ervas e duas pedras. A carga leva 45 segundos. Vá à loja da região indicada e receba o pagamento em **Ofícios → Comerciante**. Os carros representam a partida e a chegada. O servidor guarda o prazo e o destino mesmo após desconexão. A rota intermediária não é uma escolta jogável.

![Saída da caravana](previas/caravanaF.jpg)

## Comércio

![Cotações regionais](previas/lojaF.jpg)

- **Loja local** compara nove mercadorias em dez regiões. Os preços mudam a cada cinco minutos por uma tabela regional rotativa. Não dependem do volume negociado. O servidor valida a proximidade e o ciclo antes de fechar a compra.
- **Feira** reserva um item ou o valor de uma encomenda. Uma contraproposta tem preço próprio e é visível apenas ao destinatário. Aceitar encerra as duas reservas e cobra 5% da venda, arredondados para cima. Se a oferta inicial desaparecer, cancele a resposta para recuperar a reserva.
- **Leilão** usa o lote compartilhado de cinco minérios. A rodada dura 60 segundos a partir do primeiro lance. Lances superados são devolvidos. Relíquias usam a feira específica, com venda pública ou por nome.
- **Limites iniciais para teste** de 60 trabalhos e 90 pedras por dia por personagem. As 90 pedras abrangem vendas às lojas e pagamentos de contratos e caravanas. Não limitam trocas entre jogadores. A virada usa meia-noite UTC.

## Verificação

Use Godot 4.8, Python e websockets. Dentro de desenvolvimento, execute `bash tests/checkF.sh /caminho/0.12 /caminho/parteE` com servidores locais e as portas de teste livres. Os testes usam perfis descartáveis. A sucessão usa dois candidatos preparados em uma cópia local. A feira usa três contas distintas e dois reinícios. A migração compara os campos anteriores, prova, profissão, arsenal e decisões.

As capturas mostram o cliente Godot conectado ao servidor local. O pacote Content foi exportado e iniciado no computador. Desempenho em Android, equilíbrio econômico em escala e publicação no atualizador ficam pendentes. O canal público permanece na 0.12.0.
