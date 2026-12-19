# Mundo dos Cultivadores • 0.7.0 em desenvolvimento

A distribuição pública continua na 0.6.0. O material de desenvolvimento no GitHub reúne os scripts alterados para aplicar sobre o projeto Godot 4.8 da versão 0.6.0, mantendo as pastas. O ZIP de desenvolvimento contém também os modelos, as fontes e o restante do código.

## Testar localmente

Use um perfil de testes separado. Os perfis online são vinculados a um identificador local por servidor. Não há recuperação de conta nem hospedagem pública nesta etapa. O serviço grava heroes.cfg no diretório de dados do Godot e escuta somente em loopback. Mantenha esse diretório privado.

    godot --headless --editor --import
    godot --headless -s tests/legacy.gd
    godot --headless -s tests/simulation.gd
    godot --headless --fixed-fps 60 -- full
    godot --fixed-fps 30 -- seven
    godot --fixed-fps 30 -- six
    godot --fixed-fps 30 -- touch
    python tests/persistence.py

O último teste exige Python com websockets e o executável godot no PATH. Ele inicia e reinicia um servidor descartável na porta 8855. Para testes manuais, inicie godot --headless -s servidor/server.gd e use ws://127.0.0.1:8855 em dois clientes do editor com diretórios de dados separados. O Android exige WSS.

## Escopo desta etapa

- O servidor controla raiz, arma, retiro, seita, forja e recompensas. A praça 3D tem mapa tático, grupos, contatos, chat e mercado com reserva de minério. As equipes de 2 e 3 competem em duelos paralelos com placar agregado. Não envie dados pessoais pelo chat de teste.
- No modo solo há 13 Daos, dez espaços de forja, karma, clima e seis arenas de chefes. Os chefes reutilizam modelos. As masmorras ainda são confrontos individuais.
- Faltam recuperação de conta, hospedagem persistente, controles de abuso, melhorias na economia e no PvP, exploração 3D além da praça, novas animações, modelos e validação física em Android. Não promover esta revisão ao canal Jade.
