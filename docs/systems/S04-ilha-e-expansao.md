# S04 — Ilha (base) e expansão

**Versão:** v0.4 — APROVADA em 05/12 (passos do tutorial ficam como referência para o S08)
**Histórico:**
- v0.4 (05/12): respostas do Guilherme às 8 perguntas. Aprovados: leitura do esboço, extrator puxa o bloco ao lado (S05 v0.5), 45 % antes do 1º extrator, ilha isolada até a ponte, tamanho normal com 4 extratores + Expansões A e B. **Tutorial** será planejado em thread própria (S08): os passos da §4.1 ficam como **referência**, não fechados. **Rebirth:** a ilha **volta ao tamanho de fim de tutorial** (perde as expansões). **Chefão:** não tem área nem salão; é uma **variação rara de qualquer bloco** (S01-S02 v0.7), então o salão do chefe saiu da caverna e do mapa.
- v0.3 (05/12): esboço das esteiras do Guilherme + pedido de fidelidade ao "one block". **A ilha começa com um quadrado só** (o do bloco) e cresce **quadrado a quadrado** em compras ensinadas no tutorial até o **tamanho normal** (4 × 5 quadrados, 4 extratores). A ilha vira uma **grade de quadrados de 16 studs**. **Esteira** do esboço: sobe reta do bloco, abre em **T** e cada braço **sobe pela lateral**, por fora de uma coluna de extratores virados para o centro (meio livre). Expansões depois do tutorial passam a ser **para trás** (A: E5–E8, B: E9–E12), em vez das alas laterais da v0.2.
- v0.2 (05/12): mapa no estilo do gênero (zona segura com barracas, ilhas lado a lado, caverna em sequência com o chefe no meio); esteira reta que se divide atrás dos extratores; 2 alas laterais.
- v0.1 (05/12): primeiro layout (serpentina, fenda entre ilhas, expansão pelo fundo).

> **Base:** GDD v0.6, S01-S02 v0.7 e S05 v0.5 (APROVADOS). Já decidido: ilhas no céu; ilha própria em servidor compartilhado; sem criaturas; bioma muda sozinho; esteira cresce com os extratores; depósito fixo (30 [SUPOSIÇÃO]); caverna com tremor (S28); celular primeiro. **Decidido pelo Guilherme (v0.2/v0.3):** mapa com a estrutura do gênero "steal/break an egg" (sem copiar traçado nem nomes); esteira em T com braços pelas laterais (esboço); **ilha começa num quadrado só** e o tutorial ensina a crescer até o tamanho normal; rebirth volta ao tamanho normal; chefão é variação do bloco (sem área).
> Fora deste documento: roteiro fino do tutorial (setas, falas, blocos roteirizados) fica no **S08 FTUE**; aqui ficam só os **passos de construção**. Preços no ECONOMY. Nenhum código. Números são [SUPOSIÇÃO].

---

## 1. Resumo em 5 linhas

1. Você entra no servidor em cima de **um quadrado flutuando com o bloco**. Quebra, ganha dinheiro na hora. Esse é o "one block".
2. O tutorial ensina a **construir a ilha**: cada compra faz quadrados novos **subirem das nuvens e encaixarem** (1º extrator com a esteira, 2º extrator, terreno da frente, ponte, 3º e 4º extratores). Em ~7 min a ilha chega ao **tamanho normal**: 4 × 5 quadrados.
3. A esteira segue o seu esboço: **sobe reta do bloco, abre em T e cada braço sobe pela lateral**, por fora da coluna de extratores. Os extratores ficam **virados para o centro**, que fica livre.
4. Vagas = **4 no T + 2 ao lado de cada extrator** (S05). Depois do tutorial, a ilha cresce **para trás** com duas expansões: **A** (E5–E8) e **B** (E9–E12).
5. O mapa do servidor (v0.2) continua: praça segura com barracas (Ferraria etc.), 6 lotes lado a lado, caverna na ponta. Quem acabou de entrar aparece só com o quadrado no lote dele.

---

## 2. O que as referências ensinam (sem copiar)

