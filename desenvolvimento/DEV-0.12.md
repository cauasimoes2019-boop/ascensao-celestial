# Jade Nova 0.12.0 · Continente Vivo

Use Atualizações no APK Jade Nova, baixe o pacote 1200, feche e reabra. A conta e a instalação continuam as mesmas.

## Uma primeira viagem

Toque no minimapa e escolha Norte na Praça. Cruze o portão para entrar na Floresta. Abra o diário outra vez e marque a Vila. Siga a seta até o anel e toque em Descobrir. Cada lugar rende 12 pedras uma vez. A caravana muda de lugar a cada três minutos e rende mais 18 pedras uma vez por período, independentemente da região. O botão Mapa mantém a viagem rápida.

As dez regiões têm 84 por 64 unidades de movimento cada. Há 13 ligações nos dois sentidos, com troca de cenário ao cruzar o portão. A praça é segura. Nas outras nove regiões há uma fera central e quatro patrulhas compartilhadas. O centro permanece acessível às versões anteriores. Os moradores são personagens de ambientação. O rio é raso e atravessável. A posição exata não é gravada ao sair, o retorno acontece no centro da última região.

## Validação e operação

O servidor grava as descobertas em atlas.flags e o último período premiado em atlas.epoch. Não é preciso redefinir personagens. O script de inicialização verifica a cópia anterior à implantação em /data/.jade-pre120, no mesmo volume. Uma cópia ausente da base original ou uma cópia corrompida impede o primeiro arranque ou a reutilização, respectivamente.

- Godot 4.8 em modo headless. Execute godot --headless -s tests/atlas12.gd para testar todas as ligações, recompensas e repetição.
- Com Python e websockets, execute python tests/migrate12.py CAMINHO_DA_0.11 para exercitar a migração em perfil temporário e a retomada após troca de região.
- Use um servidor local isolado com TEST_PORT definido no cliente e rode tests/play12.tscn e tests/play11.tscn separadamente, com contas temporárias. Cobrem toques, rotas, câmera, combate, tutorial e dez regiões.
- Validação do pacote por download local desde 0.8 e 0.11, com falhas de integridade antes e depois da confirmação de início. Qualidade visual, consumo e taxa de quadros em Android físico ainda precisam de medição.
