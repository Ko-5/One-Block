# S05 — Extratores (+ S23 Depósito)

**Versão:** v0.6 — APROVADA em 05/12 (ajustes vindos do ECONOMY v0.2)
**Histórico:**
- v0.6 (05/12): ECONOMY v0.2 aprovado. **Broca offline passa de 50 % para 25 %** (a simulação mostrou o casual ganhando ~4× mais fora do que jogando; 25 % fica no alvo de 20–40 % da §10). **Degraus de dano** por bioma: +$1, +$4, +$20, +$140, +$1.000 (4 níveis por bioma, 20 no total), no lugar do exemplo ×8 da §4.1. Preços finais: ECONOMY §6.4 e §6.5. Onde este documento ainda diz 50 % ou +$8/+$64, vale o ECONOMY.
- v0.5 (05/12): respostas do Guilherme no S04. **Traçado da esteira** (esboço dele): sobe reta do bloco, abre em T e cada braço sobe pela lateral, por fora da coluna de extratores. **Cada extrator puxa o bloco que está ao lado dele** (antes: o primeiro da fila inteira entrava no primeiro extrator livre); o servidor manda cada bloco novo para o lado com mais vaga. Vagas = `4 + 2 × extratores` confirmado (C3 fechada). Terreno exigido a partir do **5º** extrator (antes 7º). 1º bloco no extrator em **~25 s** (ilha começa num quadrado só). **Rebirth:** a ilha volta ao tamanho de fim de tutorial, então a quantidade volta a **4 extratores**.
- v0.4 (05/12): Guilherme explicou o **dano**: é a capacidade do extrator de tirar **dinheiro por segundo** do bloco (ex.: $10/s → $20/s → $30/s). Sai a "vida de extração" por raridade/tamanho/material; agora `tempo = valor ÷ dano`. Simulação refeita.
- v0.3 (05/12): confirmações do Guilherme. **Depósito existe, mas sem upgrade**: tamanho fixo (30 lugares [SUPOSIÇÃO]). Broca offline a **50 % com teto de 8 h** aprovada. Tamanho da esteira fica para o **layout do mapa (S04)**. Sobram 2 melhorias: dano e quantidade.
- v0.2 (05/12): respostas do Guilherme. **Esteira** liga o bloco aos extratores; os blocos andam nela até chegar num extrator. Extrator tem 2 upgrades: **dano** (antes "velocidade") e **quantidade**; **mais extratores = esteira maior**. Ordem **por chegada** (P2: não ao "mais valioso primeiro"). Reserva cheia troca o mais barato com **venda rápida de 35 %** (P3). Dinheiro online direto na carteira, offline no Cofre (P4). Dano vale para todos (P5). Tremor só ×2 (P6). Offline sem teto pelo estoque **e a broca continua quebrando offline, mais devagar** (P7, nova seção 7.2). Números de partida aprovados (P8).
- v0.1 (05/12): primeiro aprofundamento de S05 e S23. Todos os números são [SUPOSIÇÃO] e ficam centralizados para ajuste no playtest e no `ECONOMY.md`.

> **Base:** GDD v0.6 (APROVADO como índice) e S01-S02 v0.6 (APROVADO). Decidido antes: quebrar dá pouco dinheiro na hora e o bloco vai para os extratores; quantidade de extratores é upgrade; fila cheia vai para um **depósito limitado**; o **tremor** acelera os extratores; **sem criaturas/pets**. O valor do bloco vem de raridade, tamanho, peso oculto e material (S01 §3.7).
> Fora deste documento: desgaste/quebra da picareta (pendência do S01-S02), visual da ilha e posição das máquinas (S04), caverna e ciclo do tremor (S28), rebirth (S06), preços finais (ECONOMY).
> Nenhum código.

---

## 1. Resumo em 5 linhas