| Referência | Como fazem | O que adotamos | O que evitamos |
|---|---|---|---|
| **OneBlock (Minecraft, modo AOneBlock / "OneBlock Online")** | Você começa em cima de **um único bloco** no vazio; tudo o que existe nasce dele. A ilha cresce porque o jogador constrói. | **Começar num quadrado só** e a ilha crescer em volta dele por compras. | Construir bloco a bloco à mão (lento demais para celular e para o público casual). |
| **Break and Steal an Egg / Steal an Egg** | Zona segura no centro com base, loja de picaretas, rastros e placares; zonas em sequência saindo dela, mais longe = mais raro. | Praça segura com barracas (Ferraria = "barraca de upar picareta"); caverna em sequência. | Traçado, nomes e arte deles; guardião e roubo. |
| **Grow a Garden** | Lote fixo por jogador; frente fixa virada para a área comum; expansão comprada com placa no lugar. | Lote reservado; frente para a praça; placa "Expandir" onde a terra vai aparecer. | Timer pago em Robux. |
| **Tycoons de Roblox (botões de construir)** | Cada compra faz uma parte da base aparecer com animação; o jogador vê a base "nascer". | Cada compra do tutorial faz quadrados subirem e encaixarem. | Dezenas de botões espalhados (no celular, tudo pelo HUD + 1 seta). |
| **Throw Food For Animals** | +2 lugares por melhoria. | +2 vagas por extrator (S05). | — |

Fontes no fim do documento.

---

## 3. Layout da ilha (tamanho normal)

![Ilha em quadrados](img/S04-ilha-layout.png)

*Desenho 1: ilha no tamanho normal (fim do tutorial). Tracejado = lote reservado para as expansões. Gerado por `img/S04-gerar-desenhos.py`.*

### 3.1 Grade

- **1 quadrado = 16 × 16 studs** [SUPOSIÇÃO]. Lote de **5 colunas × 8 linhas** (80 × 128 studs). Coluna 0 = meio.
- **Linha 0 (frente):** depósito · vitrine · **bloco** · cofre · placa de curtidas. A ponte sai da frente do quadrado do bloco.
- **Linha 1:** o **T** da esteira, de ponta a ponta.
- **Linhas 2–3:** E1/E2 e E3/E4. Colunas ±2 = esteira subindo; colunas ±1 = extratores; coluna 0 = **corredor livre**.
- **Linhas 4–5:** Expansão A (E5–E8). **Linhas 6–7:** Expansão B (E9–E12).

### 3.2 Leitura do esboço (CONFIRMADA v0.4)

1. O bloco (azul) fica embaixo. A esteira **sobe reta** e abre em **T**.
2. Cada braço do T vai até a borda e **sobe pela lateral**, por fora da coluna de extratores, até o último extrator daquele lado.
3. São **2 extratores de cada lado**, um em cima do outro, **virados para o centro**. O meio fica livre (dá para andar e ver as máquinas de frente).
4. Ao chegar no T, o servidor manda o bloco para o **lado com mais vaga livre**; ele sobe a lateral e para ao lado de um extrator, que o **puxa** quando fica livre (APROVADO v0.4; S05 v0.5).

### 3.3 Vagas

| Extratores | Vagas (4 no T + 2 por extrator) | + depósito 30 |
|---|---|---|
| 1 | 6 | 36 |
| 2 | 8 | 38 |
| 4 (normal) | 12 | 42 |
| 8 (Exp. A) | 20 | 50 |
| 12 (Exp. B) | 28 | 58 |

Mesma fórmula do S05 (`4 + 2 × extratores`). Comprar extrator monta a máquina e acende as 2 vagas ao lado dela na lateral.

---

## 4. Do quadrado ao tamanho normal (o crescimento que o tutorial ensina)

![Do quadrado ao tamanho normal](img/S04-ilha-evolucao.png)

*Desenho 2: passos 0 a 5 do tutorial e as duas expansões depois.*

### 4.1 Passos de construção — REFERÊNCIA para o S08 [tempos e preços SUPOSIÇÃO; tempo ativo acumulado]

> **Pendente (S08, thread própria):** o tutorial será planejado à parte. Já aprovado aqui: começar num quadrado, 45 % antes do 1º extrator, ilha isolada até a ponte e tamanho normal com 4 extratores. A ordem e o conteúdo exatos dos passos abaixo podem mudar no S08.

