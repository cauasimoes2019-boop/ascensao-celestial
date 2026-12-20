# Era da Ascensão · 0.13.0-A

Primeira região de referência, a Floresta Espiritual. O pacote é interno. Mantém o protocolo da 0.12.0 e o canal público continua na 0.12.0.

## Sessão com o servidor local

![Encontro com o lobo na Floresta Espiritual](previas/jogo.jpg)

## Comparação com a mesma câmera

| Local | 0.12.0 | 0.13.0-A |
|---|---|---|
| Mercado | ![Vila anterior](previas/vila-012.jpg) | ![Casa de chá e comércio](previas/vila.jpg) |
| Rio | ![Ponte anterior](previas/ponte-012.jpg) | ![Água, vegetação e lanternas](previas/ponte.jpg) |

## Estudos de cena no Godot

As demais capturas usam câmera de teste, sem interface. O relógio da cena pode ser fixado para conferir a chuva e a iluminação.

![Bosque de cerejeiras](previas/bosque.jpg)

![Manto articulado no peito do personagem](previas/manto.jpg)

![Mercado em noite de chuva](previas/chuva.jpg)

![Panorama do vale](previas/vale.jpg)

## Escopo e verificação

Os cinco modelos estão em art/bosque.glb. Para recriar o arquivo use Blender 4.3 com blender -b -P atelier/bosque.py. Depois importe o projeto no Godot 4.8. As configurações de qualidade controlam resolução 3D, antisserrilhamento, distância da vegetação e partículas. O modo econômico anterior migra para Baixa.

- tests/quality13.tscn verifica preferências, quatro perfis, modelos e altura das estradas. Use um XDG_DATA_HOME temporário vazio.
- tests/look13.tscn produz as vistas de cena. tests/field13.tscn registra uma sessão com o servidor local em TEST_PORT. Use renderizador de compatibilidade, perfis isolados e diretório previas gravável.
- tests/play11.tscn e tests/play12.tscn exercitam controles, viagens, tutorial, combate e travessia. Os scripts rhythm11.gd, spirits8.gd e atlas12.gd cobrem movimento, espíritos, rotas e recompensas.
- O pacote interno foi exportado e iniciado. As imagens foram renderizadas em OpenGL por software. Faltam medições em Android físico.

O relevo acompanha os atores no cliente e as estradas permanecem planas. A navegação do servidor continua bidimensional. Ainda faltam colisões de exploração, expansão visual das outras regiões, novos corpos e rostos, roupas adicionais e validação de desempenho. O manto e os novos efeitos climáticos ficam na região piloto.
