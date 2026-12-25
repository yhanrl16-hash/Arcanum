# Arcanum · Santuário das Seis Runas

Protótipo 0.2.0 para Godot 4.8, com uma arena 3D em formato vertical. Derrote 30 guardiões antes de perder os 100 pontos de vida.

## Como jogar

1. Extraia o ZIP da branch ou clone o projeto.
2. No Godot 4.8, importe o arquivo `project.godot` e pressione F5.
3. Toque no painel inicial. Arraste o dedo ou o mouse para andar e solte para disparar contra o alvo mais próximo. No computador também é possível usar as setas.
4. A cada quatro eliminações, toque em uma das cinco runas do pentágono e confirme a escolha. Os efeitos se acumulam até o nível 5 por escola. A última escolha determina a cor das flechas.
5. Use **Pausa** para interromper a partida. Ao vencer ou perder, escolha **Jogar novamente**.

| Escola | Efeito adicional por nível |
|---|---|
| Arquearia | 5 pontos de dano direto |
| Gelo | 0,6 segundo de lentidão |
| Fogo | 6 pontos de dano aos inimigos próximos ao impacto |
| Magia sombria | 1 ponto de cura por acerto |
| Relâmpago | 8 pontos de dano a um segundo alvo próximo |
| Veneno | 4 pontos de dano por segundo durante 3 segundos. Novo acerto renova a duração |

## Validação

Execute `godot --headless -s test.gd` na raiz. Confira a mensagem PASS e a ausência de erros. O teste simula controles, pausa, combate, efeitos, evolução, fim de partida e reinício. No Godot 4.8, com a semente 1234, a simulação terminou com 30 eliminações, nível 8 e 100 de vida.

## Escopo

A cena arena.tscn usa arena.gd para a partida e a interface, art.gd para as formas 3D provisórias, powers.gd para as regras, effects.gd para os efeitos e wheel.gd para a seleção. O progresso dura uma partida. Não há dependências externas.

Pendências para a próxima entrega incluem revisar o enquadramento e o toque em aparelho físico, configurar a exportação Android e validar o APK. Fusões, equipamentos e progressão permanente ficam para versões futuras.

## Evolução na arena

O personagem começa com velocidade de 4,5 unidades por segundo e 1,6 disparo por segundo. Cada nível acrescenta 0,5 à velocidade e 0,25 à cadência. No nível 8, chega a 8 unidades por segundo e 3,35 disparos por segundo. A aceleração, a frenagem e a rotação suavizam as mudanças de direção. Os primeiros guardiões aparecem com mais intervalo.

Um anel dourado marca a subida de nível. A luta congela durante a animação e a escolha. Quando as seis escolas estão disponíveis, a escola que ficou de fora volta na próxima seleção. Magias no nível máximo saem do sorteio. Cada acerto combina os efeitos das escolas aprendidas, com faíscas, cristais, ondas de fogo, orbes de cura, raios e bolhas tóxicas.