1. Quebrou um bloco: você ganha **10 % do valor na hora** e o bloco cai na **esteira**, que leva do bloco central até os extratores.
2. Os blocos entram na esteira **na ordem em que chegaram** e cada um vai para o lado com mais vaga. Cada **extrator** puxa o bloco que está ao lado dele e tira dinheiro do bloco no ritmo do seu **dano** (ex.: $3/s) até esvaziar o valor dele (100 %).
3. Upgrades do extrator: **dano** (todos ao mesmo tempo) e **quantidade**. Cada extrator novo **aumenta a esteira**, então cabem mais blocos.
4. Esteira cheia → **depósito** (tamanho fixo, sem upgrade). Tudo cheio: se o bloco novo vale mais que o mais barato guardado, ele toma o lugar, e o mais barato é vendido na hora por **35 %** (venda rápida).
5. **Tremor** = extratores com dano ×2. **Offline:** os extratores esvaziam o que ficou guardado, e a **broca continua quebrando devagar** e mandando blocos para a esteira; tudo cai no **Cofre**.

---

## 2. O que as referências ensinam (sem copiar)

| Referência | Como fazem | O que adotamos | O que evitamos |
|---|---|---|---|
| **Steal a Brainrot** | Cada item na base mostra **$/s**; o dinheiro acumula num rótulo "Collect" por slot e você **anda até o slot** para coletar. Offline rende **metade** do ritmo ativo; o limite real é o espaço da base. | **$/s** em cada extrator; ritmo offline menor que o ativo (broca a 50 %). | Andar slot por slot para coletar (cansativo no celular). |
| **Throw Food For Animals** | Só o que está na base rende; base tem **poucos lugares** e cada melhoria dá **+2 lugares**; rende offline. | Extrator novo = **+2 lugares na esteira**; renda que continua offline. | Item permanente (aqui o bloco é **consumido**, o que puxa o jogador de volta para quebrar). |
| **Steal an Egg** | Ovos levam tempo para crescer; botão "crescer tudo" e passe x2; renda offline em "$/dia". | Turbo de extração como conveniência (S15); tela de boas-vindas com o total ganho fora. | Passe obrigatório para ritmo normal. |
| **Tycoon RNG / tycoons de esteira** | O minério anda numa esteira e o **processador** final vende. | A fantasia visual: bloco anda na esteira, entra na máquina, sai dinheiro. | Montar layout de esteira (complexo demais para o público casual). |
| **Grow a Garden** | Planta cresce enquanto você está fora; você volta para colher. | "Encha antes de sair, volte para receber" (D1). | — |

Fontes no fim do documento.

---

## 3. Peças do sistema

| Peça | O que é | Onde aparece |
|---|---|---|
| **Esteira** | Sobe reta do bloco, abre em **T** e cada braço sobe pela lateral, por fora da coluna de extratores (S04 v0.4). Os blocos ficam **parados** ao lado das máquinas até a vez. Cresce **sozinha** ao comprar extrator. Vagas: **4 no T + 2 ao lado de cada extrator** (`4 + 2 × extratores`, DECIDIDO v0.5). | Do bloco até as laterais da ilha (S04). |
| **Extrator** | Máquina da ilha. Processa 1 bloco por vez: o bloco gira e encolhe, anel de progresso, rótulo **"$X/s"**. | Ao lado da esteira. |
| **Depósito (S23)** | Para onde vão os blocos quando a esteira está cheia. Galpão com contador "12/30". Assim que abre lugar na esteira, o bloco mais antigo do depósito volta para o fim da esteira. **Tamanho fixo: 30 lugares, sem upgrade** (DECIDIDO v0.3) [número SUPOSIÇÃO]. | No fim da esteira. |
| **Cofre da ilha** | Onde cai o dinheiro feito **enquanto você estava fora** (seção 7). | Perto do spawn da ilha. |

**Reserva = esteira + depósito.** Para o jogador é uma fila só (P1: aprovado): o depósito é a "continuação" da esteira.

---

## 4. Como um bloco é extraído

### 4.1 Dano = quanto dinheiro por segundo o extrator tira (DECIDIDO v0.4, modelo do Guilherme) [números SUPOSIÇÃO]

O **dano** do extrator é a **capacidade de tirar dinheiro do bloco por segundo**. O bloco "guarda" o valor dele, e o extrator vai tirando até esvaziar.

- Extrator com dano **$3/s** e bloco de **$30**: leva **10 s**, pagando $3 a cada segundo.
- Upgrade de dano: $3/s → $4/s → $5/s → ... Cada nível soma um degrau fixo, e o degrau cresce em cada bioma (porque os blocos valem ×8 por bioma): no Prado +$1, no Doce +$8, no Cristal +$64... Preços e degraus finais no ECONOMY.

