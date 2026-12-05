# S08 — Tutorial (FTUE: do quadrado à ilha normal)

**Versão:** v0.1 — PROPOSTA (aguardando aprovação do Guilherme)
**Histórico:**
- v0.1 (05/12): primeiro aprofundamento do S08. Roteiro segundo a segundo dos primeiros ~7 min, do quadrado com o bloco até a ilha de 4 × 5 quadrados (passos de referência do S04 §4.1). Blocos do tutorial passam a ser **disparados por gatilho** (não mais "os 10 primeiros fixos"). Dicas só quando o jogador hesita. Funil de onboarding com 14 passos. 10 perguntas no fim.

> **Base (APROVADOS):** GDD v0.7, S01-S02 v0.7, S05 v0.5, S04 v0.4. Já decidido: começa num quadrado só (one block); 45 % do valor na hora antes do 1º extrator; ilha isolada até a ponte; tamanho normal = 4 × 5 quadrados e 4 extratores; **rebirth volta a ilha ao tamanho de fim de tutorial** (não repete o tutorial); celular primeiro; casual.
> **Visão do Guilherme:** fiel ao one block. Você quebra o bloco, ele rende dinheiro, e o tutorial ensina a comprar as melhorias que fazem a ilha crescer até o tamanho normal.
> Preços e tempos aqui são **[SUPOSIÇÃO]** só para provar que o ritmo fecha; os números finais saem do `ECONOMY.md` (simulação no Lune). Nenhum código.

---

## 1. Resumo em 5 linhas

1. Você aparece **em pé num quadrado flutuando, ao lado do bloco**. Uma mão animada mostra "segure". Em ~2 s o primeiro bloco quebra e o dinheiro voa para o HUD.
2. O tutorial **é a própria construção da ilha**: cada compra faz quadrados subirem das nuvens. Ordem: Extrator 1 (~20 s) → Picareta 2 (~45 s) → Extrator 2 (~1 min 15) → Terreno da frente (~2 min) → Broca (~3 min) → Ponte (~4 min) → Extratores 3 e 4 (~5–7 min).
3. **Uma seta por vez**, sempre apontando a próxima compra; no máximo **4 palavras** na tela. Dica extra só se o jogador ficar parado **8 s**. Nada trava: dá para ignorar a seta e continuar quebrando.
4. Os blocos do começo são **roteirizados por gatilho**: os 6 primeiros pagam o Extrator 1; um bloco com cadeado aparece quando falta pouco para a Picareta 2; o **primeiro Lendário** aparece como desafio depois do Extrator 2.
5. Fim: festa curta "Ilha completa!", câmera mostra a ilha inteira, **1 Bloco salvo de presente** e a placa da Expansão A aparece como próxima meta. As missões (S09) assumem dali em diante.

---

## 2. O que as referências ensinam (sem copiar)

| Referência | Como fazem | O que adotamos | O que evitamos |
|---|---|---|---|
| **Roblox Creator Docs — Onboarding e técnicas de onboarding** | Setas, brilho e contorno em vez de texto; dica fica na tela até o passo ser feito; **dica só para quem hesita**, com atraso medido no playtest (ex.: quase todos agem em 10 s → dica aos 11 s); cada dica só na primeira vez; ensinar o resto **no contexto**, quando o jogador encontra; texto mínimo (ajuda criança e tradução); terminar com um **momento de alegria** e metas curtas/médias/longas visíveis. | Tudo isso vira regra (§3). Atraso da dica de 8 s com A/B. Festa no fim + placa da Expansão A. | Tutorial longo explicando sistemas que só aparecem depois. |
| **Roblox Creator Docs — Funnel events** | `LogOnboardingFunnelStepEvent(player, step, name)` só no servidor; só a **primeira** vez de cada passo conta; **pular um passo completa os anteriores**; passo 1 no `PlayerAdded`. | Funil de 14 passos **estritamente em ordem** (§8); coisas que podem acontecer fora de ordem vão em `LogCustomEvent`. | Mandar passo vindo do cliente sem checar. |
| **Grow a Garden** | Começa com 20 de dinheiro = exatamente 2 sementes; uma **faixa no topo** diz o próximo passo ("Fale com o Sam!"); medalha "Sua primeira cenoura!"; o loop inteiro (comprar → plantar → colher → vender) roda nos primeiros minutos. | Os primeiros blocos pagam **exatamente** a primeira compra; uma instrução curta por vez; pequenas medalhas de "primeira vez". | Andar até vendedores (aqui tudo pelo HUD; a praça só depois da ponte). |
| **OneBlock / AOneBlock (Minecraft)** | Blocos **fixos** em posições garantidas da fase; você começa num bloco no vazio. | Blocos roteirizados, mas por **gatilho** (saldo, compra) em vez de posição fixa, para casar com o ritmo de cada jogador. | Fase só por contagem. |
| **Tycoons de Roblox (botões de construir)** | Cada compra faz uma parte da base aparecer com animação; a próxima compra fica sempre visível. | Quadrados subindo das nuvens; botão "Construir" sempre com a próxima compra e barra de progresso do dinheiro. | Dezenas de botões espalhados no chão. |
| **Mining Simulator 2 / Pickaxe Tycoon** (GDD §2) | Críticas: começo lento e UI ruim no celular. | Primeira quebra em ~2 s, primeira compra em ~20 s, tudo no polegar. | Começo lento. |

