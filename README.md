# Arcanum 0.5.0 · Os cinco reinos

Abra o projeto no Godot 4.8 e execute a cena principal. Confira **v0.5.0** na tela inicial. Arraste o dedo ou o mouse para andar e solte para atirar. No computador, as setas também funcionam.

## Campanha

Cada uma das cinco arenas recebe 19 inimigos e um chefe. O último inimigo comum precisa cair antes de o chefe entrar. **Saia dos círculos vermelhos antes que se preencham.** A vitória em cada arena intermediária permite recuperar até 25 de vida ao avançar. Os níveis e runas permanecem entre arenas da mesma partida. Reiniciar a partida zera a progressão.

| Arena | Chefe | Ataque |
|---|---|---|
| Bosque das Runas | Rei dos Espinhos | Círculo na posição do herói |
| Cidadela de Gelo | Sentinela Boreal | Três círculos em linha horizontal |
| Forja de Cinzas | Titã de Magma | Três círculos em linha vertical |
| Jardim Tóxico | Rei dos Esporos | Área ampliada |
| Trono do Eclipse | Monarca do Vazio | Cinco áreas em cruz |

## Cenários e esquiva

As cinco ilustrações originais ficam em `maps/` como texturas WebP locais. O Godot carrega a arte do reino atual atrás dos modelos 3D. No primeiro uso, aguarde a importação das texturas antes de executar a cena. O enquadramento mantém a proporção da arte, com um pequeno corte lateral no bosque.

Cada mapa possui limites próprios para o piso de combate. As árvores, pontes, paredes e escadarias são parte da ilustração. A escala do arqueiro e dos inimigos acompanha a arquitetura de cada arena. O aro turquesa identifica o jogador. Neve, vaga-lumes, brasas, esporos e estrelas continuam animados.

**Arqueiros azuis** travam a mira e lançam um projétil em linha reta. **Inimigos com presas** avançam até o ponto marcado. Desloque-se para o lado durante o aviso de 0,88 s para escapar. Os ataques dos dois inimigos mantêm a direção indicada.

## Experiência

Os cristais voam até o herói. A barra só aumenta na coleta. Batedores dão 10 XP, corredores 14, arqueiros e inimigos de investida 16, guardiões de escudo 22 e chefes 50 na primeira arena. Cada arena seguinte acrescenta 2 XP por inimigo. O primeiro nível exige 100 XP e o custo aumenta 10 por nível. O excedente permanece na barra. Coletar todos os 2.000 XP leva do nível 1 ao 13.

Cada nível soma 2 ao dano base de 12 da flecha e aumenta a velocidade e a cadência, com ganhos menores após o nível 8. O herói recebe novos adornos nos níveis 3, 5, 6, 7, 9, 11 e 12.

## Pentágono de runas

As escolas indicam sua função no combate. Arquearia favorece precisão, gelo controla inimigos, fogo causa dano em área, magia sombria cura, relâmpago atinge alvos em cadeia e veneno causa dano contínuo. Só a runa escolhida aumenta um grau.

Toque para comparar o efeito atual ao próximo e confirme sua escolha. O pentágono oferece até cinco opções, retirando as escolas no máximo. A escolha modifica todas as flechas seguintes.

| Escola | Benefício por grau | Bônus no grau 5 |
|---|---|---|
| Arquearia | +5 de dano direto | Dobra o dano direto a cada quarto acerto |
| Gelo | +0,6 s de lentidão de 65% | Congela inimigos comuns por 0,5 s |
| Fogo | +6 de dano em vizinhos a até 2,8 m | Atinge também o alvo principal |
| Magia sombria | +1 de vida por acerto | Dobra a cura abaixo de 40 de vida |
| Relâmpago | +8 de dano no vizinho mais próximo até 5 m | Atinge até três vizinhos |
| Veneno | +4 de dano por segundo durante 3 s | Dura 5 s. Cada acerto renova o tempo |

O painel mostra nível, vida, XP, dano direto e totais de dano. A pausa exibe o detalhamento. Arquearia inclui as flechas básicas. O total registra apenas a vida efetivamente retirada, sem o excesso do golpe final. A cura não reduz o total de dano recebido.

## Testes

Execute `godot --headless -s test.gd` na raiz e confira a mensagem PASS e a ausência de erros. A simulação verifica a textura, a proporção e os limites das cinco arenas, além de 12 evoluções, coleta e excedente de XP, efeitos máximos, pausa, dano, reinício e derrota. Confira o enquadramento e os controles também em aparelho físico.
