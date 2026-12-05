# S29 — Mapa do servidor

**Versão:** v0.2 — APROVADA em 05/12
**Histórico:**
- v0.2 (05/12): Guilherme aprovou as 9 propostas da §8 ("sim para todas"). Valem: 6 lotes em coluna, vão de 24 studs, as 7 peças do §4 + lugar reservado do rebirth, barraca do evento fechada fora de evento, Loja Robux fechada até a ilha completa, viagem rápida "Minha ilha"/"Caverna", lotes pelo meio primeiro. Substitui o §5 do S04.
- v0.1 (05/12): primeira versão, a partir do esboço do Guilherme (lotes numa coluna à direita, entrada da caverna à esquerda). Separa o "mapa do servidor" do S04 (que fica só com a ilha). Lista o que existe no mapa e onde fica cada coisa. 9 perguntas na §8.

> **Base:** GDD v0.7, S01-S02 v0.8, S04 v0.4, S05 v0.6, S08, ECONOMY v0.2 e ARCHITECTURE v0.3 (todos APROVADOS). Este documento **substitui o §5 do S04** quando for aprovado (o S04 ganha uma linha apontando para cá). Nenhum código. Medidas em studs são [SUPOSIÇÃO] até o greybox no Studio.

---

## 1. Resumo em 5 linhas

1. O mapa segue o esboço: **6 lotes numa coluna** do lado direito, **praça** no meio, **montanha da caverna** do lado esquerdo.
2. Toda ilha tem a **frente virada para a praça**; a ponte de cada ilha cai num **calçadão** que corre ao longo da coluna.
3. Na praça ficam só as coisas que os docs aprovados já pedem: **Ferraria, Barraca do evento, Loja, Mural de placares, Meta do servidor, Entrada da caverna e Torneio**. Mais um lugar reservado para o Rebirth, se o S06 pedir.
4. Tudo das barracas também abre pelo HUD (S04, S08). No mapa elas servem para **ver os outros, mostrar progresso e dar vontade** ("o cara da Ilha 5 está com a picareta de Lava").
5. Não existe loja de venda (o bloco paga sozinho pela esteira), salão do chefão (o chefão é variação do bloco), roubo nem pets.

---

## 2. Leitura do esboço do Guilherme

![Mapa do servidor](img/S29-mapa-servidor.png)

*Desenho 1: proposta em cima do esboço. Gerado por `img/S29-gerar-mapa.py`.*

| No esboço | Leitura | Proposta |
|---|---|---|
| Contorno azul | Borda do mapa: é a borda da **praça flutuante + lotes**; fora dela é céu (cair = volta ao spawn, S04). | Igual. |
| 5 retângulos roxos numa coluna | Lotes dos jogadores. | **6 lotes** (S04 aprovou 6 por servidor). Ver pergunta 1. |
| Verde na borda esquerda, com duas linhas saindo para fora | **Entrada da caverna**; as linhas são o túnel que entra na montanha. | Igual. As 5 etapas (Prado → Espaço) ficam **dentro** da montanha, uma depois da outra (S28). |
| Espaço vazio entre o verde e os roxos | Área comum. | **Praça** com as barracas. |

**O que muda em relação ao S04 v0.4 §5:** lá eram 3 lotes de cada lado da praça e a caverna na ponta. Aqui todos os lotes ficam do mesmo lado, todos virados para a praça e para a caverna. Ganho: de qualquer ilha você vê a praça inteira e as outras 5 ilhas em fila (vitrine de progresso). Custo: a coluna fica comprida (ver §5).

---

## 3. O que as referências ensinam (sem copiar)

| Referência | O que fazem | O que adotamos | O que evitamos |
|---|---|---|---|
| **Gênero "Steal/Break an Egg"** (S04) | Zona segura no centro com loja de picaretas, placares e base; zonas em sequência. | Praça segura com Ferraria e placares; caverna em etapas. | Traçado, nomes, guardião, roubo. |
| **Grow a Garden** (S04) | Lotes fixos com a frente para a área comum; lojas na área comum; tudo a poucos passos. | Frente de todos os lotes para a praça. | — |
| **DevForum — "Creating Lobbies: Engagement and What to Include"** | Lobby bom mostra os melhores jogadores (placares), tem algo para fazer enquanto espera e não esconde o caminho principal. | Mural de placares visível do calçadão; caminho reto da ponte até a caverna. | Lobby cheio de decoração que atrapalha o celular. |
| **Roblox — Greybox your environment** (doc oficial) | Montar o mapa com blocos cinza, testar distâncias e caminhos antes da arte. | As medidas daqui são para o greybox; só viram finais depois de andar nelas no Studio. | Fechar tamanhos no papel. |

