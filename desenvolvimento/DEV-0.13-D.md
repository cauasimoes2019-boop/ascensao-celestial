# Era da Ascensão · Parte D

Versão interna 0.13.0-D, build 1304. O novo Arsenal funciona no mundo aberto, nas masmorras e contra os chefes compartilhados. A arma original, o inventário e as regras das arenas e dos duelos anteriores continuam separados. A versão pública permanece na 0.12.0.

![Prévia dos movimentos de arco, espadão, leque, correntes, guqin e espadas voadoras](previas/combateD.gif)

A prévia reúne 32 quadros capturados no Godot com câmera de inspeção e reprodução desacelerada. As capturas com interface abaixo usam um cliente conectado ao servidor local.

## Primeira luta

Na Praça, abra **Arsenal → Armas**. Para jogar perto do inimigo, selecione **Punhos** e equipe. Em **Técnicas**, mantenha Passo para se aproximar e vincule Martelo a outro atalho. Em uma região de combate, toque em **Fixar alvo**. A câmera acompanha a fera mais próxima. É possível soltar o alvo a qualquer momento.

1. Use Passo para encurtar a distância. Segure Golpear para encadear cinco golpes. A quinta ação depende da arma.
2. Mova o controle lateralmente ao atacar para abalar a postura. Recuar e atacar projeta a fera. Pule e golpeie durante a queda para obter dano aéreo.
3. Quando o círculo de ameaça fechar, use Defesa para aparar e revide. Esquivar cancela a preparação do ataque pesado e evita dano durante o deslocamento.
4. Use Martelo para quebrar a guarda. Ao esgotar a postura, a fera fica vulnerável por 2,2 segundos. Segure Potência e solte com a barra dourada. Com até 20% da vida restante da fera, um golpe pesado válido executa o alvo.

![Alvo fixado e invocação](previas/alvoD.jpg)
![Impacto de uma técnica](previas/golpeD.jpg)

## Doze armas

Jian, lança, punhos, Dao, cajado e adagas conservam os seis índices originais. Arco, espadão, leque, correntes, guqin e espadas voadoras usam novas geometrias presas à mão ou ao torso. Cada arma tem alcance, dano, cadência e efeito de combo. A cada dez vitórias, o domínio acrescenta um ponto de dano, até cinco.

![Arsenal](previas/armasD.jpg)
![Arco, espadão e leque](previas/poses0D.jpg)
![Correntes, guqin e espadas voadoras](previas/poses1D.jpg)

## Cem técnicas

Dez escolas elementais combinam dez formas cada. A primeira escola está disponível desde Mortal. Cada novo reino até Imortalidade libera outra escola. As variantes compartilham animações e modificam o efeito da forma. O jogador escolhe quatro atalhos. A energia de combate se recupera a cinco pontos por segundo e é independente do Qi de cultivo.

| Forma | Uso | Energia | Recarga |
| --- | --- | ---: | ---: |
| Lança | Disparo à distância | 16 | 2 s |
| Égide | Barreira e defesa | 18 | 5 s |
| Passo | Aproximação com evasão | 15 | 3 s |
| Bênção | Cura pessoal e de grupo | 28 | 9 s |
| Lobo | Reforça os três próximos acertos de arma | 26 | 8 s |
| Pacto | Consome 12 de vida para causar dano | 12 | 5 s |
| Juízo | Golpe definitivo com projeção | 55 | 14 s |
| Domínio | Amplifica o ataque e reduz o dano por 7 s | 42 | 16 s |
| Martelo | Rompe a guarda e abala a postura | 22 | 4 s |
| Garra | Puxa a fera e interrompe a guarda | 19 | 4 s |

Lança, Pacto, Juízo e Martelo disputam o ataque da fera nos últimos 0,55 s antes do impacto. Acertar a janela adia o ataque adversário e aumenta o dano. O servidor valida distância, energia, acesso por reino, recarga e resolução da luta. Os efeitos incluem rastros em 3D, partículas, iluminação local, reação de recuo, pausa curta na animação e sons de impacto.

![Vinculação de técnicas](previas/tecnicasD.jpg)
![Ataque de espadas voadoras](previas/espadasD.jpg)

## Progresso e verificação

A primeira conexão importa o índice da arma antiga como escolha inicial. A ficha passa a guardar também o equipamento do mundo aberto, os quatro atalhos e os doze níveis de domínio. A energia, a postura e os efeitos temporários são estados de combate.

- A suíte do servidor exercitou as 100 combinações e as 12 cadeias de cinco golpes. Incluiu ataques direcionais, golpe aéreo, choque, quebra de postura, execução, restrição de reino e recarga.
- O teste de animação verificou as seis novas montagens, onze sequências esqueléticas, rotações e movimento do braço. O GIF mostra uma amostra das sequências.
- O teste com toques simulados equipou os seis modelos novos, vinculou uma invocação, fixou o alvo, atacou, usou as espadas voadoras e cancelou a carga com esquiva.
- Servidores da 0.12.0 e da Parte C criaram perfis em disco temporário. A migração para D foi verificada com os projetos de desenvolvimento e os projetos Servidor Jade. Depois de reiniciar, o personagem reteve a lança antiga, as espadas voadoras no mundo aberto e o novo atalho. O teste comparou os campos anteriores, permitindo apenas a evolução normal do Qi e do relógio.
- As regressões cobriram cultivo até o último reino, comércio, leilão, recuperação, tutorial, exploração, 88 interiores, 25 encontros compartilhados, aparências e quatro opções gráficas. O pacote Content foi exportado e iniciado no Godot 4.8.

Em desenvolvimento, execute `bash tests/checkD.sh`. Para incluir a migração, passe também os caminhos dos projetos de desenvolvimento da 0.12.0 e da Parte C, nessa ordem. A suíte usa a porta local 8897. A migração requer Python 3.11 ou posterior, websockets e porta 8855 disponível.

As validações utilizaram perfis descartáveis e renderização por software. Faltam teste físico em Android, avaliação de latência pela internet e balanceamento em sessões longas. Não houve acesso ao personagem em produção, implantação do servidor público nem publicação de APK.
