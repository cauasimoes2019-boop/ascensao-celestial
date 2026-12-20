# Era da Ascensão · Parte C

Versão interna 0.13.0-C, build 1303. A Parte C parte do mundo aberto da [Parte B](DEV-0.13-B.md). O canal público permanece na 0.12.0.

## Comece pelo primeiro sopro

Abra **Cultivo → Vias**, escolha uma prática e faça três meditações com intervalos de 3 a 8 segundos. A terceira inicia o ganho de experiência no Dao em foco. Em **Crônica**, receba a primeira recompensa. Use três essências em **Fluxo** para abrir o primeiro meridiano. Quatro essências adicionais fortalecem o dantian. Em **Cultivar**, encha o Qi e toque em **Avançar**.

![Tela de cultivo](previas/cultivo.jpg)

## Caminhos, risco e preparação

- **Corpo** aumenta os pontos de vida nas lutas de desafio. No mundo aberto, a resistência reduz o dano recebido em até 10 pontos.
- **Alma** acelera a absorção de Qi. A sequência de meditação aumenta até cinco práticas seguidas.
- **Demoníaco** aumenta o ataque e permite condensar 42% da capacidade por ação, com 30 de tensão. Nas outras vias são 27% e 19 de tensão. A condensação custa oito pontos de pureza.
- **Harmonizar** reduz a tensão em 35 e recupera 15 de pureza. Com 80 de tensão, o desvio de Qi desperta um demônio interior. Resolva o conflito antes de avançar. A falha em uma tribulação também pode despertar a sombra. Os estágios e o Qi acumulado ficam protegidos.

A troca de via conserva as práticas anteriores. Dez práticas em uma via e oito essências permitem despertar sua linhagem. Tartaruga Negra, Garça Lunar e Dragão Rubro oferecem bônus diferentes. Trocar a linhagem ativa também custa oito essências.

![Conflito interior](previas/sombra.jpg)

## Raiz e meridianos

O servidor preserva a raiz e os elementos das técnicas antigas. A afinidade principal deriva da raiz original. O eco é uma afinidade adicional sorteada uma vez pelo servidor, entre Água, Vento, Fogo, Terra, Madeira, Metal, Gelo, Relâmpago, Luz, Escuridão, Espaço e Tempo. Cada eco tem um bônus próprio. A região da afinidade ou do eco acrescenta 10% à absorção. Os bônus regionais não se acumulam entre si.

Os sete graus vão de Inferior a Primordial. A constituição física preexistente e o talento continuam na ficha. Os oito novos meridianos concedem 2% de Qi cada, e os seis graus de dantian concedem 6% cada. Os canais de treino anteriores continuam contando para as tribulações.

![Raiz e eco](previas/raiz.jpg)
![Meridianos e dantian](previas/meridianos.jpg)

## Os doze reinos

Cada reino tem nove estágios. A numeração interna vai de 0 a 107. O primeiro reino passa a se chamar Mortal, mantendo os índices salvos. A antiga última camada corresponde a Imortalidade IX.

| Reino | Índices | Prova de saída | Capítulo |
| --- | --- | --- | --- |
| Mortal | 0–8 | Orvalho | Primeiro sopro |
| Fluxo de Qi | 9–17 | Rajada | Passos nas nuvens |
| Núcleo de Jade | 18–26 | Brasas | Jade sem mácula |
| Alma Celeste | 27–35 | Rocha | Além do rio |
| Mestre do Céu | 36–44 | Bosque | Veios da montanha |
| Domínio Astral | 45–53 | Metal | Olho da tempestade |
| Transcendência | 54–62 | Gelo | Ecos do vazio |
| Ascensão | 63–71 | Raio | Oito portões |
| Sábio Celeste | 72–80 | Vazio | Voz dos ancestrais |
| Imortalidade | 81–89 | Eterno | A forja eterna |
| Imortal Verdadeiro | 90–98 | Tempo | Acima das eras |
| Imortal Celestial | 99–107 | Auge | Herdeiro do céu |

No estágio IX, a tela mostra os requisitos pendentes de treino, canais, compreensão e pureza. Na prova, resista ao impacto, dissipe a ilusão e absorva o vórtice. Um erro reinicia a sequência de selos. A passagem para o segundo reino forma a fundação. A passagem para o terceiro cria o núcleo. Pureza, tensão e treino de Fundação definem o grau inicial. É possível melhorar cada grau depois, com 80 de pureza e seis essências.

![Tribulação interativa](previas/tribulacao.jpg)
![Ascensão com luz e ondas de energia](previas/ascensao.jpg)

## Exploração e Crônica

A Crônica tem um capítulo por reino. Cada capítulo dá pedras, essência e um bônus permanente de 2% de Qi. Entre os objetivos estão descobrir cumes, encontrar segredos, vencer chefes diferentes e concluir masmorras. Descobertas antigas do diário contam na primeira migração. Cada capítulo só pode ser recebido uma vez.

![Primeiro capítulo](previas/cronica.jpg)

## Verificação

As imagens são capturas no Godot 4.8 com perfil de demonstração e renderização OpenGL por software. Para reproduzir a suíte no diretório desenvolvimento, execute `bash tests/checkC.sh`. Para incluir a migração, passe os diretórios das versões 0.12.0 e 0.13.0-B, nessa ordem. Essa etapa usa Python 3.11 ou superior, websockets e porta 8855. O cliente do teste de toque usa a porta 8898. Todos os perfis são temporários.

- **realmsC** simulou as sete classes de raiz desde o início até o auge com relógio de teste. Foram 749 avanços, incluindo 77 mudanças de reino. O teste também verificou falhas, recuperação, limite final, refinamento e linhagens.
- **chronicleC** verificou uma ficha no antigo limite com 40 descobertas, os 12 ecos, os requisitos e o pagamento único dos 12 capítulos em cenários controlados, além do combate no último reino.
- **migrateC** conectou clientes por WebSocket, criou perfis com nome e retiro, atualizou a partir da 0.12.0 e da Parte B, comparou os dados anteriores e reiniciou o servidor. Apenas o Qi e os campos do relógio podem variar com o tempo.
- **playC** usou controles por toque simulado para escolher uma via, meditar, ganhar experiência, receber um capítulo, abrir o meridiano, temperar o dantian, avançar, entrar e sair do retiro e voltar ao mundo.
- **visionsC** percorreu as seis vistas, a tribulação, a sombra e o efeito de luz. As regressões também cobriram os 72 casos de migração antigos, as dez regiões, 170 destinos, 88 interiores, combates, comércio, tutorial, aparências e quatro modos gráficos. O pacote Content foi exportado e inicializado.

A mudança de limite é ativada para o sistema novo. Clientes anteriores precisam atualizar para acessar perfis que ultrapassaram o índice 89. O progresso real em produção não foi lido nem modificado. Instalação, desempenho, jogabilidade em aparelho Android e balanceamento de longo prazo ainda precisam de validação antes da publicação.

Para repetir o teste com o servidor de distribuição, execute migrateC.py a partir de servidor-jade da Parte C e passe os dois diretórios servidor-jade das versões anteriores. A suíte foi verificada separadamente com os três projetos de desenvolvimento e com os três projetos de servidor. O Godot usa o nome do projeto para escolher o diretório de dados. Misturar Ascensão Celestial e Servidor Jade em uma mesma sequência abre perfis distintos.