| Passo | Quando | O que você compra | O que aparece | O que ensina |
|---|---|---|---|---|
| **0 · Um quadrado** | 0 s | — | Só o quadrado do bloco, flutuando. Cerca baixa nas bordas. | Segurar para quebrar. Cada bloco paga **na hora** (10 % + venda rápida de 35 % = **45 %**, porque ainda não existe esteira; regra que já está no S05 §4.3). |
| **1 · 1º extrator** | ~20 s | Extrator 1 (~$30 ≈ 7 Terras) | A linha 1 (T) e a coluna esquerda sobem das nuvens; esteira e E1 montam. | O bloco quebrado **anda até a máquina** e passa a render **100 %**, devagar ("$3/s"). A diferença 45 % → 100 % é a lição. |
| — | ≤ 45 s | Picareta 2 (HUD) | — | Picareta = quebrar mais rápido (S02). |
| **2 · 2º extrator** | ~1–2 min | Extrator 2 | O resto da linha 2 e a coluna direita; E2 monta. | Mais máquinas = mais $/s e mais vagas. |
| **3 · Terreno da frente** | ~2–3 min | "Terreno" (1ª compra de terra) | Os 4 quadrados da linha 0: depósito, vitrine, cofre, placa. | Existe terra para comprar. O **depósito** aparece aqui: antes dele, esteira cheia = venda rápida direto. |
| **4 · Ponte** (+ broca) | ~3–5 min | Ponte | A ponte liga a ilha à **praça**: Ferraria, placares, outras ilhas, caverna. A **Broca 1** fica disponível (S02: 3–5 min). | O mundo fora da ilha. Antes disso, a ilha fica **isolada no céu** (fantasia one block) e tudo se compra pelo HUD. |
| **5 · Tamanho normal** | ~5–7 min | Extratores 3 e 4 | A linha 3; E3 e E4 montam. Ilha com 4 × 5 quadrados. | Fim do tutorial de construção. Aparece a placa da **Expansão A** como próxima meta (ainda cara). |

- Cada passo tem **uma seta no mundo** apontando onde a terra vai subir e **um botão pulsando** no HUD. Nada de texto longo (pilar 2). Roteiro fino no S08.
- **Comprar extrator 1 a 4 já constrói os quadrados** que ele precisa. Só o terreno da frente, a ponte e as expansões são compras "de terra".
- Ajustes que isso traz para o S05: 1º bloco no extrator em **~25 s** (antes ≤ 20 s); a partir do **5º** extrator precisa de terreno (antes 7º).

### 4.2 Depois do tutorial

| Expansão | Linhas | Abre | Quando aparece a placa | Quando costuma ser comprada |
|---|---|---|---|---|
| **A** | 4–5 | E5–E8 | Ao terminar o passo 5 | ~20–40 min [ECONOMY] |
| **B** | 6–7 | E9–E12 | Ao comprar o E8 | ~3–5 h [ECONOMY] |

Cada expansão faz as linhas subirem das nuvens atrás da ilha, e as duas laterais da esteira se esticam junto. As **ilhotas decorativas** grátis por bioma continuam (uma por virada de bioma, flutuando ao lado do lote).

**Rebirth (DECIDIDO v0.4):** a ilha volta ao **tamanho de fim de tutorial** (linhas 0–3, 4 extratores, com ponte e terreno da frente). As Expansões A e B e os extratores 5–12 precisam ser comprados de novo; o visual volta ao Prado. Não volta para um quadrado (não repete o tutorial). O resto do rebirth fica no S06.

### 4.3 Virada de bioma (sem mudança da v0.2)

Prado (grama) → Doce (biscoito) → Cristal (pedra azul) → Lava (rocha escura, lava decorativa) → Espaço (meteoro, estrelas). Onda de luz sai do bloco e os **quadrados viram um a um** de dentro para fora (combina com a ilha em grade). O jogador não é travado. Máquinas e esteira só trocam de cor.

---

## 5. Mapa do servidor

> **Substituída (05/12):** o mapa do servidor agora está em `S29-mapa-do-servidor.md` (v0.2 APROVADA): 6 lotes numa coluna, praça no meio, caverna à esquerda. O texto abaixo fica só como histórico.

![Mapa do servidor](img/S04-mapa-servidor.png)

*Desenho 3: 6 lotes de 80 × 128 lado a lado, 3 de cada lado da praça. Cada ilha mostra um estágio diferente, como seria num servidor real.*

