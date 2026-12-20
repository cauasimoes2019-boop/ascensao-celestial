# Jade Nova 0.9.0 · Despertar dos Imortais

O APK Jade Nova 0.8.0 permanece como base. Abra Atualizações e reinicie o jogo após instalar o conteúdo. Não apague os dados do aplicativo. O modo legado segue separado. O servidor mantém os protocolos 700 e 800 e acrescenta asc no primeiro acesso compatível.

## Personagem → Imortais

Use os botões − e + para navegar. As três vias oferecem ataque, vida ou Qi. A afinidade da raiz amplia a via correspondente. As tribulações variam por reino e o corpo do Vazio reduz a sequência. O bônus de Espírito vale também em retiro.

As nove regiões dão gemas. A cada terceiro encontro surge um chefe. Após o primeiro encontro há sorteio de eventos. Forjar custa 3 minérios e consome uma gema selecionada se disponível. A bolsa tem 20 lugares contando a venda reservada. Sol, Lua e Qi melhoram ataque, vida e cultivo. A feira permite uma venda por vez, pública ou reservada ao nome exato do comprador. O preço é em pedras. Confirme as operações com um segundo toque.

Cada masmorra tem três lutas. Perder reinicia a sequência. A vitória final concede três gemas, cinco minérios e pedras. Seitas ativas liberam técnicas pela Biblioteca e pelo Altar. Derrotar feras nas primeiras oito regiões durante a guerra soma pontos ao lado participante na ordem do painel de territórios. O ranqueado aproxima Elo e amplia a faixa com o tempo.

## Validação

Use Godot 4.8. Em desenvolvimento, execute godot --headless -s tests/ascension.gd e godot --headless tests/menu9.tscn -- test. Para testar migração com websockets, execute python tests/nine.py apontando o argumento para a pasta de desenvolvimento da versão 0.8.0. Use diretórios de dados temporários. Exporte com o preset Content. Preserve o código base do atualizador. A assinatura é externa ao repositório.

O servidor valida o backup pré-0.9 no volume antes de iniciar. A cópia é do mesmo volume. Nunca restaure automaticamente após atividade nova. Investigue e reconcilie os dados mais recentes antes de qualquer restauração.