Fontes no fim do documento.

---

## 3. Regras do tutorial (valem para todos os passos)

1. **Uma coisa por vez.** Só existe **uma** seta no mundo e **um** botão pulsando no HUD. Tudo o resto fica quieto.
2. **Mostrar, não escrever.** Máximo **4 palavras** por instrução ("Segure o bloco!", "Construa o extrator"). Ícones e a mão animada fazem o resto. Todas as frases na tabela de localização.
3. **Dica só para quem hesita.** Se o jogador não fizer a ação esperada em **8 s** [SUPOSIÇÃO, A/B 8 × 12 s], a seta pisca e a mão animada aparece. Aos **20 s**, aparece a frase curta. Cada dica só na primeira vez.
4. **Nada trava.** O jogador pode ignorar a seta e continuar quebrando; o dinheiro acumula e a seta continua lá. Não existem telas que pausam o jogo nem botões "Próximo".
5. **Primeira vitória cedo.** 1ª quebra em ~2 s, 1ª compra em ~20 s, Picareta 2 antes de 60 s (pilar 2).
6. **A ilha é a recompensa.** Toda compra do tutorial termina com algo **subindo das nuvens** e a câmera se afastando um pouco (S04 §6).
7. **Uma camada de aleatoriedade por vez** (risco 5 do S01-S02): cor da raridade → cadeado → etiqueta Arriscado → tamanho. Material, peso em kg, chefão e golpe de sorte **não aparecem** no tutorial.
8. **Sem Robux no caminho.** Botão de loja Robux escondido até o fim do tutorial; nenhuma oferta paga nos primeiros ~7 min (pilar 10).
9. **Tudo pelo HUD.** Até a ponte, a ilha está isolada, então toda compra é pelo botão "Construir" ou "Ferraria" do HUD. A seta no mundo só mostra **onde** a coisa vai aparecer.

---

## 4. Roteiro segundo a segundo [tempos e preços SUPOSIÇÃO]

Base dos números (S01-S02, S05): Terra/Areia $10, Grama $20, Pedra $50, Lendário do Prado $400. Picareta 1 quebra Comum em 1,5 s; intervalo entre blocos 0,4 s; com a reação do jogador, **~2 s por Comum**. Antes do Extrator 1 cada bloco paga **45 %** na hora (Terra = $4,50). Depois, **10 %** na hora + extrator a **$3/s**.

### 4.1 Linha do tempo

