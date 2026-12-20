# Ascensão Celestial Jade 0.8.0-dev1

Esta versão de desenvolvimento usa o formato de conteúdo 3 da instalação Jade. A distribuição pública continua na versão 0.7.0. A prévia não deve ser instalada sobre o jogo publicado.

## Entrada

**Entrar no mundo** abre a exploração online. Arraste o lado esquerdo para andar e o direito para girar a câmera. O botão no canto superior esquerdo troca a região. A partir do Fluxo de Qi, o voo fica disponível.

**Cultivar** abre a ficha. Toque no nome da aba para acessar o índice com 19 páginas. A jornada inclui desafios individuais e masmorras. O perfil dá acesso a armas, seitas tradicionais e arena. Grandes seitas é uma aba separada para grupos de jogadores.

**Modo legado** lê o arquivo local mirante.cfg. Não existe transferência de recursos entre os modos. O jogador da 0.7.0 mantém a identidade do servidor, a raiz, os elementos e o progresso. A primeira entrada cria os atributos inéditos no servidor.

**Conta** dá acesso à conexão e à recuperação por chave. No lobby conectado, use Conta e recuperação. O cadastro por e-mail depende da configuração do Firebase no servidor oficial. A senha é enviada pelo cliente ao Firebase. O servidor Jade consulta o provedor antes de aceitar um vínculo. Cada identidade verificada pode vincular um único personagem. A sessão da chave permanece independente do cadastro até a vinculação.

## Verificação técnica

Use Godot 4.8 e Python com websockets 16. O servidor local escuta em 127.0.0.1 na porta 8855. Execute os testes sequencialmente, com a porta livre. Os scripts Python iniciam um servidor isolado e criam dados temporários.

```bash
cd jogo
for test in life orders8 spirits8 bazaar8 frontier8 identity8 simulation legacy
do
  godot --headless -s "tests/$test.gd"
done
for test in migrate8 trade8 world8 duel8 persistence auction
do
  python "tests/$test.py"
done
```

Para validar a interface com renderização, inicie um servidor local de teste em um diretório de dados vazio. Execute o cliente com `godot --fixed-fps 30 -- eight` e depois, com dados novos, `godot --fixed-fps 30 -- plaza`. Procure erros de script nos registros além das mensagens de conclusão.

## Critérios pendentes para publicação

- Configurar o projeto Firebase Spark com e-mail e senha e a variável JADE_FIREBASE_WEB_KEY e JADE_FIREBASE_PROJECT no servidor. Verificar cadastro, link de confirmação, vínculo da conta existente, login noutro aparelho, recuperação de senha, revogação e erros do provedor. O cadastro, login, consulta e rejeição de conta não verificada passaram contra o Firebase real. A conta temporária foi excluída. O teste opt-in está em tests/firebase_live.py. A verificação pelo e-mail real e o fluxo completo de recuperação ainda aguardam teste.
- Validar a hospedagem e a restauração do volume antes de qualquer migração em produção. Fazer teste de carga. O armazenamento atual regrava o arquivo de perfis e não foi dimensionado para grande público.
- Concluir e balancear as diferenças do legado. O treino e as tribulações online usam interações simplificadas. Os cinco retiros especiais estão disponíveis; a exclusão adiada ainda não está disponível. Os confrontos por território contam contribuições, sem combate coletivo no terreno. O mercado aceita nove categorias de recursos e a feira de minério. Faltam troca direta completa, equipamentos negociáveis e os efeitos de parte das construções.
- Validar desempenho e controles em Android físico, áudio e retomada após perda de rede. O teste local do atualizador usa os recursos do APK e um canal temporário. Se o pacote ativo for corrompido após confirmação, a instalação original volta ao conteúdo nativo 0.5.1. Isso exige baixar o pacote válido novamente.
- Somente após aprovação dos testes, publicar a versão final assinada e verificar os bytes do canal e a conexão pública. O repositório de desenvolvimento não altera o canal oficial.

## Migração da edição Nova

A chave privada do canal antigo não foi recuperada. A edição Nova tem ID `br.celestial.mirante.jade.nova`, conteúdo nativo 800 e canal independente `jade2`. A edição antiga permanece instalada e o canal `jade` permanece intacto. Antes da instalação, copie e guarde em local privado a chave de recuperação online `JADE-07-...` na conta antiga. Para preservar também o legado local, use Arquivo > Copiar código e guarde o código `JADE600...` separadamente. Na edição Nova, restaure o online pela chave (servidor e personagens existentes), e importe o código somente no modo legado. A chave de recuperação nunca deve ser compartilhada. O novo par de chaves de assinatura foi gerado e tem cópia criptografada privada, fora do GitHub. Não publique se o APK não puder ser assinado e verificado e o servidor não estiver pronto.
