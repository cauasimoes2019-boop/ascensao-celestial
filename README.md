# Ascensão Celestial · Mundo dos Cultivadores

RPG de cultivação e artes marciais em português para Android ARM64. Alfa de testes com controle por toque.

**[Baixar APK oficial — Jade Nova 0.8.0 (Android ARM64)](https://github.com/cauasimoes2019-boop/ascensao-celestial/releases/download/v0.8.0/Ascensao-Celestial-Jade-Nova-0.8.0.apk)** · [Release e código-fonte](https://github.com/cauasimoes2019-boop/ascensao-celestial/releases/tag/v0.8.0)

## Jade Nova • 0.8.0

Instalação separada com nova assinatura e canal de conteúdo `jade2`. O servidor 0.8 está em produção; a migração e recuperação foram validadas com personagens de teste. O backup pré-migração foi verificado no volume do servidor. A instalação e os controles em Android físico ainda exigem validação.

**Não desinstale a edição anterior.** No jogo antigo, gere e guarde a chave privada de recuperação online; para o personagem offline, copie o código em **Arquivo**. Abra Jade Nova, recupere o personagem e confira seu progresso antes de apagar dados. Em versões seguintes, use **Atualizações → Baixar → Fechar jogo**. Atualizações nativas podem exigir um APK.

[Edição Jade 0.5.1 (legado)](https://github.com/cauasimoes2019-boop/ascensao-celestial/releases/tag/v0.5.1). A edição antiga continua no canal `jade`.

## Mundo dos Cultivadores • 0.7.0

- **Online** — Entre em Multiplayer → Online → Conectar. O perfil online começa com uma raiz própria. Na primeira conexão, aguarde o servidor gratuito acordar. A disponibilidade depende da cota de hospedagem.
- **Recuperação** — No servidor Jade, toque duas vezes em Gerar chave de recuperação privada. Guarde a chave em um gerenciador de senhas. Quem tiver a chave poderá acessar o personagem. Gerar outra invalida a anterior. Para recuperar, desconecte o aparelho anterior, copie a chave e toque duas vezes em Recuperar com chave copiada. O código de salvamento offline tem outra finalidade.
- **Praça** — Toque no nome da região para viajar. Use o mapa para selecionar jogadores. Há chat por região, seita, grupo e mensagens privadas. Não envie informações pessoais.
- **PvP** — Ambos precisam ativar o PvP para lutar na mesma região. Jogadores com karma negativo são procurados. Vencer um procurado rende três pedras. As equipes 2×2 e 3×3 disputam duelos paralelos com placar agregado. Acesse pelo painel Personagem, junto ao pódio.
- **Mercado** — A venda direta de minério custa quatro pedras, das quais três vão ao vendedor. O leilão de cinco minérios dura 60 segundos a partir do primeiro lance. O lance superado é devolvido.
- **Offline** — Acesse Dao, forja e masmorras na tela inicial. Escolha um dos 13 Daos para estudar nas lutas, refine equipamentos em dez espaços e enfrente seis guardiões. As masmorras desta alfa são encontros individuais em arena. As regiões online usam deslocamento por passos e compartilham recursos visuais. O jogo ainda não possui todas as áreas e modalidades planejadas para o mundo aberto.

O aplicativo Jade Teste é independente. Seu salvamento local não migra automaticamente para o Jade principal. Não desinstale nenhum aplicativo que contenha um personagem que você deseja manter.

## Despertar das Seitas

Na tela inicial, toque em **Despertar das Seitas**. Se já joga no canal Jade, atualize pelo menu do jogo. O salvamento é migrado na primeira abertura.

- **Ordem** reúne promoções, missões e reputação. A antiga Garça corresponde ao Palácio da Espada Celestial, a Forja ao Vale dos Mil Elixires e a Lua ao Templo do Corpo Imortal. Você também pode seguir independente.
- **Pessoas** permite oferecer ervas, buscar mentoria e desafiar seis rivais. Shen organiza um torneio individual com intervalo de dez minutos após a vitória.
- **Biblioteca** oferece 30 técnicas, 15 manuais, 10 movimentos e cinco artes proibidas. Selecione o espaço e equipe a técnica. A suprema consome 15 de vida. Os bônus novos valem para o modo solo.
- **Alquimia** usa ervas e calor. Explore para obter novas receitas. O antídoto limpa a toxicidade.
- **Bestiário** mostra o habitat das 12 espécies. Leve três ervas até a região indicada. Alimente o companheiro para fortalecer seu ataque.
- **Comércio** inclui talismãs, leilão contra Yan e troca de jade. Os personagens e o comércio são locais.
- **Arquivo** permite restaurar uma cópia local ou copiar um código para uma nota privada. Importe apenas seu próprio código. A desinstalação apaga a cópia local.

O conteúdo foi testado no Godot com os recursos do APK Jade, servidor de atualização local e clientes de rede locais. A instalação em Android físico desta versão ainda precisa ser confirmada.

## Descubra sua raiz

Abra **Cultivar → Tocar a pedra**. O personagem já nasceu com a raiz. A pedra revela o resultado e a primeira técnica. Você continua livre para escolher a arma. Quem estava em retiro pode encerrar e absorver o Qi antes da cerimônia.

![Revelação de uma raiz tripla com fogo, terra e metal](Raizes.png)

A versão 0.5.0 converte os 24 estágios anteriores em 90 camadas pela posição proporcional. A barra de Qi mantém a fração preenchida com arredondamento ao ponto mais próximo. A raiz fica no mesmo salvamento local que guarda a aparência, armas e inventário. Apagar os dados ou desinstalar elimina o personagem. Não há recuperação por conta.

| Raiz | Chance | Absorção inicial |
| --- | ---: | ---: |
| Quíntupla | 35% | ×0,80 |
| Quádrupla | 28% | ×0,90 |
| Tripla | 20% | ×1,00 |
| Dupla | 12% | ×1,15 |
| Pura | 4% | ×1,35 |
| Mutante | 0,9% | ×1,45 |
| Celestial | 0,1% | ×1,60 |

**Técnicas → Ver fusões** mostra as combinações possíveis. Água e vento formam gelo. Fogo e terra formam magma. Fogo e vento formam trovão. Madeira e água formam vida. Metal e fogo formam chama metálica. Água, terra, madeira, metal e fogo permitem o caos primordial. Raízes mutantes e celestiais já recebem uma fusão. As demais precisam reunir as afinidades, alcançar Fluxo de Qi, desenvolver Alma 2 e gastar 15 pedras.

## Como cultivar sem lutar

1. Em **Meditar e circular Qi**, a energia entra sozinha. Toque no arco dourado para acelerar. O **Retiro isolado** acumula Qi mesmo com o jogo fechado até encher o dantian ou completar oito horas. Ao voltar, toque em **Encerrar e absorver**.
2. Em **Atributos e treino**, a têmpera usa o ritmo do arco. Na compreensão, identifique a runa correspondente. Na purificação, remova a impureza vermelha. Na formação, toque nos números em ordem. Cada três acertos fortalecem o atributo e rendem pedras. **Treinar formas** aumenta a proficiência da arma.
3. Abra os canais em **Meridianos** com pedras ou compreensão. Escolha um dos seis manuais e equipe uma técnica. Ambos evoluem com práticas, circulação, passagens e retiros. O manual afeta a absorção de Qi e a técnica modifica o golpe especial em lutas solo.
4. Encha a barra, toque em **Avançar camada** e firme os selos. São dez reinos com nove camadas cada. Em **Preparar tribulação**, confira os valores exigidos ao final da nona camada. Três erros na mesma tribulação causam um ferimento de 45 segundos. Uma prática completa cura o ferimento. Você preserva o Qi.
5. A constituição é sorteada separadamente e desperta no terceiro reino ou antes com um fruto e Corpo 2. Após cada cinco coletas de ervas ou uma tribulação vencida, você recebe um fruto. Em **Raiz e linhagem**, use frutos para refinar a raiz ou reconstruir canais. A herança da seita exige o quarto reino e 30 de mérito. A partir do sexto reino, a exploração inclui voo sobre espada.

![Prática de formação na sala do santuário](Formacao.png)

## Exploração e combate

Em **Explorar**, use o controle esquerdo e aproxime-se dos pontos de coleta. O diário acompanha nove missões. A oficina permite preparar elixires, estudar o manual de Qi e fortalecer o talismã. Há seis regiões, três seitas e 12 espécies de companheiros. A escolha da seita é permanente após a confirmação.

Em **Aparência**, personalize o personagem e arraste para girá-lo. Em **Armas**, escolha entre espada, lança, punhos, sabre, cajado e adagas. A arena rende pedras e proficiência. Mantenha Atacar para encadear golpes. Defenda no momento do impacto e ataque em seguida. Em Ajustes, alterne entre câmera elevada e terceira pessoa.

## Multiplayer

Duelo Wi-Fi funciona com duas instalações atualizadas na mesma rede de confiança. Uma cria a sala e a outra digita o IPv4 indicado. Os bônus de evolução solo ficam fora dos duelos.

O servidor público experimental aceita partidas ranqueadas, salas privadas e chefe cooperativo. Os testes de rede incluíram dois clientes externos. O desempenho em dispositivos Android físicos continua em validação.

## Distribuição

Este repositório contém os arquivos de distribuição. Baixe o APK completo na release oficial. O jogo verifica a assinatura do manifesto e a integridade dos pacotes. O canal Jade Nova está em `jade2/`, separado do legado. Os hashes de distribuição estão em `SHA256SUMS`. Atualizações do motor ou do código nativo podem exigir outro APK.

Produzido com Godot Engine. [Licença e créditos](https://godotengine.org/license/). Fontes Cinzel e Outfit sob SIL Open Font License.
