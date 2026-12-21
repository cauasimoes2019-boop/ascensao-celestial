# Era da Ascensão · Parte G

**Multiplayer online** · 0.13.0-G · build interna 1307

![Encontro de quatro clientes na Praça das Lanternas](previas/pracaG.jpg)

## Primeira sessão com amigos

1. Encontrem-se na Praça das Lanternas. Toque em **Social → Por perto** e selecione um cultivador. Confira a arma, o nível, as técnicas equipadas, os vínculos com escolas e organizações e o karma.
2. Use **Convidar**. A outra pessoa terá 30 segundos para aceitar pelo botão **Convite!**. A amizade é uma solicitação separada e também exige aceite.
3. Escolham a mesma região no mapa. Em **Grupo**, confira a localização e os pontos de vida dos aliados. Na aba **Vínculos**, você pode convidar um amigo conectado mesmo em outra região.
4. Entrem na mesma masmorra ou arena de chefe. Os adversários são compartilhados entre os jogadores presentes naquela instância. Cada integrante que participar da vitória junto com outro membro do grupo recebe uma essência adicional. O servidor verifica participação recente na luta.
5. Para conversar, selecione **Chat** e alterne entre os canais global, regional, de seita, de grupo e privado. Para conversa privada, selecione a pessoa antes de abrir o chat.

![Ficha de um jogador selecionado](previas/redeG.jpg)

O grupo comporta quatro integrantes e dura a sessão. As amizades e a mentoria ficam salvas. Os favoritos antigos continuam no personagem e não viram amizades recíprocas sem autorização.

## Mestre e discípulo

Escolha um cultivador com pelo menos nove níveis a menos e use **Ser mestre**. Cada mestre pode acompanhar até três discípulos. Cada discípulo só pode ter um mestre. Depois do aceite, aproxime-se a cinco passos ou menos e toque em **Ensinar**. Uma aula dá um ponto de sabedoria ao mestre e duas essências ao discípulo. Ambos têm intervalo de 15 minutos. Vínculos podem ser encerrados mesmo se a outra pessoa estiver ausente.

## Combate, proteção e karma

![Grupo com pontos de vida e botão de proteção](previas/grupoG.jpg)

| Situação | Regra |
| --- | --- |
| Duelo amistoso | Exige convite aceito. Não altera karma. |
| Zona segura | Praça, interiores, áreas de chegada, entorno da vila e regiões sem PvP aberto ou guerra ativa. |
| Fronteira aberta | Abismo, Deserto e Pico, fora das áreas seguras. Exige nível 9 ou superior e PvP ativo de ambos. |
| Território em disputa | A opção de PvP também fica disponível durante a janela de guerra, mantendo proteção de iniciantes e zonas seguras. |
| Ataque | Até quatro passos. Não pode atacar o próprio grupo. O confronto usa a arena individual existente e o servidor calcula o resultado. |
| Proteção | Em **Grupo → Proteger**, um aliado com PvP ativo e karma não negativo pode assumir a defesa de um colega inocente por 30 segundos. Fique próximo do colega e do agressor. |
| Procurados | Agredir um inocente pode tornar o jogador procurado. Derrotar um procurado limpa seu karma negativo e suspende o PvP aberto dele por cinco minutos. A custódia é uma restrição temporária, sem cela física. |
| Recompensa | Uma defesa bem-sucedida ou a captura de um procurado pode render três pedras e um ponto de karma, com intervalo de 15 minutos. |

A aba **Ranking** mostra até oito jogadores por nível e vitórias ou os oito menores karmas negativos. A classificação da arena competitiva permanece separada.

![Ranking de cultivo](previas/rankingG.jpg)

## Seitas e territórios

Abra **Social → Terras** para ver o domínio dos oito territórios. **Guerra e clã** leva à gestão da organização da Parte F. As disputas continuam seguindo o aviso de 24 horas e a janela de uma hora. O painel exibe os dois lados, o placar e o tempo até o início. O chat de seita prioriza a organização do jogador.

![Painel territorial](previas/terrasG.jpg)

## Sincronização e recuperação

- O servidor calcula movimento, alcance, recargas, dano, vínculos, recompensas e limites do grupo. Os convites expiram e seu identificador só pode ser aceito uma vez.
- A build 1307 recebe até 16 personagens por atualização, contando o próprio jogador. A seleção prioriza aliados e proximidade dentro de 24 unidades na mesma região e interior. O servidor local aceita até 32 conexões simultâneas.
- Após perda de conexão no mundo, o cliente tenta retornar até cinco vezes. O mesmo processo do servidor reserva por 50 segundos a posição, o local, a vida, recargas e o grupo, sujeito a vaga. Uma reinicialização perde esse estado transitório. Partidas em arena não têm retomada automática.
- **Histórico** guarda até 16 registros recentes de variações de saldo, minérios, vitórias, karma, reservas e ações sociais. Não é um extrato integral de todos os itens.
- O servidor mantém o arquivo principal de personagens e 24 posições rotativas de cópia em `user://snapshots`. Após gravações, há uma verificação de cópia a cada 15 minutos. A cópia adicional em `JADE_BACKUP_DIR` usa 24 posições por hora. O caminho precisa ser absoluto, privado, gravável e montado em armazenamento independente para proteger contra perda do volume principal. Sem essa configuração, só há cópia local. Os arquivos contêm dados privados e não devem entrar no GitHub.
- Para restaurar, pare o servidor, preserve o arquivo atual e teste o snapshot em ambiente isolado. Com o servidor parado, coloque a cópia validada em `user://heroes.cfg`. Ela inclui perfis, ordens e reservas. Os arquivos independentes de pontuação da arena e de guerra não fazem parte dessa cópia.

## Testes e limites

Execute `bash tests/checkG.sh /caminho/0.12 /caminho/parteF` em desenvolvimento, com Godot 4.8, Python e websockets. Os testes usam contas temporárias e portas locais. O teste de restauração prepara três personagens de níveis adequados, testa mentoria e interceptação PvP, reinicia o processo e carrega a cópia adicional em outro diretório de dados.

Na rodada final de carga local, 32 clientes enviaram movimento por aproximadamente cinco segundos. Cada cliente recebeu 79 quadros de mundo. Isso não mede latência móvel, sessões longas ou capacidade do servidor público. As imagens vieram do cliente Godot com três outros clientes locais de teste. O pacote Content foi exportado e iniciado no computador.

O canal público permanece na 0.12.0. O destino externo de produção não foi configurado nesta etapa. A validação em aparelho Android e a integração pública ficam para a Parte H.
