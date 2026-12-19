# Ascensão Celestial • Mundo dos Cultivadores • 0.7.0-dev

O instalador Jade Teste usa o identificador br.celestial.mirante.jade.teste. O Android guarda o personagem local e a identificação online desta edição separadamente. O canal principal continua na 0.6.0. Não apague os dados de nenhum dos dois aplicativos para tentar transferir progresso.

Em Multiplayer, toque em Online e Conectar. O cliente preenche o endereço público do Railway. Se a instância estiver dormindo, a conexão pode demorar. O perfil online é vinculado ao aplicativo nesse aparelho e ainda não possui recuperação em outro aparelho. Não compartilhe informações pessoais no chat. Use o personagem online para testes.

O botão superior esquerdo da praça alterna entre a praça e cinco regiões. O mapa permite selecionar outros jogadores. As equipes de dois ou três disputam duelos em paralelo, com o placar agregado. No mercado, o servidor reserva o minério, transfere três pedras ao vendedor e desconta quatro do comprador. A diferença é a taxa.

## Projeto Godot 4.8

A pasta jogo contém o projeto de desenvolvimento para o instalador Jade. O arquivo project.godot identifica o instalador 0.5.1. O APK isolado de teste usa outra identificação e ignora o canal automático. O servidor tem projeto mínimo próprio em servidor-jade. Não há credenciais nem chaves de assinatura no projeto.

Na pasta jogo, execute godot --headless --editor --import antes dos testes. Testes em modo gráfico usam godot --fixed-fps 30 -- six, seven ou touch, um por vez. Os testes de protocolo usam python tests/persistence.py com Python, websockets e godot disponíveis. Use perfis de teste separados.

## Limites da prévia

Os dados do servidor ficam no volume Railway. A cota gratuita pode suspender o serviço. O modo online ainda não tem recuperação de conta, moderação completa, leilões gerais, caçadas ou PvP livre. A movimentação nas regiões ocorre por passos. Os encontros com seis chefes solo ainda usam arenas e modelos compartilhados. A revisão final de arte, animações, desempenho e testes em Android físico continua pendente.