**Fórmulas:**
- `valor = valorBase(bioma, raridade) × tamanho × peso × material` (S01 §3.7.3)
- `tempo = max(1 s, valor ÷ dano)`
- `dano` × 2 no tremor.

**Consequências (boas para entender o jogo):**
- O extrator rende **sempre o mesmo $/s** enquanto tem bloco, não importa qual. Bloco mais valioso não rende mais rápido, rende **por mais tempo**.
- Renda da ilha = **quantidade × dano**, enquanto tiver bloco na esteira. Um número simples para mostrar no HUD ("Sua ilha: $9/s").
- Bloco barato (Comum, biomas antigos) passa em 1 a 3 s e não entope a fila. Bloco caro (Lendário, Colossal) ocupa uma máquina por muito tempo: com mais extratores, os outros continuam trabalhando.

Valores de exemplo no **Prado** (S01 §3.4.1), com dano **$3/s**:

| Bloco | Valor | Tempo no extrator ($3/s) | Com dano $6/s |
|---|---|---|---|
| Comum | $10 | 3,3 s | 1,7 s |
| Incomum | $20 | 6,7 s | 3,3 s |
| Raro | $50 | 17 s | 8,3 s |
| Épico | $120 | 40 s | 20 s |
| Lendário | $400 | 2 min 13 s | 1 min 7 s |
| Lendário Grande Ouro | $5.000 | 28 min | 14 min |

**Exemplo concreto.** Você quebra uma **Pedra Grande, 3,4 kg** (Raro do Prado, peso 1,1×):
- Valor = 50 × 2,5 × 1,1 = **$137**. Na hora você ganha **$14** (10 %).
- Ela cai no fim da esteira, atrás de 2 Terras ($10 cada). Com dano $3/s, cada Terra leva 3,3 s; depois a pedra entra e o extrator tira **$3 por segundo** durante **46 s**, até completar **$137**. Se você comprar o dano $4/s no meio, o resto sai mais rápido.
- Total do bloco: $14 + $137 = **$151**.

### 4.2 Ordem: entra por chegada, cada extrator puxa o do lado (DECIDIDO v0.5; antes v0.2: fila única)

1. O bloco quebrado sobe a reta até o **T** na ordem em que foi quebrado.
2. No T, o servidor manda o bloco para o **lado com mais vaga livre** (empate: o lado com menos blocos esperando; depois, esquerda).
3. Ele sobe a lateral e para na primeira vaga livre. Cada extrator **puxa o bloco que está ao lado dele**; quando puxa, os blocos daquele lado andam e ocupam o lugar.
4. Continua **sem** "mais valioso primeiro" (P2).

- Se um Lendário cai atrás de 8 Comuns, ele espera a vez do lado dele. O jogador vê o Lendário subindo a lateral até a máquina (é parte da graça).
- Efeito colateral: um lado pode ficar parado enquanto o outro tem fila. Telemetria `belt_side_idle` (S04 §8).
- Minério da caverna (S28) entra no fim da mesma fila.

### 4.3 Reserva cheia (regra de troca, DECIDIDO v0.2: 35 %)

1. Chegou um bloco novo e esteira e depósito estão cheios.
2. Compara com o bloco **mais barato** guardado (em qualquer lugar da fila).
3. Se o novo vale **mais**: o mais barato sai por **venda rápida** (35 % do valor dele, na hora, com aviso pequeno "+$3,50 venda rápida"), e o novo entra **no fim** da fila.
4. Se o novo vale **menos ou igual**: o próprio bloco novo vai para a venda rápida.
5. Aviso "Depósito cheio" com botão "Ver extratores" (mais extratores = esteira maior) aparece **no máximo uma vez a cada 2 min**.

**Exemplo:** tudo cheio de Comuns de $10. Cai um Épico de $120: um Comum vira $3,50 na hora e o Épico entra no fim da fila. Cai mais um Comum: ele mesmo vira $3,50. Com tudo cheio, você perde só o que vale pouco.

> Esta regra mudou o S01 §3.6 item 3 → S01-S02 v0.6.

### 4.4 Simulação rápida (10 min no Prado, 1 bloco a cada ~3 s, depósito 30, dano $3/s) [SUPOSIÇÃO]

Nesse ritmo de jogo, os blocos quebrados valem em média **~$11/s**. É o máximo que os extratores conseguem tirar.

