# Era da Ascensão · 0.13.0 · Parte H

Abra **Diário** na Praça das Lanternas ou toque no objetivo do alto da tela. Colha ervas, encontre Lian, descubra a raiz do seu personagem e veja a técnica do primeiro atalho. Depois da caça na Floresta, receba a bênção e escolha uma via. Treinar a primeira via custa cinco pedras e pede dois toques. A história usa a coleta, o encontro, a caçada, a bênção e a via salvos no servidor. Quem já avançou pode continuar de onde parou.

![Praça e atalhos recolhidos](previas/vilaH.jpg)
![Diário](previas/diarioH.jpg)
![Pedra de Lian](previas/raizH.jpg)
![Escolha de via](previas/viasH.jpg)

## Explorar e preparar o personagem

- **Atalhos** reúne Mundo, Pavilhão e Social. Um convite pendente e uma rota acompanhada exibem o acesso correspondente.
- **Mapa** mostra dez regiões conectadas. Toque no minimapa circular para ver destinos locais e traçar uma rota.
- **Diário → Bolsa** mostra vinte espaços, raridade, runas e relíquia equipada. A prévia do Arsenal usa a aparência atual e só troca a arma quando você toca em Equipar.
- **Meridianos** mostra os três canais. A árvore agrupa as técnicas da escola e permite associar técnicas desbloqueadas a quatro atalhos.
- **Controles** ajusta tamanho, posição e resposta do analógico. As preferências ficam no aparelho.
- O áudio sintetizado combina cordas, sopro, percussão, trilha de combate, chuva, rio, vento, aves, passos por terreno, golpes e ascensão.

![Mapa](previas/mapaH.jpg)
![Bolsa](previas/bolsaH.jpg)
![Arsenal](previas/previaH.jpg)
![Técnicas](previas/arvoreH.jpg)
![Canais](previas/canaisH.jpg)

## Validação

Com Godot 4.8, Python e websockets, execute `bash tests/checkH.sh /caminho/0.12 /caminho/parteG` no diretório de desenvolvimento. Os testes usam contas temporárias e armazenamento isolado. A rodada incluiu migrações com reinício, 32 conexões locais, progressão, combate, expedições, economia, grupos e reconexão. Também foram testados o fluxo por toque com renderização OpenGL em Linux e o pacote assinado em servidor HTTP local, com atualização a partir da base 0.8.0 e da 0.12.0 e recuperação após corrupção simulada.

O servidor verifica uma cópia no volume persistente antes de iniciar a versão 1308. Essa cópia compartilha o volume com os dados originais. Os testes locais não medem a latência móvel nem o desempenho e o áudio em um Android físico.