| Peça | Proposta [SUPOSIÇÃO] |
|---|---|
| **Jogadores por servidor** | 6 (um lote cada). |
| **Lote** | 80 × 128 studs, reservado desde a entrada; a frente aponta para a praça. 48 studs de vazio entre lotes. |
| **Quem acabou de entrar** | Tem **só o quadrado** no meio da frente do lote, sem ponte. Os vizinhos veem o novato "começando do zero" (vitrine natural do progresso). |
| **Praça flutuante** | Zona segura com as barracas: **Ferraria** (picaretas, broca, estrelas), placares + meta do servidor, loja, torneio. Tudo também no HUD. |
| **Caverna** | Na ponta da praça: Prado → Doce → Cristal → Lava → Espaço, uma etapa por bioma, com portão por nível de picareta. Tremor manda todos para a praça. |
| **Chefão** | **Não tem área no mapa** (DECIDIDO v0.4). É uma variação rara de qualquer bloco, que nasce no bloco da sua ilha: 1 em 250 blocos, vida ×6, valor ×10, até 60 s para quebrar (aprovado 05/12; S01-S02 §3.7.2.1). |
| **Cair no vazio** | Volta ao próprio spawn em ~1 s, sem perder nada. No passo 0 a cerca baixa do quadrado evita a queda. |

**Visitas (sem mudança):** sem colisão entre jogadores, visitante só olha e curte, não mexe em nada do dono.

---

## 6. Celular e câmera (pilar 8)

- **Passo 0:** câmera mais perto, focada no quadrado e no bloco (nada mais para ver). A cada passo a câmera **se afasta um pouco** para enquadrar a ilha maior [VERIFICAR NO STUDIO: ajuste de zoom da câmera padrão].
- **Tamanho normal:** com o jogador no quadrado do bloco olhando para trás, o T, as laterais e E1–E4 cabem numa tela (ilha de 80 × 64 studs).
- Toda compra pelo HUD; a seta no mundo mostra **onde** a coisa vai aparecer. Prompts de toque só no cofre, nas placas de expansão e nas barracas [VERIFICAR NO STUDIO: `ProximityPrompt` com toque].
- StreamingEnabled ligado; lotes vizinhos e caverna entram e saem pela distância [VERIFICAR NO STUDIO].

---

## 7. Dados, rede e segurança (para o ARCHITECTURE)

- **Perfil:** `passoIlha` (0–5), `expansaoA`, `expansaoB` (sim/não), `biomasVistos`, `blocoRecorde`, `curtidasRecebidas`. A ilha é **reconstruída** a partir desses campos ao entrar. Posição do lote não é salva.
- **Remoto `construirIlha(passo)`**: passa pelo `Validate` (perfil carregado, passo = atual + 1, requisitos do passo, saldo). Idempotente: repetir o mesmo passo não cobra duas vezes. Extratores continuam pelo remoto do S05.
- Toda compra de construção passa pela função única de moeda com `LogEconomyEvent`.
- Ações de ilha conferem o dono no servidor; distância medida pelo `HumanoidRootPart`.

---

## 8. Telemetria

| Evento | Quando | Para quê |
|---|---|---|
| `LogOnboardingFunnelStepEvent` | cada passo 0→5 concluído | onde o novato para no tutorial de construção |
| `LogEconomyEvent` (sumidouro) | cada construção e expansão | preços |
| `LogProgressionEvent` | tamanho normal, Expansão A, Expansão B | tempo até cada marco |
| `LogCustomEvent("belt_side_idle")` | por sessão | efeito da regra "cada extrator puxa o do lado" |
| `LogCustomEvent("island_visit")` / `("island_like")` | visita / curtida | social |

---

## 9. Os 10 pilares neste sistema

| Pilar | Como S04 atende |
|---|---|
| 1. CTR | "Comecei num bloco no céu → olha minha ilha": a sequência do desenho 2 é a thumbnail e o vídeo; promessa fiel ao que se joga nos primeiros minutos. |
| 2. Primeiros 180 s | Primeira quebra em segundos, 1º extrator em ~20 s, cada compra faz a ilha crescer na tela; uma seta por vez, sem texto longo. |
| 3. Retenção | Minuto: quebrar e ver o bloco subir a lateral. Sessão: os 5 passos e a Picareta 2–3. Dias: Expansões A e B, biomas, caverna. |
| 4. Game feel | Quadrados subindo das nuvens e encaixando, máquina montando, câmera se afastando, onda de bioma virando os quadrados. |
| 5. Economia | Sumidouros pequenos e rápidos no tutorial; Expansões A/B como metas médias. 45 % antes da esteira mostra o valor do extrator. |
| 6. Social | Vizinhos veem o novato crescer; praça com barracas; chefão valioso entra no alerta de raro do servidor. |
| 7. Telemetria | Funil de onboarding por passo de construção. |
| 8. Mobile | Câmera acompanha o tamanho; tudo pelo HUD; ilha normal cabe numa tela. |
| 9. Segurança | Construção por passo, validada e idempotente; ilha reconstruída do perfil. |
| 10. Ética | Nada pago para construir; ponte e terreno com dinheiro do jogo. |