| Extratores | Renda da ilha | Aproveitado | Blocos que não cabem |
|---|---|---|---|
| 1 | $3/s | ~29 % | 63 % |
| 2 | $6/s | ~56 % | 41 % |
| 3 | $9/s | ~82 % | 5 % |
| 4 | $11/s (limite) | 100 % | 0 % |

Leitura: no começo **cada extrator e cada nível de dano aumentam a renda de forma direta e visível**. Quando a ilha alcança o limite, o gargalo passa a ser quebrar mais rápido (picareta): **picareta e extrator puxam um ao outro**.

---

## 5. Melhorias (sumidouros) [SUPOSIÇÃO]

| Melhoria | Começa | Máximo v1 | Efeito | Observação |
|---|---|---|---|---|
| **Quantidade de extratores** | 1 | 12 | +1 máquina **e +2 lugares na esteira** | 1–4 montam sozinhos no tutorial; do **5º** em diante exige a Expansão A (E5–E8) e do 9º a Expansão B (S04). Escada de preço crescente. |
| **Dano** (todos os extratores) | $3/s | nível 20 [SUPOSIÇÃO] | +1 degrau de $/s por nível (degrau maior a cada bioma) | Compra pequena sempre ao alcance, como as estrelas (S25). |

**Metas de ritmo** (tempo ativo, jogador grátis, para o ECONOMY calcular preços):

| Marco | Meta |
|---|---|
| 1º bloco entra no extrator | ~25 s (ilha começa num quadrado; FTUE no S08) |
| 2º extrator | ~1–2 min (antes ou logo depois da Picareta 2) |
| 3º extrator | ~4–6 min |
| 6 extratores | ~1 h (perto do bioma Cristal) |
| 12 extratores | ~12 h (perto do bioma Espaço) |

**Ligação com rebirth (DECIDIDO pelo Guilherme no S04):** a ilha volta ao tamanho de fim de tutorial, então a quantidade volta a **4 extratores** (e 12 vagas) e as expansões precisam ser compradas de novo. O dano **volta** ao início [confirmar em S06].

**Monetização ligada (S15, só a ideia):** passe "+1 extrator" (13º, com +2 na esteira) e consumível "Turbo de extração ×2 por 15 min". Item fixo, não aleatório; jogo solo. Botões neutros ("Ver Preço").

---

## 6. Tremor: dano dos extratores ×2 (DECIDIDO v0.2: só isso na v1)

- O ciclo é do S28. Chute para conta: tremor de **90 s** a cada **~8 min** [SUPOSIÇÃO].
- Durante o tremor: dano × 2 em **todos** os extratores dos jogadores do servidor, estando ou não na caverna. Máquinas brilham e tremem, música muda, rótulo "$X/s ×2".
- Muda o **ritmo**, não o total: o bloco paga o mesmo valor na metade do tempo. A esteira anda rápido e libera lugar, então é a hora de **quebrar muito na ilha**.
- **Exemplo:** você volta da caverna com esteira e depósito cheios (20 blocos) e 3 extratores. Fora do tremor, levariam ~1 min para esvaziar; no tremor, ~30 s. Nesse tempo você quebra mais uns 10 blocos que agora cabem.
- Offline não tem tremor (o tremor é do servidor).

---

## 7. Offline e como o dinheiro chega

### 7.1 Dinheiro online e Cofre (DECIDIDO v0.2)

- **Online:** o dinheiro de cada extrator entra **direto na carteira**, a cada segundo, com número subindo em cima da máquina. Sem andar para coletar.
- **Offline:** o dinheiro vai para o **Cofre da ilha**. Ao voltar: tela curta "Enquanto você estava fora: a broca quebrou 640 blocos, os extratores renderam +$8.900" e o cofre brilha; tocar no cofre (ou no botão da tela) recolhe.
- O que estava guardado na esteira e no depósito é extraído por inteiro, **sem limite de horas** (DECIDIDO v0.2).

### 7.2 Broca offline (NOVO v0.2, pergunta do Guilherme: "a broca continua, devagar")

**Sim:** a broca continua quebrando enquanto você está fora, **mais devagar**, e os blocos que ela quebra seguem o caminho normal (10 % na hora + esteira + extrator), tudo indo para o Cofre.

