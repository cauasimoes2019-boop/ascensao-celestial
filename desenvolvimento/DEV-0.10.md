# 0.10.0 · A trilha dos nove selos

O APK Jade Nova 0.8.0 recebe o conteúdo assinado 1000. Abra Atualizações, toque em Baixar e reabra o jogo. Mantenha os dados do aplicativo.

## Primeira partida

1. Toque em Jogar online e arraste o controle à esquerda. Arraste à direita para girar a câmera.
2. Abra Mapa e selecione Floresta Espiritual. É possível escolher qualquer uma das dez regiões.
3. Aproxime-se do centro. Segure Golpear, use Projétil a distância e esquive quando o círculo fechar. A vitória é compartilhada entre participantes elegíveis.
4. Receba a bênção uma vez para conseguir +3 de ataque contra feras e até 25 de Qi. Em Cultivo, medite e avance quando o Qi encher.
5. Visite o santuário dourado de cada região fora da praça. Cada selo concede uma gema e um minério. O nono dá mais 90 pedras. A fonte azul recupera vida com intervalo de 45 segundos.

Guia permite ocultar os objetivos e rever os controles. Ações reúne grupo, chat, atalhos, coleta e marcações. A ficha tem cinco grupos de atalhos. O servidor mantém a etapa, os selos e o último destino. A sessão exige conexão. O retiro continua no servidor. O antigo save local não é importado nem removido e as preferências ficam em arquivo separado.

## Operação

Protocolo 800 com campo build 1000. O servidor também aceita clientes anteriores. O backup pré-0.10 fica no mesmo volume e é conferido antes de iniciar. A chave de assinatura permanece fora do Git. O atualizador da base volta ao conteúdo confirmado se o teste inicial falhar. Se o próprio pacote ativo estiver corrompido depois de confirmado, volta à base 800 e permite baixar novamente.

## Testes locais

Com Godot 4.8 e websockets, rode python tests/trail10.py apontando para a pasta de desenvolvimento da versão 0.9.0, com a porta 8855 livre. Rode godot --headless -s tests/seals10.gd. Inicie um servidor de teste em diretório de dados temporário com godot --headless -s servidor/server.gd e execute TEST_PORT=8855 godot --headless tests/play10.tscn -- test10 em outra pasta temporária de dados. A validação de toques usa o cliente local e não mede a renderização no Android.