---

## 10. Perguntas

**Respondidas em 05/12 (v0.4):** 1 leitura do esboço ✔ · 2 extrator puxa o bloco ao lado ✔ · 3 tutorial → **thread própria (S08)** · 4 45 % antes do 1º extrator ✔ · 5 ilha isolada até a ponte ✔ · 6 normal com 4 extratores + Expansões A e B ✔ · 7 rebirth **volta ao tamanho de fim de tutorial** · 8 chefão vira **variação do bloco**, sem área. Os outros itens da pergunta 8 (Ferraria na praça e no HUD, depósito 30, 6 ilhas, visitas sem colisão, queda volta ao spawn) ficaram como proposto, sem objeção.

Nenhuma pergunta aberta neste sistema. Pendência: passos do tutorial no S08.

---

## 11. Auditoria de Riscos

1. **Retenção (FTUE) — tutorial de construção longo demais antes da diversão.** *Mitigação:* quebrar já paga desde o segundo 0; cada passo leva 20 s a 2 min; o 1º extrator chega em ~20 s; funil por passo (`LogOnboardingFunnelStepEvent`) mostra onde o novato sai; os passos 3 e 4 podem trocar de ordem se o funil pedir.
2. **Clareza — "por que meu bloco agora paga menos na hora?"** Com o extrator, o dinheiro na hora cai de 45 % para 10 %. *Mitigação:* o 1º extrator mostra "$3/s" e o total do bloco ("este bloco vai render $10") ao entrar na máquina; número total sobe em vez de cair.
3. **Mobile — câmera e quadrado pequeno no começo** (queda, câmera dentro do bloco). *Mitigação:* cerca baixa no quadrado; câmera ajustada por passo; queda volta ao quadrado em ~1 s; teste no Studio com celular emulado.
4. **Retenção — um lado da esteira parado enquanto o outro tem fila.** *Mitigação:* bloco novo vai para o lado com mais vaga; extratores comprados alternando lados; telemetria `belt_side_idle`; plano B: braço visual levando o bloco para a máquina livre do outro lado.
5. **Segurança — pular passo ou comprar duas vezes.** *Mitigação:* `construirIlha(passo)` só aceita o próximo passo, idempotente, saldo checado no servidor; ilha reconstruída do perfil ao entrar.
6. **Desempenho — 6 lotes de até 40 quadrados, 12 máquinas e 28 blocos cada.** *Mitigação:* quadrados como peças simples; pool dos blocos da esteira; StreamingEnabled; orçamento por lote no ARCHITECTURE.

---

## Fontes

- OneBlock (Minecraft) — começar num único bloco no vazio: https://www.minecraft.net/nb-no/article/oneblock-online
- Break and Steal an Egg — zona segura com base, picaretas, rastros e placares; zonas em sequência: https://www.breakandstealanegg.com/guide/break-and-steal-an-egg-guide
- Break and Steal an Egg — picaretas por Power e lojas na zona segura: https://bloxron.com/break-and-steal-an-egg/upgrades
- Steal an Egg — mapa estreito com biomas em sequência: https://allthings.how/steal-an-egg-beginner-guide-biomes-speed-and-pets-explained/
- Grow a Garden — lote fixo, frente fixa, expansão comprada: https://beebom.com/how-to-expand-plot-in-grow-a-garden-roblox
- Throw Food For Animals — +2 lugares por melhoria: https://bloxodes.com/articles/throw-food-for-animals-beginners-guide
- Base: `docs/GDD.md` v0.6, `docs/systems/S01-S02-bloco-e-ferramentas.md` v0.6, `docs/systems/S05-extratores.md` v0.4. Esboço das esteiras enviado pelo Guilherme em 05/12.