| Tempo | Etapa | O que o jogador vê | O que aprende | Seta / HUD |
|---|---|---|---|---|
| **0 s** | Spawn | Em pé no **quadrado** flutuando, ao lado do bloco de Terra. Câmera perto. Ao longe, nuvens e outras ilhas (vizinhos). Cerca baixa nas bordas. | "Estou num bloco no céu." | Mão animada sobre o bloco: **"Segure o bloco!"** (a única dica que aparece sem esperar 8 s, porque é o verbo do jogo). HUD só com o **dinheiro**. |
| **~2 s** | 1ª quebra | Rachaduras em 4 estágios, o bloco estoura, **"+$4,50"** voa até o dinheiro. Próximo bloco cai de cima e quica. | Segurar = quebrar = dinheiro. | Mão some. |
| **~6 s** | Meta visível | Aparece o botão **"Construir"** no HUD com o ícone do extrator e uma **barra enchendo**: "$9 / $30". | Existe algo para comprar e falta pouco. | Barra cresce a cada bloco. |
| **~10 s** | 1ª cor | O 5º bloco é uma **Grama** (borda verde) e paga **+$9**. Texto curto: "Vale o dobro!" | Cor = raridade = valor. | — |
| **~14 s** | Dinheiro fechado | 6º bloco → saldo **$31,50**. O botão "Construir" pulsa e uma **seta no mundo** aponta para trás do bloco, onde a esteira vai subir. | — | **"Construa o extrator"** |
| **~20 s** | **Passo 1 · Extrator 1** | A linha do T e a coluna esquerda **sobem das nuvens** e encaixam (2 s); esteira e E1 montam; câmera recua um pouco. Som de "obra concluída". | A ilha cresce comprando. | Seta some. |
| **~22 s** | Esteira | O próximo bloco quebrado paga só **"+$1"**, mas logo em seguida **encolhe, cai na esteira e anda até a máquina**. Em cima dele: **"$10"**. O extrator acende: **"$3/s"**, números subindo. | Bloco vai para a máquina e rende o valor **inteiro**, aos poucos. | Seta curta acompanha o 1º bloco até a máquina (só uma vez). |
| **~25 s** | 1ª extração | O 1º bloco termina na máquina. Medalha pequena: **"Primeira extração!"** | 45 % na hora × 100 % na máquina. | — |
| **~35 s** | Cadeado | Quando o saldo passa de **60 %** do preço da Picareta 2, cai uma **Pedra** com **cadeado**: gira 3 s em vitrine, "Picareta 2" escrito no cadeado, e some. Aparece o botão **"Ferraria"** no HUD, com a Picareta 2 e a barra "$60 / $90". | Alguns blocos pedem picareta melhor. | Botão Ferraria pulsa. |
| **~45 s** | **Picareta 2** | Compra no HUD; a picareta nova brilha na mão do personagem. **O próximo bloco é uma Pedra garantida**, agora sem cadeado, etiqueta **Fácil**: quebra em 4 s e vale $50. Medalha "Agora você quebra Pedra!" | Picareta nova = quebra o que antes não dava, e mais rápido. | — |
| **~1 min 15** | **Passo 2 · Extrator 2** | O botão "Construir" já mostra o Extrator 2 ($150). Ao comprar, o resto da linha 2 e a coluna direita sobem; E2 monta do outro lado. Os blocos passam a ir para os **dois lados**. | Mais máquinas = mais $/s. HUD mostra "Sua ilha: $6/s". | **"Mais um extrator"** |
| **~1 min 35** | **1º Lendário** | 20 s depois do Extrator 2 cai um **Bloco Arco-celeste** (Lendário, dourado), etiqueta **Arriscado** (amarela). Ele dá 3 s para você começar; o anel do tempo aparece bem visível. Se quebrar: **"+$40"** e um bloco dourado subindo a esteira com **"$400"** em cima. | Etiqueta Arriscado: dá para tentar; o anel é o tempo. | Mão animada só se não começar em 2 s. Se o jogador deixar passar, ele volta **uma vez** 60 s depois. |
| **~1 min 50** | Esteira cheia (contexto) | Com 2 extratores e a Picareta 2, a esteira enche. Blocos que não cabem viram **"+$3,50 venda rápida"** (aviso pequeno). | Falta espaço. | Prepara o próximo passo. |
| **~2 min** | **Passo 3 · Terreno da frente** | Botão "Construir" mostra **Terreno** ($250) com o ícone do depósito. Ao comprar, os 4 quadrados da linha da frente sobem: **depósito** ("0/30"), vitrine, cofre e placa. | O depósito guarda o que não cabe. | Seta aponta onde o depósito vai nascer. |
| **~2 min 30** | Tamanho (contexto) | Cai uma **Terra Grande** (1,4× maior), etiqueta Fácil, vale $25. Medalha "Bloco Grande!" | Bloco maior vale mais. | — |
| **~3 min** | **Passo 3b · Broca 1** | Na Ferraria do HUD aparece a **Broca 1** ($400). Ao comprar, a broca monta **ao lado do bloco** e começa a furar sozinha. Texto: "Ela quebra sozinha!" | A ilha trabalha sem você (prepara a ponte e o offline). | Seta para o lugar da broca. |
| **~4 min** | **Passo 4 · Ponte** | Botão "Construir" mostra a **Ponte** ($600). Ao comprar, a ponte **se estende** da frente da ilha até a **praça**: a névoa some e aparecem Ferraria, placares, as outras ilhas, a entrada da caverna. | Existe um mundo fora da ilha; a broca e os extratores continuam trabalhando quando você sai. | Seta para a praça por **10 s**, depois some. Não obriga a ir. |
| **~5 min** | **Passo 5a · Extrator 3** | Linha 3 sobe; E3 monta. HUD "Sua ilha: $9/s". | — | **"Mais um extrator"** |
| **~6–7 min** | **Passo 5b · Extrator 4 → Ilha completa** | E4 monta. **Festa curta (≤ 3 s):** confete, música, a câmera sobe e mostra a ilha inteira de 4 × 5. Faixa: **"Ilha completa!"**. Presente: **1 Bloco salvo**. A placa da **Expansão A** sobe atrás da ilha (cara, com preço visível). | O tamanho normal; a próxima meta grande. | A seta vira o painel de **missões** (S09). |

