# Era da Ascensão · Parte E

**Mundo vivo e IA** · 0.13.0-E · build interna 1305

![Cerco à vila na Floresta](previas/sinal1E.jpg)

## Primeiros minutos

1. Na Praça das Lanternas, toque em **Mundo** acima de **Correr**. Selecione **Lian**. Treinar junto aumenta a fama e a sabedoria.
2. Escolha **Ocorrência → Seguir no mapa**. A seta usa as rotas da Parte B. Ao alcançar o círculo alaranjado, abra **Mundo** de novo. A posição é verificada pelo servidor.
3. Na Floresta, vença o lince com o Arsenal da Parte D. Em **Mundo**, use uma erva para domá-lo antes de acabar o ciclo. A próxima vitória ao ar livre substitui a oportunidade anterior. Confira o vínculo no Bestiário. O companheiro ativo continua equipado.
4. Para encontrar uma mutante, procure o acampamento sudeste depois que a fera rara reaparecer. A primeira vida ali é rara, a seguinte é mutante. Elites também permitem a domesticação mutante.

![Encontro com Lian](previas/lianE.jpg)
![Painel de acontecimentos e distâncias](previas/mundoE.jpg)

## Quem se lembra de você

Cada uma das dez regiões usa o mesmo elenco de sete papéis, com históricos separados. O relógio de seis minutos coordena treino, descanso, caravanas, rondas e perseguições. As rotas usam a malha de obstáculos da região. O jogador pode manter a preferência visual de iluminação.

| Pessoa | Consequência |
| --- | --- |
| Lian | Treinar com a discípula rende mais sabedoria sob mentoria local. |
| Bao | A fama e a amizade mudam o preço de três ervas. |
| Ren | O pagamento da ronda acompanha o nível do guarda. |
| Yue | A mestra exige fama 2 para aceitar um aprendiz. |
| Jin | O errante troca conhecimento por essência. Tomar a coleta rende ervas e cria rivalidade. |
| Mo e Shu | Dar cobertura ao bandido abre a opção de denunciá-lo à caçadora. A denúncia muda o vínculo com Mo. |

O nível cresce a cada dois encontros. Cada pessoa aceita uma decisão por ciclo. A ficha mostra o vínculo e a última decisão. Provocações são escolhas narrativas com efeitos de reputação e recursos.

![Rotina na Praça](previas/ruasE.jpg)

## Acontecimentos regionais

A cada quatro minutos o servidor troca os acontecimentos. A Praça mantém seis opções pacíficas. Cada região de combate percorre os onze tipos. É possível passar direto, observar em troca de sabedoria ou buscar uma oportunidade alternativa. Saquear uma vila ou tomar espólios da guerra custa fama. Ao assumir uma missão com etapas, a escolha fica registrada até o fim daquele ciclo.

| Ocorrência | Como participar |
| --- | --- |
| Invasão demoníaca | Inscreva-se no sinal e enfrente a fera com velocidade e dano adicionais. |
| Cerco à vila | Defenda o acesso à vila. Fama positiva reduz dano recebido. |
| Tesouro soterrado | Escave nas ruínas ou venda o mapa. |
| Dimensão secreta | Atravesse o portal e abra Mundo junto ao cofre da gruta antes do fim do ciclo. |
| Leilão | Dê um lance no lote compartilhado de cinco minérios. O lance superado é reembolsado. |
| Torneio | Registre duas vitórias no acampamento marcado. |
| Guerra das seitas | Defenda o estandarte e evite investidas reforçadas. |
| Tempestade espiritual | Troque cinco Qi por três essências ou recolha minério. |
| Mestre sem nome | Receba sabedoria ou venda rumores. |
| Herança perdida | Estude o legado ou funda a relíquia. |
| Besta ancestral | Enfrente três fases com novos ritmos e dano crescente. |

Nas caçadas, selecione **Participar** antes da luta e **Concluir** no local após a vitória. Há crédito para os participantes válidos do combate compartilhado. Os contadores regionais são comuns aos jogadores do processo e reiniciam com o servidor. As decisões individuais continuam salvas. Quando as participações superam os desvios, a próxima conclusão de missão recebe duas pedras adicionais.

![Tempestade espiritual](previas/sinal7E.jpg)
![Herança nas ruínas](previas/sinal9E.jpg)

## Combate e limites desta etapa

As feras laterais reagem à proximidade, recuam ou perseguem. Predador e presa aproximam-se e se afastam. A matilha usa um líder com vida compartilhada e dois acompanhantes visuais. Os chefes mudam de fase a dois terços e a um terço de vida, com guarda intermediária e ataques mais rápidos na fase final.

Cerco, invasão, guerra e torneio usam os encontros PvE do mapa. A dimensão usa uma gruta existente com objetivo temporário. O leilão usa o mercado existente. Os figurantes das batalhas não têm vida individual. Facções completas, torneios PvP e novas instâncias ficam fora desta etapa.

![Alvo na Floresta](previas/florestaE.jpg)

## Verificação

Execute `bash tests/checkE.sh /caminho/0.12 /caminho/parteD` a partir de desenvolvimento com Godot 4.8, Python e websockets. Use apenas perfis descartáveis. Os testes de migração comparam os campos antigos, arsenal e decisões após reiniciar. O teste de leilão fixa horário e posição somente em uma cópia temporária. O teste de domesticação passa pela coleta, combate, gasto de erva e reconexão.

As capturas da interface vêm do cliente ligado ao servidor local. As cenas de evento usam câmera de inspeção e ciclos controlados no Godot. O pacote Content foi exportado e iniciado localmente. Faltam a validação em aparelho Android e a integração pública. O canal de atualização continua na 0.12.0.