Fontes no fim.

---

## 4. Elementos do mapa (o que é e onde fica)

Números = bolinhas do desenho. Lugar descrito com o mapa na orientação do esboço (caverna à esquerda, lotes à direita, Lote 1 em cima).

| # | Elemento | O que faz | Onde fica | Por que aí | Doc de origem |
|---|---|---|---|---|---|
| 1 | **Ferraria** (a "loja de picareta") | Compra de **picaretas, brocas e estrelas** (S25). Também no HUD. | No meio da praça, **colada no calçadão**, na altura do meio da coluna (entre os Lotes 3 e 4). | É a barraca mais usada: fica à mesma distância de todos os lotes e no caminho para a caverna. | S01-S02, S04, S08 |
| 2 | **Barraca do evento** (a "loja de evento") | Troca **Fichas** por cosméticos do evento, Bloco salvo e decoração. **Nunca** picareta nem Dinheiro. Fora de evento: toldo baixado e placa "Próximo evento em breve" (sem contador piscando). | Logo acima da Ferraria, também no calçadão. | Ao lado da loja mais visitada: todo mundo passa na frente quando tem evento. | ECONOMY §3, S13 |
| 3 | **Loja** (Robux) | Passes (Dinheiro ×2, Quebra automática, Extrator extra, Noite longa), **Bloco salvo** e cosméticos (S16). Antes da ilha completa mostra só "Abre quando sua ilha ficar completa". | Mais abaixo no calçadão (altura do Lote 5), **fora** do caminho ponte → caverna. | Ética (pilar 10): fica à vista, mas não no caminho obrigatório; regra do ECONOMY de esconder a loja no tutorial. | ECONOMY §11, S15 |
| 4 | **Mural de placares** | Placares do servidor e globais: **Coleção, Maior peso, Rebirths, Curtidas, Caverna**. **Sem placar de dinheiro** (ECONOMY, pergunta 9). As ilhas mais curtidas aparecem com botão "Visitar". | Parede no **topo da praça**, virada para baixo (para o calçadão). | Visível de quase toda ilha; não ocupa o meio. | S14, ECONOMY |
| 5 | **Meta do servidor** | Totem alto com a barra "o servidor quebrou X blocos". Ao completar, brilha e solta o bônus para todos. | Na parte de cima da praça, entre o mural e a caverna. Alto o bastante para ser visto de todas as ilhas. | É o único objeto que todo mundo deve ver de longe, até de dentro da ilha. | GDD §5.7 (4) |
| 6 | **Entrada da caverna** + relógio do tremor | Portão para as 5 etapas. Em cima dele um relógio grande: "Caverna aberta 3:20" / "Tremor: volta em 1:00". | Borda esquerda, no meio (o verde do esboço). | É o destino mais longe de propósito: atravessar a praça faz você passar pelas barracas. | S28, GDD §5.7 (1) |
| 7 | **Torneio semanal** | Placar da semana (minérios da caverna), faixas bronze/prata/ouro e o cosmético da semana. | Ao lado da entrada da caverna. | O torneio é da caverna: quem vai entrar já vê quanto falta para a próxima faixa. | GDD §5.7 (10) |
| 8 | **Rebirth** (reservado) | Lugar vazio guardado. Se o S06 quiser um lugar físico (ex.: estátua com o maior rebirth do servidor), ele vai aqui. O rebirth em si é pelo HUD. | Canto de baixo da praça. | Não atrapalha nada se ficar vazio. | S06 (a fazer) |
| — | **Calçadão + pontes** | Faixa de chão ao longo da coluna; cada ponte (S04 passo 4) cai nela. | Lado direito da praça. | Um caminho só, fácil no celular. | S04 |
| — | **Bancos / mirante** | Decoração: lugar para ficar olhando as ilhas. | Canto de baixo, ao lado do Rebirth. | Pilar 6, sem custo de sistema. | — |

### 4.1 O que fica fora do mapa (só no HUD ou na ilha)