### 4.2 Conta rápida do dinheiro (prova de que o ritmo fecha) [SUPOSIÇÃO]

| Compra | Preço | Renda média antes dela | Tempo para juntar | Chega em |
|---|---|---|---|---|
| Extrator 1 | $30 | $4,50 a cada ~2 s | ~14 s + animação | ~20 s |
| Picareta 2 | $90 | ~$4/s (extrator $3/s + $1 na hora + venda rápida) | ~25 s | ~45 s |
| Extrator 2 | $150 | ~$5,5/s (picareta 2 dobra a quebra; muita venda rápida) | ~27 s | ~1 min 15 |
| Terreno | $250 | ~$8/s (+ o Lendário, se quebrar) | ~30–45 s | ~2 min |
| Broca 1 | $400 | ~$7,5/s (sem mais venda rápida: o excesso vai para o depósito) | ~55 s | ~3 min |
| Ponte | $600 | ~$8/s (+ broca) | ~75 s | ~4 min |
| Extrator 3 | $700 | ~$9/s | ~75 s | ~5 min |
| Extrator 4 | $1.000 | ~$11/s | ~90 s | ~6 min 30 |

- Total do tutorial: **~$3.220** em ~6 min 30. A **Picareta 3** (S02: ~5 min) e as primeiras **estrelas** cabem no meio sem atrapalhar: quem compra a Picareta 3 atrasa a ilha ~1 min, mas ganha mais rápido depois.
- Esses preços **mudam** o que o S04 §4.1 e o S05 tinham como "~$30 ≈ 7 Terras" só no detalhe (6 blocos com a Grama). O resto bate com os marcos aprovados.

---

## 5. Blocos roteirizados por gatilho (muda S01-S02 §3.4 item 5)

O S01-S02 dizia "os 10 primeiros blocos da conta são fixos". Na prática, o bloco certo depende de **quanto dinheiro** o jogador tem e do **que ele já comprou**, então proponho trocar por **gatilhos**. Tudo decidido no servidor; o cliente nunca sabe o próximo bloco antes.

| # | Gatilho | Bloco forçado | Para quê |
|---|---|---|---|
| R1–R6 | Blocos 1 a 6 da conta | Terra, Terra, Areia, Terra, **Grama**, Areia (todos Normais, peso 1,0) | Pagar **exatamente** o Extrator 1 ($31,50) e mostrar a primeira cor. |
| R7 | Saldo ≥ 60 % do preço da Picareta 2 e ainda com Picareta 1 | **Pedra Normal** → Impossível (cadeado) | Mostrar o cadeado e apontar a Ferraria. |
| R8 | Logo depois de comprar a Picareta 2 | **Pedra Normal** (agora Fácil) | Recompensa imediata da picareta nova. |
| R9 | 20 s depois do Extrator 2 | **Bloco Arco-celeste** (Lendário, Normal, peso 1,0) → **Arriscado** | Primeiro "uau" e a etiqueta amarela. Repete **uma vez** 60 s depois se o jogador não tentar. |
| R10 | 30 s depois do Terreno | **Terra Grande** | Mostrar tamanho. |

