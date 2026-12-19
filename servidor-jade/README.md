# Servidor experimental Jade

No Railway Free, selecione a branch dev/0.7.0 e a raiz /servidor-jade. Monte um único volume persistente em /data antes do primeiro deploy. Use uma réplica e o domínio HTTPS automático na porta fornecida pelo Railway. O endereço do cliente começa com wss:// e usa o mesmo domínio. Sem volume o serviço para para evitar perda de contas. A execução local usa 127.0.0.1:8855.

Os testes de rede rodam com Godot 4.8, Python e websockets, a partir desta pasta. Execute python ../desenvolvimento/tests/persistence.py. Os dados de teste são temporários. A implantação pública exige validar o domínio, a reconexão após suspensão e a preservação dos dados ao substituir o contêiner. Não use este servidor de desenvolvimento para guardar dados pessoais.
