# Era da Ascensão · Parte A

A versão interna 0.13.0-A usa o protocolo 1200 da 0.12.0. O canal de distribuição continua na 0.12.0. A prévia mostra o jogo em Godot 4.8, com renderização OpenGL por software.

## Personagens

Jade, Carmim, Safira, Marfim, Orquídea e Obsidiana preservam os índices de traje já salvos. As variações incluem coroa, ombreiras, chapéu de viajante, pente com pingentes, flores e máscara. O manto é preso ao peito e responde ao movimento nas dez regiões. A energia espiritual muda de cor e intensidade com o avanço de reino.

![As seis variações de traje](previas/trajes.jpg)

![Detalhe da face e dos olhos](previas/rosto.jpg)

## Movimento

A demonstração alterna as três novas animações de ataque usando os esqueletos do jogo a 18 quadros por segundo. Há também duas poses de repouso para os moradores. Danos, alcance e tempos de recarga continuam sob controle do servidor.

![Demonstração de animações](previas/movimentos.gif)

## Sessão local com interface de jogo

![Jogador e lobo na Floresta Espiritual](previas/jogo.jpg)

## Iluminação

| Sem projeção | Com projeção |
|---|---|
| ![Referência](previas/sombra0.jpg) | ![Sombras no chão](previas/sombra1.jpg) |

A qualidade Baixa mantém as sombras simplificadas. Média, Alta e Ultra aumentam a distância da sombra direcional sobre o chão. A luz acompanha o ciclo do dia. Os perfis também regulam resolução 3D, antisserrilhamento e partículas.

## As dez regiões

Câmera de inspeção sem interface, com horário e clima controlados. O relevo é visual e a posição dos atores acompanha a superfície. Passarelas, ilhas, barcos, portais e construções são elementos de cenário nesta parte. A interação com essas estruturas pertence à etapa de exploração.

### Praça das Lanternas

![Praça das Lanternas](previas/regiao0.jpg)

### Floresta Espiritual

![Floresta Espiritual](previas/regiao1.jpg)

### Montanhas Celestiais

![Montanhas Celestiais](previas/regiao2.jpg)

### Cidade Imperial

![Cidade Imperial](previas/regiao3.jpg)

### Ruínas Ancestrais

![Ruínas Ancestrais](previas/regiao4.jpg)

### Abismo Demoníaco

![Abismo Demoníaco](previas/regiao5.jpg)

### Planícies Carmesins

![Planícies Carmesins](previas/regiao6.jpg)

### Deserto das Almas

![Deserto das Almas](previas/regiao7.jpg)

### Oceano Espiritual

![Oceano Espiritual](previas/regiao8.jpg)

### Pico dos Imortais

![Pico dos Imortais](previas/regiao9.jpg)

## Como conferir

- Em Blender 4.3, execute `blender -b -P atelier/forja.py -- --hero-only` para gerar o modelo do jogo ou substitua a opção por `--blend-only` para gerar o arquivo editável. A vegetação e o manto são gerados por atelier/bosque.py.
- Importe o projeto com `godot --headless --editor --import --quit`. Execute as cenas de teste em perfis temporários separados, definindo XDG_DATA_HOME em Linux. As capturas exigem uma janela de renderização e a pasta previas gravável.
- tests/gallery.tscn e tests/movesA.tscn exercitam o esqueleto e gravam a galeria e os 54 quadros da prévia. A segunda cena usa resolução 640 × 360 e salva em user://motion. tests/regionsA.tscn e tests/shadowA.tscn registram os cenários e comparam sombras. tests/field13.tscn usa uma sessão real com servidor local em TEST_PORT.
- tests/integrationA.tscn seleciona as 2.592 combinações disponíveis de aparência, testa 36 sequências de combate e instancia as dez regiões nos quatro perfis. A seleção é automática. Não houve revisão visual individual de cada combinação.
- tests/quality13.tscn confere a migração de preferências e a persistência dos perfis. tests/play11.tscn e tests/play12.tscn usam toques simulados e servidor local para exercitar viagem, exploração, câmera, combate, tutorial e chat.
- O pacote interno foi exportado e iniciado. Foram testados personagens temporários, reinício do servidor, contas antigas, comércio e combates compartilhados. As medições de desempenho e consumo em Android físico ficam pendentes.