**Entre os roteirizados (até o fim do tutorial),** o sorteio normal do Prado roda com um **filtro**:
- só blocos **Fáceis** (nenhum Impossível nem Arriscado além de R7 e R9);
- tamanho só Pequeno/Normal (o Grande só em R10); peso fixo 1,0 (o kg só aparece depois);
- **sem material** (Prata, Ouro...), **sem chefão**, sem blocos do próximo bioma;
- o **anti-seca** do S01 não conta durante o tutorial.

[SUPOSIÇÃO a confirmar na simulação do Lune] O R9 com Picareta 2 precisa dar etiqueta **Arriscado** pela tabela normal e chance real ≥ 75 % (peso 1,0 ajuda). Se a tabela der Fácil ou Muito arriscado, troca-se o bloco (ex.: Lendário Pequeno), mas a etiqueta mostrada **sempre** é a verdadeira.

Depois do tutorial o filtro sai e o sorteio fica 100 % normal (S01 §3.4).

---

## 6. O que fica para depois (ensinado no contexto, fora do tutorial)

| Coisa | Quando é ensinada | Como |
|---|---|---|
| **Estrelas** (S25) | Primeira vez que o jogador tem dinheiro para 1 estrela mas não para a próxima ferramenta, depois do tutorial | Estrela brilha no botão Ferraria + "Melhore sua picareta". |
| **Dano dos extratores** | Primeira vez que todas as máquinas estão ocupadas e a esteira cheia por 30 s | Ícone de "+$/s" pulsa no painel dos extratores. |
| **Bloco sumindo** | Primeira vez que um bloco some porque o jogador parou de segurar | O anel pisca + "Segure antes de acabar!" (uma vez). |
| **Cofre** | Primeira volta depois de ficar fora (S05 §7.1) | Tela "Enquanto você estava fora" e o cofre brilhando. |
| **Material, peso em kg, chefão, golpe de sorte** | Quando aparecem a primeira vez depois do tutorial | Medalha de primeira vez + 1 linha ("Ouro! Vale 5×"). |
| **Bloco salvo** | Primeiro Arriscado que aparece com o presente na mochila | Botão "Salvar bloco" pulsa ao lado da etiqueta. |
| **Caverna** (S28) | Pelas missões (S09), quando a 1ª etapa abre | Seta da missão até a entrada. |
| **Tremor** | Primeiro tremor **depois** do tutorial | Faixa "Tremor! Extratores ×2". Durante o tutorial o tremor acontece (o novato ganha o ×2), mas só com uma faixa pequena, sem explicação. |
| **Visitar/curtir ilhas, placares, meta do servidor** | Pelas missões (S09) | — |
| **Rebirth** | S06 | Ver §7. |

---

## 7. Casos especiais

- **Saiu no meio e voltou:** o perfil guarda o passo (S04 `passoIlha`) e o estado do roteiro (§9). A ilha é reconstruída no passo onde parou e a seta volta para a próxima compra. Blocos roteirizados que já saíram não repetem.
- **Dinheiro offline antes do cofre existir (antes do Terreno):** [proposta] vai **direto para a carteira**, com a mesma tela curta de "Enquanto você estava fora". Na prática quase não acontece: sem broca, só o estoque da esteira rende (máx. 8 blocos).
- **Rebirth:** **não repete o tutorial**. A ilha volta ao tamanho de fim de tutorial (S04 v0.4) e nada do roteiro roda de novo. Qualquer guia do rebirth fica no S06.
- **Jogador experiente / pular:** [proposta] **sem botão "Pular"**. Como o tutorial é só comprar a ilha com dinheiro do jogo e nada trava, quem já sabe só ignora a seta. Opção em Configurações (S21): "Esconder dicas".
- **Caiu do quadrado:** cerca baixa evita; se cair, volta ao quadrado em ~1 s (S04).
- **Parado (AFK) no tutorial:** nada acontece de ruim; antes da broca a ilha não quebra sozinha. A dica de 8 s aparece uma vez, depois fica só a seta.
- **Anúncios de outros jogadores** (alerta de raro, meta do servidor): até a ponte, viram faixa pequena **sem som**, para não competir com a seta.
- **Celular pequeno / tela vertical:** a seta no mundo tem um gêmeo na borda da tela quando o alvo está fora da câmera. Botões do tutorial na zona do polegar (canto inferior direito), nunca em cima do botão "Quebrar".

