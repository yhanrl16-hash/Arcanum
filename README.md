# Arcanum · Santuário das Seis Runas

Protótipo 0.1.0 para Godot 4.8, com uma arena 3D em formato vertical. Derrote 30 guardiões antes de perder os 100 pontos de vida.

## Como jogar

1. Extraia o ZIP da branch ou clone o projeto.
2. No Godot 4.8, importe o arquivo `project.godot` e pressione F5.
3. Toque no painel inicial. Arraste o dedo ou o mouse para andar e solte para disparar contra o alvo mais próximo. No computador também é possível usar as setas.
4. A cada quatro eliminações, escolha uma de três runas. Os efeitos se acumulam até o nível 5 por escola. A última escolha determina a cor das flechas.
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

Execute `godot --headless -s test.gd` na raiz. Confira a mensagem PASS e a ausência de erros. O teste simula controles, pausa, combate, efeitos, evolução, fim de partida e reinício. No Godot 4.8, com a semente 1234, a simulação terminou com 30 eliminações, nível 8 e 74 de vida.

## Escopo

A cena arena.tscn usa arena.gd para a partida e a interface, art.gd para as formas 3D provisórias e powers.gd para os efeitos. O progresso dura uma partida. Não há dependências externas.

Pendências para a próxima entrega incluem revisar o enquadramento e o toque em aparelho físico, configurar a exportação Android e validar o APK. Fusões, equipamentos e progressão permanente ficam para versões futuras.