- **Missões (S09), presente diário (S12), índice (S10), configurações (S21):** só HUD. Não precisam de prédio e o celular agradece.
- **Cofre e depósito:** ficam **na ilha** (S04 linha 0).
- **Bônus de amigo, alerta de raro, chuva de sorte:** sem lugar. A chuva de sorte aparece como efeito no céu de todo o mapa.

### 4.2 O que não existe (de propósito)

- **Loja de venda:** a esteira e a venda rápida pagam sozinhas (S05). Andar para vender seria um passo a mais sem decisão.
- **Salão do chefão:** o chefão é variação do bloco (S01-S02 v0.7).
- **Área de roubo, pets, PvP:** recusados no GDD.

---

## 5. Medidas e caminhos [SUPOSIÇÃO, para o greybox]

| Peça | Medida | Observação |
|---|---|---|
| Lote | 80 (ao longo da coluna) × 128 (fundo) studs | Igual ao S04. A frente (linha 0 com o bloco) fica do lado da praça. |
| Vão entre lotes | **24 studs** | S04 tinha 48; com a coluna, 48 deixaria o mapa com 720 studs. Ver pergunta 7. |
| Coluna (6 lotes) | 600 studs | |
| Ponte | 24 studs | Da frente da ilha até o calçadão. |
| Praça | 180 × ~630 studs | Calçadão de 18 studs dentro dela. |
| Do lote mais longe até a caverna | ~460 studs ≈ **29 s** andando | Velocidade padrão do Roblox: 16 studs/s. Do lote do meio: ~14 s. |

**Viagem rápida (pergunta 6):** 29 s é muito no celular. Proposta: botão **"Minha ilha"** no HUD sempre (volta para o seu bloco) e botão **"Caverna"** depois da ponte (leva até o portão, não para dentro). A Ferraria já abre pelo HUD, então ninguém precisa andar para comprar.

**Quem tem cada lote:** ao entrar você recebe o primeiro lote livre a partir do meio da coluna (3, 4, 2, 5, 1, 6). Assim quem chega primeiro fica mais perto da caverna e das barracas. Lote sem dono fica coberto de névoa leve.

**Antes da ponte (S08):** a praça fica atrás de névoa para o novato; a ponte faz a névoa sumir e mostra tudo de uma vez.

---

## 6. Dados, rede e segurança (para o ARCHITECTURE)

- Nada novo no perfil: o lote **não é salvo** (S04 §7). O servidor guarda só "qual jogador está em qual lote" enquanto ele estiver lá.
- **Viagem rápida:** remoto `viajar(destino)` com destino da lista fixa ("ilha", "caverna"), passa pelo `RateLimiter` (ex.: 1 a cada 3 s) e pelo `Validate` ("caverna" só com a ponte comprada e a caverna aberta). O servidor move o personagem. Sem posição vinda do cliente.
- **Barracas:** abrir a barraca pelo mundo ou pelo HUD chama o **mesmo** remoto de compra de cada sistema; a distância não é condição (já é permitido comprar pelo HUD).
- **Desempenho:** StreamingEnabled com a praça sempre carregada e as ilhas longe em baixa resolução [VERIFICAR NO STUDIO: `ModelStreamingMode` para manter a praça persistente].

---

## 7. Os 10 pilares neste sistema

| Pilar | Como o mapa atende |
|---|---|
| 1. CTR | Imagem forte para a thumbnail: coluna de ilhas no céu em estágios diferentes, do quadrado sozinho à ilha completa. |
| 2. Primeiros 180 s | Até a ponte o novato não precisa do mapa (tudo pelo HUD); a ponte revela a praça inteira como recompensa. |
| 3. Retenção | Meta do servidor e torneio visíveis o tempo todo; ver a ilha do vizinho maior dá a próxima meta. |
| 4. Game feel | Névoa sumindo na ponte, totem da meta acendendo, relógio do tremor contando. |
| 5. Economia | Ferraria e evento no caminho; Loja Robux à vista mas fora do caminho; sem loja de venda. |
| 6. Social | Todas as ilhas viradas para o mesmo lugar; placares e curtidas com "Visitar"; caverna como ponto de encontro. |
| 7. Telemetria | `LogCustomEvent("map_visit", barraca)` e `("fast_travel", destino)` mostram se as barracas do mundo são usadas ou se tudo vai pelo HUD. |
| 8. Mobile | Um caminho só (calçadão), viagem rápida, tudo também no HUD, praça sem obstáculos. |
| 9. Segurança | Viagem rápida com destinos fixos, limite de taxa e validação no servidor. |
| 10. Ética | Loja fora do caminho obrigatório e fechada até a ilha completa; barraca do evento sem contador piscando. |