---

## 8. Telemetria (funil de onboarding)

Tudo no servidor. `LogOnboardingFunnelStepEvent` **só com passos que acontecem sempre na mesma ordem** (porque pular um passo completa os anteriores e só a primeira vez conta).

| Passo | Nome | Quando é registrado | Meta de chegada [SUPOSIÇÃO] |
|---|---|---|---|
| 1 | `entrou` | `PlayerAdded`, conta nova | 100 % |
| 2 | `primeira_quebra` | 1º bloco quebrado | ≥ 95 % |
| 3 | `extrator_1` | compra confirmada | ≥ 85 % |
| 4 | `primeira_extracao` | 1º bloco termina no extrator | ≥ 83 % |
| 5 | `picareta_2` | compra confirmada | ≥ 75 % |
| 6 | `extrator_2` | compra | ≥ 70 % |
| 7 | `terreno` | compra | ≥ 62 % |
| 8 | `broca_1` | compra | ≥ 58 % |
| 9 | `ponte` | compra | ≥ 55 % |
| 10 | `extrator_3` | compra | ≥ 50 % |
| 11 | `ilha_completa` | compra do Extrator 4 | ≥ 45 % |
| 12 | `primeira_compra_pos` | 1ª compra depois do tutorial (estrela, dano, Picareta 3...) | ≥ 40 % |
| 13 | `expansao_a` | compra | — (meta do ECONOMY) |
| 14 | `segunda_sessao` | volta em outra sessão | D1 |

**Fora de ordem → `LogCustomEvent`:** `tut_cadeado_visto`, `tut_lendario_tentou` / `tut_lendario_quebrou`, `tut_dica_mostrada` (com o passo), `tut_tempo_passo` (segundos em cada passo), `tut_picareta_antes_extrator` (se alguém inverter).
**Experiments + Configs (pilar 7):** atraso da dica (8 × 12 s), preço do Extrator 1 ($30 × $25), ordem Terreno ↔ Broca, Lendário R9 ligado × desligado.
A meta de chegada final (45 %) é chute; a referência real vem do painel depois do lançamento. O passo com a **maior queda** é o primeiro a ajustar (recomendação da própria doc de funis).

---

## 9. Dados, rede e segurança (para o ARCHITECTURE)

- **Perfil** (ProfileStore, migração versionada): `tutorial = { roteiroFeito: conjunto de R1..R10, dicasVistas: conjunto de ids, concluidoEm: horário do servidor | nil }`. O passo de construção continua em `passoIlha` (S04). Nada disso volta no rebirth.
- **Sem remoto novo de ganho.** As compras usam os remotos que já existem (`construirIlha(passo)` do S04, compra de picareta/broca do S02, extrator do S05), todos pelo `Validate`. O servidor é quem decide o próximo bloco roteirizado.
- **Dicas são só visuais:** o cliente recebe do servidor o passo atual (atributo no jogador ou evento Blink/Zap) e desenha seta/mão. Fechar ou ignorar uma dica não manda nada que dê dinheiro.
- **Funil:** número do passo vem só do servidor, conferido contra o máximo (14).
- **StreamingEnabled:** a seta procura o alvo com `WaitForChild()` e um atributo `TutorialAlvo` nos lugares da ilha; não roda de novo quando a parte entra no stream [VERIFICAR NO STUDIO].
- **APIs a confirmar:** `AnalyticsService:LogOnboardingFunnelStepEvent` (assinatura confirmada na doc oficial; só funciona em jogo publicado, não no Studio); `Beam` ou `Highlight` para seta/contorno no celular (custo de desempenho) [VERIFICAR NO STUDIO]; Input Action System para o gesto de segurar (S02 §4.4).

