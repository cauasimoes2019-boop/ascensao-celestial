# Era da Ascensão · Parte B

Versão interna 0.13.0-B, sobre a Parte A. O jogo publicado permanece na 0.12.0.

## Primeira expedição

Na Praça das Lanternas, toque em **Expedições**, marque **Formação das Lanternas** e siga a seta dourada até o círculo turquesa ao sul. Ative o anel. Em **Expedições → Formações de viagem**, o destino fica disponível para o personagem. A viagem regional da 0.12 continua disponível no mapa.

Toque no minimapa para abrir o diário. Escolha **Vila das Lanternas**, siga a trilha e entre. Converse com o guia e com o mestre, depois abra o cofre ao norte. O botão no alto à esquerda volta à entrada. Há cinco segredos por região. Procure cristais nos arredores e ouça os moradores. O minimapa só registra um segredo depois da descoberta.

![Floresta em uma sessão local com servidor](previas/jogo.jpg)

## Exploração

Cada uma das dez regiões passou de 84 × 64 para 108 × 84 unidades de deslocamento. O retângulo de cada mapa cresceu 68,75% antes de descontar obstáculos. Há 26 travessias direcionais. As setas usam caminhos calculados na grade de colisão. A corrida, o nado, a subida de cumes, as montarias e o voo têm velocidades próprias. O voo de espada exige nível 9 e permite ajustar a altura. A partir do nível 27, a água deixa de reduzir a velocidade.

Os 170 locais incluem os 40 registros antigos. O diário mostra totais mundiais e progresso regional.

| Destino | Quantidade | Atividade |
| --- | ---: | --- |
| Cidades e vilas | 3 e 12 | Visitar o mercado e os moradores, obter pistas e procurar o cofre |
| Seitas e mosteiros | 8 e 10 | Explorar pátios e encontrar guias e mestres |
| Ruínas | 10 | Localizar os dois selos entre pilares |
| Cavernas | 20 | Extrair minério e usar dez passagens de mão dupla pelo fundo da gruta |
| Masmorras | 15 | Ativar selos e derrotar o guardião. Seis exigem a primeira masmorra local |
| Arenas de chefe | 10 | Enfrentar o chefe com outros participantes do mesmo local |
| Segredos | 50 | Encontrar cristais ocultos |
| Formações, veios de Qi e cumes | 10, 12 e 10 | Ativar destinos, absorver Qi e registrar a subida |

Os 88 interiores usam conjuntos de cenários modulares. Algumas salas compartilham a disposição e o objetivo em três etapas. As cidades têm bancas e avenidas no mesmo espaço explorável. As oito sedes de seita são destinos de exploração. O sistema de filiação continua o da versão anterior. A escalada acompanha o relevo dos cumes. O combate usa as criaturas e técnicas existentes, com setores próprios e vida reforçada nos chefes.

## Galeria

Capturas do Godot 4.8 com OpenGL por software. A imagem da Floresta usa o cliente conectado ao servidor local. As vistas dos interiores usam câmera de inspeção, sem a interface.

### Capital de Cinábrio
![Mercado e avenida](previas/destino3-8.jpg)

### Lótus Eterno
![Pátio de seita](previas/destino1-7.jpg)

### Gruta do Bambu
![Gruta e primeiro selo](previas/destino1-3.jpg)

### Raízes Profundas
![Masmorra e guardião](previas/destino1-5.jpg)

### Dragão do Vazio
![Arena do chefe](previas/destino9-6.jpg)

## Progresso e testes

O cliente interno se identifica com build 1302. O servidor conserva os campos anteriores do perfil e inicializa as descobertas a partir dos 40 bits antigos do atlas. O personagem mantém destinos, vitórias contra guardiões e cofres já abertos após reiniciar o servidor. Os dois passos preparatórios de uma sala incompleta recomeçam ao sair. As recompensas de primeira visita e de cofre só são concedidas uma vez. A caravana mantém o bônus periódico independente.

As verificações usaram armazenamento temporário, sem ler ou alterar perfis de produção. No diretório desenvolvimento, com Godot 4.8 e a porta local 8855 livre, execute `bash tests/checkB.sh`. Para testar também a migração, passe como primeiro argumento o diretório do projeto anterior com seu servidor. Essa etapa usa Python 3.11 ou superior e websockets.

- pathsB conferiu os 170 trajetos com deslocamento e colisão, os acessos às salas, as 264 metas, pontes, voo, velocidades, santuário, fonte e renascimento.
- scenesB carregou os 88 interiores e validou os marcadores de cada etapa e as animações de escalada e nado.
- guardsB simulou 25 combates compartilhados, incluindo participação nas recompensas e reaparecimento.
- rewardsB exerceu as verificações de distância, 88 cofres, 6 bloqueios, 20 saídas de túnel e tentativas repetidas, com persistência simulada.
- journeyB usou WebSocket e disco temporário com servidores da 0.12.0 e da Parte A, migração para B, dois clientes, viagem, cofre e reinício.
- playB percorreu a interface por toque simulado, desde a escolha da rota até a saída da vila.
- O pacote Content foi exportado e inicializado. As regressões cobriram tutorial, controles, combate, progressão, comércio, leilão, recuperação, aparência, clima e os quatro modos gráficos nas dez regiões.

Ao alterar a posição de estruturas permanentes, regenere solids.gd com `godot --headless -s tests/bakeB.gd` em perfil temporário e rode a suíte de rotas. A colisão compartilhada usa os objetos de base. Vegetação decorativa extra pode variar conforme a qualidade.

Ainda falta validar a instalação, os controles físicos e o desempenho em Android na integração da atualização. Não houve distribuição de APK, alteração do canal ou implantação do servidor nesta parte.