---

## 8. Perguntas

**Respondidas em 05/12 (v0.2): todas aprovadas como propostas abaixo.**


1. **5 ou 6 lotes?** O esboço tem 5; o S04 aprovou 6 por servidor. **Proposta: 6.** Mais gente na caverna e na meta do servidor, e a coluna ainda cabe.
2. **Adotar a coluna do esboço no lugar do mapa do S04 §5** (lotes dos dois lados)? **Proposta: sim**, com o §5 do S04 apontando para este doc.
3. **A lista do §4 (Ferraria, Barraca do evento, Loja, Mural de placares, Meta do servidor, Caverna, Torneio)** está boa? Falta ou sobra algo? **Proposta: ficar com essas 7**, sem loja de venda.
4. **Barraca do evento fora de evento:** toldo baixado com "Próximo evento em breve". **Proposta: sim.** (Alternativa: some do mapa e o lugar vira decoração.)
5. **Loja Robux na praça antes da ilha completa:** barraca existe, mas só mostra "Abre quando sua ilha ficar completa". **Proposta: sim.**
6. **Viagem rápida:** botão "Minha ilha" sempre e "Caverna" (até o portão) depois da ponte. **Proposta: sim.** Sem botão para as barracas, porque elas já abrem pelo HUD.
7. **Vão entre lotes de 24 studs** (S04 tinha 48). **Proposta: 24**, para a coluna não passar de 600 studs. Confirmar no greybox.
8. **Lote pelo meio primeiro** (3, 4, 2, 5, 1, 6). **Proposta: sim.**
9. **Lugar reservado para o Rebirth** no canto de baixo, decidido no S06. **Proposta: reservar.**

---

## 9. Auditoria de Riscos

1. **Mobile — coluna comprida (até ~29 s andando até a caverna).** *Mitigação:* viagem rápida (pergunta 6); lotes distribuídos pelo meio primeiro; barracas também no HUD; medir no greybox e, se passar de 20 s com o botão, curvar a coluna em volta da praça.
2. **Retenção — barracas que ninguém visita** (porque tudo abre pelo HUD). *Mitigação:* aceitável: o mundo é vitrine. Telemetria `map_visit` diz se vale manter ou cortar alguma barraca; Meta e Torneio precisam ser vistos, não visitados.
3. **Ética — loja Robux virando parede na frente do novato.** *Mitigação:* fora do caminho ponte → caverna, fechada até a ilha completa, botões neutros (ECONOMY §11).
4. **Desempenho — 6 ilhas completas + praça na mesma tela do celular.** *Mitigação:* StreamingEnabled, ilhas longe em baixa resolução, praça com poucas peças; orçamento por lote no ARCHITECTURE.
5. **Segurança — teleporte usado para pular a caverna fechada ou spam.** *Mitigação:* destinos fixos, RateLimiter, `Validate` checa ponte e estado da caverna; servidor move o personagem.
6. **Clareza — novato não acha a caverna.** *Mitigação:* a seta de 10 s da ponte (S08) aponta para a praça; o relógio grande em cima do portão é visível do calçadão; o botão "Caverna" aparece depois da ponte.

---

## Fontes

- Esboço do mapa enviado pelo Guilherme em 05/12.
- DevForum — Creating Lobbies: Engagement and What To Include: https://devforum.roblox.com/t/creating-lobbies-engagement-and-what-to-include/328575
- Roblox Creator Docs — Greybox your environment: https://create.roblox.com/docs/tutorials/curriculums/environmental-art/greybox-your-environment
- DevForum — Beginner's guide to Humanoids (WalkSpeed padrão 16): https://devforum.roblox.com/t/beginners-guide-to-humanoids/617587
- Base: `docs/GDD.md` v0.7, `docs/ECONOMY.md` v0.2, `docs/systems/S04-ilha-e-expansao.md` v0.4, `S01-S02` v0.8, `S05` v0.6, `S08`.