| Regra [SUPOSIÇÃO] | Valor |
|---|---|
| Ritmo offline da broca | **50 %** do ritmo dela sozinha online |
| Que blocos ela quebra | Os mesmos que quebraria sozinha online (S02 §4.5): só bloco do nível dela ou abaixo, e só se der tempo antes de sumir. Na prática: **Comuns** e blocos de biomas antigos. Nunca desafios. |
| Teto de horas da broca | **8 h** (depois disso ela "para" até você voltar). O estoque guardado continua sem teto. |
| Reserva cheia offline | Mesma regra de troca de 4.3 (venda rápida 35 %). Como a broca traz quase só Comuns, com 2 ou mais extratores a reserva quase nunca enche. |
| Como é calculado | No servidor, ao entrar: média de blocos por hora da broca × tabela de sorteio do bioma (resultado estatístico, sem simular bloco por bloco). |

**Exemplo concreto (Prado, broca no nível 3, 2 extratores):**
- Online, sozinha, essa broca quebra uns **300 Comuns por hora** (cerca de 1 a cada 12 s, porque os blocos que ela não consegue somem antes).
- Offline, a 50 %: **150 por hora**. Você dorme 8 h → **1.200 Comuns × $10 = $12.000** + 10 % na hora = **~$13.200** no Cofre, mais o que estava guardado.
- Jogando ativo, no mesmo ponto, você faz uns **$40.000 por hora**. O offline é bem menor que jogar, mas é sempre um presente na volta.
- Dormiu 12 h? Recebe as mesmas 8 h da broca (teto) + o estoque.

**Por que meia velocidade e teto de 8 h:** sem teto, deixar o jogo fechado renderia sem fim e jogar ativo perderia sentido; 8 h cobre uma noite de sono, então quem volta todo dia nunca perde nada (bom para D1/D7). Steal a Brainrot também paga metade offline. S07 (Renda offline) pode aumentar o teto como melhoria ou passe.

**Também online:** se você ficar parado na ilha sem segurar, a broca continua no ritmo normal (100 %), como já está no S02.

---

## 8. O que o jogador vê (UI e game feel)

- **Bloco quebrado → esteira:** o bloco encolhe, cai na esteira e anda até o fim da fila. Som curto por raridade. Animação no cliente, sem esperar o servidor.
- **Esteira andando:** quando um extrator puxa o bloco da frente, todos andam um lugar (animação curta). Blocos brilhantes mantêm o brilho na esteira (vitrine para visitas, S14).
- **Extrator trabalhando:** bloco girando e diminuindo, anel de progresso, "$X/s", números flutuando a cada segundo.
- **Extrator parado** (esteira vazia): luz apagada e balão "Sem blocos!".
- **Comprar extrator:** a máquina nova "monta" na ilha e a esteira **se estica** dois lugares na frente do jogador (momento visual da compra).
- **HUD (celular):** ícone pequeno "Reserva 12/20" com cor (verde, amarelo ≥ 80 %, vermelho cheia). Tocar abre lista e melhorias.
- **Reciclagem:** blocos da esteira e das máquinas reaproveitados (pool). A esteira pode ficar longa (tamanho final no S04), então o depósito **não** mostra blocos físicos, só o contador.

---

## 9. Dados, rede e segurança (para o ARCHITECTURE)

- **Servidor decide tudo:** entrada na fila, troca, venda rápida, início e fim de cada extração, broca offline, pagamento. O cliente só **mostra**.
- **Extração por horário, não por loop:** cada extrator guarda `blocoAtual`, `inicio` e `fim` (relógio do servidor). Quando o dano muda (melhoria ou tremor), o servidor recalcula o `fim` a partir do valor que falta tirar. O offline usa o mesmo cálculo (simulação fechada ao carregar o perfil).
- **Perfil (ProfileStore, com migração versionada):** fila **por lado** (T, esquerda, direita) + depósito, até ~58 registros (28 vagas + 30 do depósito): tipo, tamanho, peso, material, origem), estado de cada extrator, níveis de quantidade e dano, saldo do cofre, `ultimaSaida`. Valor **não** é salvo: recalculados da tabela central [decidir no ARCHITECTURE].
- **Remotos do cliente:** só **comprar melhoria** e **recolher cofre**. Nenhum remoto diz "extraí" ou "ganhei". Os dois passam pelo `Validate`.
- **Toda entrada de dinheiro** (na hora, extração, venda rápida, cofre) passa pela função única de moeda com `LogEconomyEvent`. A extração é registrada **ao terminar cada bloco**, e o offline como um evento só no recolhimento [VERIFICAR limites de eventos do `AnalyticsService`].
- **APIs a confirmar antes de codificar:** relógio do servidor para offline (`os.time()`/`DateTime` no servidor) e horário compartilhado para animação (`Workspace:GetServerTimeNow()`) [VERIFICAR NO STUDIO].

