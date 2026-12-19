# Ascensão Celestial Jade • Alfa Android

## Mundo dos Cultivadores • 0.7.0

- **Online** — Entre em Multiplayer → Online → Conectar. O perfil online começa com uma raiz própria. Na primeira conexão, aguarde o servidor gratuito acordar. A disponibilidade depende da cota de hospedagem.
- **Recuperação** — No servidor Jade, toque duas vezes em Gerar chave de recuperação privada. Guarde a chave em um gerenciador de senhas. Quem tiver a chave poderá acessar o personagem. Gerar outra invalida a anterior. Para recuperar, desconecte o aparelho anterior, copie a chave e toque duas vezes em Recuperar com chave copiada. O código de salvamento offline tem outra finalidade.
- **Praça** — Toque no nome da região para viajar. Use o mapa para selecionar jogadores. Há chat por região, seita, grupo e mensagens privadas. Não envie informações pessoais.
- **PvP** — Ambos precisam ativar o PvP para lutar na mesma região. Jogadores com karma negativo são procurados. Vencer um procurado rende três pedras. As equipes 2×2 e 3×3 disputam duelos paralelos com placar agregado. Acesse pelo painel Personagem, junto ao pódio.
- **Mercado** — A venda direta de minério custa quatro pedras, das quais três vão ao vendedor. O leilão de cinco minérios dura 60 segundos a partir do primeiro lance. O lance superado é devolvido.
- **Offline** — Acesse Dao, forja e masmorras na tela inicial. Escolha um dos 13 Daos para estudar nas lutas, refine equipamentos em dez espaços e enfrente seis guardiões. As masmorras desta alfa são encontros individuais em arena. As regiões online usam deslocamento por passos e compartilham recursos visuais. O jogo ainda não possui todas as áreas e modalidades planejadas para o mundo aberto.

O aplicativo Jade Teste é independente. Seu salvamento local não migra automaticamente para o Jade principal. Não desinstale nenhum aplicativo que contenha um personagem que você deseja manter.

## Desenvolvimento

O projeto Godot 4.8 em jogo mantém a versão de base do APK 0.5.1. A edição de conteúdo é 0.7.0, build 700. O pacote assinado está em distribuicao/jade. Para evitar o canal de produção no editor, use o argumento de usuário dev. Os arquivos do Blender estão na pasta atelier.

Use perfis de testes isolados. Execute godot --headless --editor --import antes dos testes. A suíte gráfica usa godot --fixed-fps 30 -- seven, six ou touch. O teste tests/persistence.py exige Godot no PATH, Python e websockets. Ele executa um serviço descartável em loopback. As credenciais e chaves privadas não estão incluídas.