---

## 10. Os 10 pilares neste sistema

| Pilar | Como o S08 atende |
|---|---|
| 1. CTR | A promessa "um bloco no céu → uma ilha" é **exatamente** os primeiros 7 min; thumbnail e vídeo podem ser gravados do próprio tutorial, sem enganar. |
| 2. Primeiros 180 s | Até 60 s: 1ª quebra (~2 s), Extrator 1 (~20 s), 1ª extração (~25 s), Picareta 2 (~45 s). 61–180 s: Extrator 2, 1º Lendário, Terreno, Broca. Sem texto longo, dica só com hesitação de 8 s. |
| 3. Retenção | Minuto: quebrar e ver o bloco andar. Sessão: 6 compras que fazem a ilha crescer. Depois: Expansão A visível, missões, broca e cofre puxam a volta (D1). |
| 4. Game feel | Quadrados subindo das nuvens, câmera se afastando por passo, números voando, festa curta no fim. Tudo no cliente. |
| 5. Economia | Sumidouros pequenos e rápidos ($30 a $1.000); primeiros blocos pagam exatamente a 1ª compra; sem dinheiro de graça no começo (o presente final é um item, não moeda). |
| 6. Social | Vizinhos visíveis desde o spawn; a ponte abre a praça; anúncios de outros só sem som até a ponte (não competem com a seta). |
| 7. Telemetria | Funil de 11 passos até "ilha completa" + 3 depois; eventos fora de ordem separados; A/B nos pontos mais sensíveis. |
| 8. Mobile | Segurar com o polegar; seta com gêmeo na borda da tela; botões fora do "Quebrar"; câmera ajustada por passo. |
| 9. Segurança | Nenhum remoto novo de ganho; blocos roteirizados decididos no servidor; passo do funil validado. |
| 10. Ética | Zero ofertas Robux até a ilha completa; nenhum contador de tempo nem pressão; dicas podem ser escondidas. |

---

## 11. Mudanças que este documento pede em outros (só se aprovado)

- **S01-S02 §3.4 item 5:** "10 primeiros blocos fixos" → **blocos roteirizados por gatilho (S08 §5)** + filtro do tutorial. Vira S01-S02 v0.8.
- **S04 §4.1:** a **Broca 1** sai do passo 4 (ponte) e vira o **passo 3b**, antes da ponte. Preços de referência atualizados com os da §4.2. Vira S04 v0.5.
- **GDD §5.2 (S08):** resumo aprovado entra no índice.

---

## 12. Perguntas (com a minha proposta em cada uma)

1. **Ordem das compras:** Extrator 1 (~20 s) → Picareta 2 (~45 s) → Extrator 2 → Terreno → Broca → Ponte → Extratores 3 e 4. **Proposta:** essa ordem. O extrator vem antes da picareta porque é o que faz a ilha crescer (sua visão de one block); a picareta logo depois mantém a primeira melhoria antes de 60 s.
2. **Blocos roteirizados por gatilho** (§5) em vez de "os 10 primeiros fixos". **Proposta:** sim; garante que o cadeado aparece quando o jogador já quase pode comprar a picareta, e não antes.
3. **Primeiro Lendário roteirizado** (~1 min 35, Arriscado, vale $400). **Proposta:** sim, com uma segunda chance 60 s depois se o jogador ignorar. É o primeiro "uau" e ensina a etiqueta amarela. Risco: adianta um pouco a economia (já está na conta da §4.2).
4. **Broca antes da ponte** (passo 3b). **Proposta:** sim. A broca ensina "a ilha trabalha sem você", e logo depois a ponte deixa você sair da ilha. Muda o S04 v0.4 (a broca estava junto com a ponte).
5. **HUD aparecendo aos poucos:** no começo só o dinheiro; "Construir" aos ~6 s; "Ferraria" no cadeado; o resto (missões, loja, configurações) no fim. **Proposta:** sim. Exceção: o botão de configurações fica sempre num canto pequeno.
6. **Loja Robux escondida até a ilha completa** (~7 min). **Proposta:** sim (pilar 10 e foco). Nenhuma oferta paga antes disso.
7. **Sem botão "Pular tutorial";** quem já sabe só ignora a seta, e existe "Esconder dicas" nas configurações. **Proposta:** sim, porque nada no tutorial trava o jogador.
8. **Presente de fim de tutorial:** 1 **Bloco salvo** + festa curta + placa da Expansão A. **Proposta:** sim. É item (não dinheiro), apresenta um sistema novo e não mexe na economia.
9. **Chefão desligado durante o tutorial;** depois, **um chefão garantido e Fácil** entre o 60º e o 120º bloco após a ilha completa (~5–10 min), e então volta ao 1 em 250. **Proposta:** sim; um chefão logo depois do tutorial é um gancho forte para a primeira sessão e para o D1.
10. **Dinheiro offline antes do cofre existir:** vai direto para a carteira, com a tela "Enquanto você estava fora". **Proposta:** sim (quase não acontece, porque antes do Terreno não há broca).