---

## 10. Telemetria

| Evento | Quando | Para quê |
|---|---|---|
| `LogEconomyEvent` (fonte) | fim de cada extração, venda rápida, recolher cofre | equilíbrio de fontes |
| `LogEconomyEvent` (sumidouro) | cada melhoria comprada | preços |
| `LogCustomEvent("reserve_full")` | reserva cheia (raridade vendida) | tamanho da esteira (S04) e do depósito fixo |
| `LogCustomEvent("extractor_idle_pct")` | por sessão | se faltam blocos ou sobram máquinas |
| `LogCustomEvent("offline_payout")` | ao recolher o cofre (valor, horas fora, parte da broca, parte do estoque) | renda offline e D1 |
| `LogOnboardingFunnelStepEvent` | 1º bloco no extrator, 2º extrator comprado | FTUE |

Sinais-alvo [SUPOSIÇÃO]: máquinas ocupadas 70–95 % no jogo ativo; venda rápida < 30 % dos blocos depois dos primeiros 10 min; renda offline de 8 h entre 20 % e 40 % de 1 h ativa.

---

## 11. Ligações com outros sistemas

| Sistema | O que S05 recebe / entrega |
|---|---|
| S01/S02 | Recebe o bloco quebrado. Venda rápida de 35 % já no S01 v0.6 §3.6. **Broca offline** a 50 % com teto de 8 h (S02 §4.5 aponta para cá). |
| S04 Ilha | Traçado em T com laterais; 2 vagas por extrator; depósito e cofre na linha da frente; extratores 5–8 exigem Expansão A e 9–12 Expansão B. |
| S28 Caverna | Tremor = dano ×2; minério entra no fim da mesma fila. |
| S06 Rebirth | Quantidade volta a 4 (tamanho de fim de tutorial); dano volta. |
| S07 Renda offline | Estoque sem teto + broca com teto de 8 h; cofre; S07 pode vender teto maior. |
| S08 FTUE | 1º extrator é o passo 1 da construção da ilha (~20 s); 1º bloco no extrator ~25 s. |
| S15 Loja | Passe +1 extrator, Turbo ×2. |
| ECONOMY | Valores, preços das 2 melhorias, porcentagens (10 % na hora, 35 % venda rápida, 50 % broca offline). |

---

## 12. Os 10 pilares neste sistema

| Pilar | Como S05 atende |
|---|---|
| 1. CTR | Esteira longa cheia de blocos brilhantes entrando em máquinas com "$/s" é imagem de thumbnail ("meu bloco virou uma fábrica"). |
| 2. Primeiros 180 s | 1º bloco no extrator em ~25 s; o primeiro "$/s" aparece cedo; 2º extrator em 1–2 min com a esteira se esticando. |
| 3. Retenção | Minuto: ver o bloco andar até a máquina. Sessão: comprar extratores e dano. Dias: "encha antes de sair" + broca trabalhando a noite toda → cofre (D1/D7). |
| 4. Game feel | Bloco caindo na esteira, fila andando, números subindo, máquina brilhando no tremor; tudo no cliente, pool de modelos. |
| 5. Economia | Maior fonte de dinheiro; 2 escadas de melhoria (dano e quantidade) são sumidouros; venda rápida e broca offline são fontes menores controladas (35 %, 50 %, teto 8 h). |
| 6. Social | Esteira e extratores visíveis para quem visita (S14); tremor é um momento comum do servidor. |
| 7. Telemetria | Tabela da seção 10, só no servidor. |
| 8. Mobile | Nada de andar para coletar; um ícone de reserva no HUD; zero gerenciamento manual (fila anda sozinha). |
| 9. Segurança | Extração por horário do servidor; offline calculado no servidor com teto; cliente sem remoto de ganho. |
| 10. Ética | Nada aleatório pago; turbo e passe são conveniência num jogo solo; aviso de depósito cheio sem pressão e sem repetir. |

