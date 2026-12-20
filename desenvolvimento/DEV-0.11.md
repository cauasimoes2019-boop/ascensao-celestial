# Jade Nova 0.11.0 · Renascimento

O pacote 1100 usa o APK base 0.8.0 e a conta atual. Instale em Atualizações, feche e reabra. A campanha continua online. A expansão do continente fica para outra versão.

## Controles no mundo

- Mova no lado esquerdo e arraste no lado direito para girar e inclinar a câmera. Esquivar segue a direção do controle. Sem direção, recua em relação à câmera.
- Segure Golpear para fazer até cinco ataques por sequência. O último golpe depende da arma. A espada ganha dano, a lança reduz a espera, os punhos recuperam vida, o sabre atordoa, o cajado reduz a espera da cura e as adagas restauram a esquiva.
- Segure Potência até a barra dourar e solte para romper a guarda. A carga completa dispara sozinha.
- Toque em Defesa antes do impacto. Nos últimos 280 ms uma defesa perfeita abre 1,6 s para revidar. O servidor decide o acerto e a recompensa.
- As feras perseguem participantes e alternam mordida, investida e onda. Para manter o combate compartilhado com versões anteriores, a fera permanece no centro se houver um cliente antigo na região.

## Operação e validação

O servidor continua aceitando os protocolos anteriores e reconhece a versão por build 1100. O movimento local estima a posição a cada quadro e usa os comandos recentes para corrigir a diferença com o servidor. Os alertas de golpe e a pausa de impacto são locais. A simulação online continua. A ficha de cultivo recebe os saldos e o XP da vitória antes da gravação.

O script de inicialização verifica o backup anterior à 0.11 no mesmo volume. A publicação do conteúdo e do manifesto assinado usa um único commit na main. A chave de assinatura permanece fora do repositório.

Com Godot 4.8 e Python com websockets, execute na pasta desenvolvimento em dados temporários

- godot --headless -s tests/rhythm11.gd
- python tests/migrate11.py ../versao-anterior/desenvolvimento
- godot --headless -s servidor/server.gd e, em outro processo com dados separados, TEST_PORT=8855 godot --headless tests/play11.tscn -- test11

Os testes de toque e movimento simulam controles e atraso. Não medem o desempenho gráfico de um celular físico.