---

## 13. Auditoria de Riscos

1. **Retenção — o jogador sai antes do Extrator 1** (os primeiros 20 s decidem tudo). *Mitigação:* mão "Segure o bloco!" já no spawn; 1ª quebra em ~2 s; barra "Construir $9/$30" desde ~6 s mostra que falta pouco; R1–R6 pagam o extrator **exatamente** no 6º bloco; funil passos 2 e 3 medem a queda; A/B no preço ($25 × $30).
2. **Clareza — "por que agora o bloco paga menos?"** (45 % → 10 % depois do extrator, já apontado no S04). *Mitigação:* o 1º bloco depois da compra mostra **"$10"** em cima dele e é seguido por uma seta até a máquina; "$3/s" subindo; medalha "Primeira extração!" no fim. Se o funil mostrar queda entre os passos 3 e 4, testar mostrar "+$1 agora · +$10 na máquina" lado a lado.
3. **Retenção — o meio do tutorial fica lento** (2 a 5 min, compras de $250 a $700). *Mitigação:* entre as compras grandes há momentos roteirizados (Lendário, Grande, esteira cheia); a Picareta 3 e estrelas cabem no meio; `tut_tempo_passo` mostra o passo que demora; preços em Configs para ajustar sem atualização.
4. **Mobile — seta e mão escondidas na tela pequena** ou em cima do botão "Quebrar". *Mitigação:* seta gêmea na borda quando o alvo sai da câmera; zona do polegar reservada; câmera recua por passo; teste no Studio com celular emulado (vertical e horizontal) como critério de pronto da fatia.
5. **Economia — o Lendário roteirizado (ou quem pula a picareta) desequilibra o ritmo.** *Mitigação:* o Lendário vale $400 e já está na conta da §4.2 (adianta ~30 s); o filtro do tutorial impede material e chefão; todos os preços em constantes centralizadas e simulados no Lune pelo ECONOMY antes de codar.
6. **Segurança — forçar blocos roteirizados ou repetir o funil.** *Mitigação:* roteiro decidido no servidor com `roteiroFeito` no perfil (cada R só uma vez); nenhum remoto novo de ganho; passo do funil só do servidor e conferido; compras pelos remotos já validados.

---

## Fontes

- Roblox Creator Docs — Onboarding: https://create.roblox.com/docs/production/game-design/onboarding
- Roblox Creator Docs — Técnicas de onboarding (setas, dicas com atraso, texto mínimo, divulgação progressiva): https://create.roblox.com/docs/production/game-design/onboarding-techniques
- Roblox Creator Docs — Funnel events (`LogOnboardingFunnelStepEvent`, regras de passos): https://create.roblox.com/docs/production/analytics/funnel-events
- Grow a Garden — começo com 20 de dinheiro, faixa de instrução no topo, primeiros passos: https://allthings.how/how-to-play-grow-a-garden-beginners/
- OneBlock / blocos fixos do AOneBlock e tycoons de botões: ver fontes do S01-S02 e do S04.
- Base: `docs/GDD.md` v0.7, `docs/systems/S01-S02-bloco-e-ferramentas.md` v0.7, `docs/systems/S05-extratores.md` v0.5, `docs/systems/S04-ilha-e-expansao.md` v0.4.