---

## 13. Perguntas

**Respondidas em 05/12 (v0.2):** P1 reserva única · P2 ordem **por chegada** · P3 troca com venda rápida de **35 %** · P4 carteira online + Cofre offline · P5 dano vale para todos · P6 tremor só ×2 · P7 offline sem teto pelo estoque + **broca continua offline, devagar** · P8 números de partida aprovados.

**Respondidas em 05/12 (v0.3):** C1 depósito existe, **sem upgrade** (fixo) · C2 broca offline **50 %, teto 8 h** · C3 tamanho da esteira **depende do layout do mapa** → decidido no S04: `4 + 2 × extratores`.

**Respondidas em 05/12 (v0.5, via S04):** traçado em T com laterais · cada extrator puxa o bloco ao lado · rebirth volta a 4 extratores.

Nenhuma pergunta aberta neste sistema.

---

## 14. Auditoria de Riscos

1. **Retenção — renda offline fraca ou forte demais.** Fraca não faz voltar; forte faz jogar ativo perder sentido. *Mitigação:* estoque guardado sem teto + broca a 50 % com teto de 8 h (cobre uma noite); alvo de 20–40 % de 1 h ativa por noite; telemetria `offline_payout` separando broca e estoque; S07 ajusta.
2. **Retenção — fila por chegada prende o Lendário atrás de lixo.** *Mitigação:* com dano em $/s, bloco barato passa em 1 a 3 s, então "lixo" quase não segura a fila; o bloco caro é que ocupa uma máquina por muito tempo (Lendário Grande Ouro: 28 min com $3/s), mas os outros extratores continuam; ver o bloco gigante sendo extraído vira vitrine. Telemetria de tempo médio de espera na esteira.
3. **Economia — dinheiro explode com tamanho/material.** Um Colossal Arco-íris vale ×450. *Mitigação:* a renda da ilha tem teto claro (quantidade × dano), então bloco caro não acelera o dinheiro, só dura mais; o total continua sendo o valor do bloco; degraus de dano por bioma e simulação no Lune via ECONOMY antes de codar.
4. **Mobile — esteira longa e muitas máquinas pesam no celular.** Dezenas de blocos na esteira, 12 extratores e números por segundo. *Mitigação:* pool de modelos; depósito sem blocos físicos; números só das máquinas visíveis; opção "menos efeitos" (S21); orçamento no ARCHITECTURE; teste em celular emulado.
5. **Segurança — falsificar extração, offline ou relógio.** *Mitigação:* nenhum remoto de ganho; extração por horário do servidor; offline calculado no carregamento com `ultimaSaida` salva pelo servidor e teto de 8 h da broca; sessão travada do ProfileStore impede pagar o cofre duas vezes; recolher cofre é idempotente.
6. **Clareza — criança não entende para onde o bloco foi.** *Mitigação:* o bloco **cai e anda** visivelmente na esteira; máquina parada fala "Sem blocos!"; um único contador de reserva no HUD; tela do cofre diz de onde veio o dinheiro (broca vs. guardado).

---

## Fontes

- Steal a Brainrot — $/s por item, rótulo "Collect" e coleta na base: https://allthings.how/how-the-money-loop-works-in-steal-a-brainrot-belt-base-and-tool-shop/
- Steal a Brainrot — renda offline = 50 % do ritmo ativo, limite real é o espaço: https://buffget.com/news/steal-a-brainrot-afk-farming-guide-best-passive-rates
- Throw Food For Animals — só o que está na base rende, +2 lugares por melhoria, rende offline: https://bloxodes.com/articles/throw-food-for-animals-beginners-guide
- Steal an Egg — crescer tudo, passe x2 de crescimento, renda offline por dia: https://allthings.how/steal-an-egg-how-to-make-eggs-grow-faster-in-roblox/
- Tycoon RNG — processadores no fim da esteira vendem o minério: https://progameguides.com/roblox/all-droppers-upgraders-and-processors-in-tycoon-rng/
- Grow a Garden — crescimento enquanto o jogador está fora: https://www.gamepressure.com/newsroom/pets-dont-level-up-and-grow-offline-in-grow-a-garden-gag-anymore/z483c6
- Base do S01/S02 (valores, tamanhos, materiais, broca): `docs/systems/S01-S02-bloco-e-ferramentas.md` v0.6.
