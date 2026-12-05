# GDD — "One block" (nome provisório)

**Versão:** v0.7 — APROVADA em 05/12 (como mapa/índice; cada sistema ainda será aprofundado)
**Histórico:**
- v0.7 — Decisões do Guilherme no S04: o **chefe-bloco deixa de ser um evento do servidor** com área própria; vira o **chefão**, uma variação rara de qualquer bloco (valor multiplicado e vida aumentada), detalhada no S01-S02 v0.7. Ilha começa num quadrado só e o tutorial ensina a crescer (S04 v0.4).
- v0.6 — Guilherme aprovou tudo: torneio semanal (10) entra; tremor como "noite" (caverna fecha + extratores aceleram); sugestões S24, S25, S27 entram; índice aprovado. Próximo passo: aprofundar S01 + S02.
- v0.5 — Decisões do Guilherme: **tema A (ilhas no céu)**; fila cheia vai para **depósito limitado**; multiplayer aprovado com as opções 1, 2, 4, 5, 7, 8, 9 (recusadas 3 e 6; 10 em análise); tremor redesenhado no estilo da noite de Steal an Egg.
- v0.4 — Decisões do Guilherme: quebrar dá um pouco de dinheiro na hora + o grosso no extrator; bloco acima do nível aparece (e some); a ilha muda de bioma com o nível. Extrator descrito em mais detalhe (S05). Nova seção 5.7 com 10 opções de multiplayer, incluindo a **Caverna central** (ideia do Guilherme) explorada.
- v0.3 — Decisões do Guilherme: bloco **aleatório**; ferramentas (picareta e broca) têm **nível** que define quais blocos quebram; bloco que não é quebrado a tempo **some** e vem o próximo; bloco quebrado vai para um **extrator** que tira dinheiro dele; quantidade de extratores é upgrade. Broca sai das sugestões e entra no núcleo. S05 vira "Extratores".
- v0.2 — Decisões do Guilherme: ilhas próprias em servidor compartilhado; **sem criaturas/pets** (S05 vira "Blocos-troféu que rendem"); quebrar **segurando**, blocos mais raros mais resistentes; temas reescritos de forma visual; sugestões S22–S27 adaptadas sem criaturas.
- v0.1 — Primeiro mapa do jogo: promessa central, core loop em alto nível, opções de tema e **índice de sistemas**. Nenhum sistema detalhado ainda.

> **Como ler este documento.** Esta versão é só um **mapa**: diz *o que vai existir* e *como cada peça se liga ao core loop*. Não tem números, fórmulas, preços nem mecânicas detalhadas. Cada sistema vai ganhar seu próprio documento de aprofundamento depois (ex.: `docs/systems/S02-picaretas.md`), um por vez, e só então entra aqui como resumo aprovado.
> Itens marcados **[SUGESTÃO]** são ideias minhas que você não pediu; podem ser cortados sem quebrar o resto. Itens **[SUPOSIÇÃO]** são chutes a confirmar.

---

## 1. Promessa central (1 frase)

Proposta principal:
> **"Um bloco aleatório por vez: quebre antes que ele suma, jogue nos seus extratores e transforme um bloquinho numa ilha que fabrica dinheiro."**

Alternativas, se preferir outro foco:
- "Cada bloco vale dinheiro. Cada picareta nova quebra mais rápido. Até onde seu bloco vai?" (foco em velocidade/números)
- "Um bloco. Infinitas surpresas dentro dele." (foco em descoberta/sorte)

---

## 2. O que aprendemos com as referências

| Jogo de referência | O que funciona | O que evitar | Como entra aqui |
|---|---|---|---|
| **Throw Food For Animals** | Loop curtíssimo: ação simples → criatura capturada → colocada na base → gera dinheiro (inclusive offline). Slots de base limitados obrigam a trocar pelos melhores. Cada item de compra custa mais que o anterior. Índice por bioma paga bônus. | — | Ideia de base que rende e de slots limitados, mas com **extratores** recebendo o próprio bloco no lugar de animais; índice de coleção; escada de compras. |
| **Steal a Brainrot / Steal an Egg** | Coleção que **rende por segundo** na sua base; raridades; fusão; rebirth troca progresso por multiplicador. Ovos que crescem com o tempo. | Pay-to-win criticado (itens melhores só com Robux), muitos exploits de automação/roubo. | Renda passiva + rebirth; **sem** criaturas e **sem** roubo (jogo solo); segurança autoritativa desde o início. |
| **Break a Lucky Block** | É o mais próximo da sua ideia: picareta define velocidade e *quais* blocos você quebra; blocos soltam criaturas que rendem na base; picareta sobrevive ao rebirth. | Guardião que empurra o jogador (frustrante para casual). | Picaretas como "chave" de blocos + blocos que exigem nível de ferramenta. |
| **One Block (Roblox)** | Fantasia do bloco único, ilhas, ferramentas certas para cada bloco, coleta automática (ímã). | Fome, monstros noturnos, morte com revive pago: pesado demais para o nosso público casual. | Fantasia e expansão da ilha; **sem** sobrevivência. |
| **Pickaxe Tycoon** | Passes baratos e poucos (auto-coleta, 2x dinheiro); merge de picaretas; dá pra completar sem pagar. | Endgame curto, sessão média ~15 min, zero social. | Monetização enxuta e justa; precisamos de mais metas de longo prazo. |
| **Mining Simulator 2** | Pets que dão bônus, zonas, rebirth ~30–60 min. | Começo lento, repetitivo, passes caros, ruim em tela pequena. | FTUE rápido e UI pensada para celular desde o dia 1. |

Fontes no final do documento.

---

## 3. Core loop (alto nível, sem números)

1. **Minuto a minuto:** aparece um **bloco aleatório** (terra, areia, pedra...). Você segura para quebrar (a broca também ajuda sozinha). Se a sua ferramenta não tem nível para ele, ou não quebra a tempo, **o bloco some** e vem o próximo.
2. **Ações repetidas:** o bloco quebrado vai para um **extrator**, que tira dinheiro dele aos poucos. Com o dinheiro você compra picaretas e brocas de nível maior, mais extratores e mais ilha.
3. **Motor de progressão:** nível de ferramenta maior libera blocos mais raros e valiosos; a ilha cresce; rebirth dá multiplicador permanente; eventos trazem blocos especiais.

```
  BLOCO ALEATÓRIO ──► quebrou a tempo? ──não──► some, vem o próximo
        ▲                    │ sim
        │                    ▼
        │              EXTRATOR (fila) ──► $ aos poucos (online/offline)
        │                    │
        │                    ▼
        └── PICARETA/BROCA de nível maior · MAIS EXTRATORES · ILHA ──► REBIRTH
```

---

## 4. Tema visual — **DECIDIDO: A (ilhas no céu)**

O tema é só a "roupa" do jogo: as regras são as mesmas nos três. Muda o que o jogador vê.

- **A. Ilhas no céu (recomendado).** Você nasce em cima de um bloco de grama flutuando entre nuvens, com céu azul. Conforme avança, o bloco vira doce, depois cristal, depois lava, depois espaço, e a ilha em volta cresce e muda junto. Cores fortes e fofas.
  *Por quê:* é o que mais aparece bem numa tela pequena e numa thumbnail ("um bloquinho no céu" → "uma ilha enorme").
- **B. Ilha do tesouro.** Você nasce numa ilhinha de areia no meio do mar, e o bloco é um baú de pedra. Quebrando, saem moedas e joias; as fases viram recife, naufrágio, caverna de ouro. A ilha cresce com palmeiras, docas e navios.
  *Bom para:* a sensação de "ficar rico". *Custo:* água e mar dão mais trabalho de arte.
- **C. Meteoro misterioso.** Um meteoro caiu num campo e o bloco é um pedaço dele, brilhando em neon. Cada camada revela minérios estranhos; a ilha vira uma base de cientistas com luzes e máquinas.
  *Bom para:* visual chamativo e diferente. *Contra:* menos "fofo", agrada um público mais restrito.

---

## 5. Índice de sistemas

Formato de cada item: **o que é** · **como liga ao core loop** · **depende de**.

### 5.1 Núcleo (sem isso não existe jogo)

- **S01 — Bloco aleatório, tipos e tempo.** No centro da ilha surge um bloco sorteado (blocos acima do seu nível também aparecem, só para sumir e dar vontade de subir) de uma lista de tipos (terra, areia, pedra, ...), cada um com raridade, resistência e valor. Quebra-se **segurando**: ele racha aos poucos. Cada bloco tem um **tempo**: se não for quebrado, some e vem outro. · É a ação principal; ver um bloco raro sumir é o que dá vontade de subir de nível. · S02, S03.
- **S02 — Ferramentas: picaretas e brocas.** Duas escadas compradas com dinheiro. Cada ferramenta tem **nível** (nível 1 = terra e areia, nível 2 = pedra, ...) e velocidade; mais cara = nível maior e mais rápida. A **picareta** é a sua mão; a **broca** quebra sozinha, mais fraca, seguindo o próprio nível. · Principal sumidouro de dinheiro e a sensação de "ficar mais forte". · S01, S03.
- **S03 — Economia e moedas.** Dinheiro (soft), possível segunda moeda de rebirth/gemas, moeda de evento; fontes e sumidouros. · Liga tudo; será detalhado no **Portão 2 (`ECONOMY.md`)**. · todos.
- **S04 — Ilha (base) e expansão.** A ilha cresce em volta do bloco e muda de bioma conforme o seu nível; comprar terreno abre slots e espaço. · Mostra o progresso visualmente e dá espaço para extratores e brocas. · S03, S05.
- **S05 — Extratores.** Ao quebrar, você ganha um pouco de dinheiro na hora e o bloco entra numa **fila**. Cada extrator da ilha processa 1 bloco por vez: leva um tempo (bloco raro demora mais e paga muito mais), paga, e puxa o próximo da fila. Continuam trabalhando offline com o que estiver na fila. Upgrades: **quantidade** de extratores, velocidade e tamanho da fila (depósito, S23). · É a renda passiva dos jogos "throw/steal", com o próprio bloco no lugar de criaturas. · S01, S04, S07.
- **S06 — Rebirth (prestígio).** Reinicia parte do progresso em troca de multiplicador permanente e desbloqueios. · Motor de longo prazo; evita que o jogo "acabe". · S02, S03, S05.
- **S07 — Renda offline.** A ilha continua rendendo enquanto o jogador está fora (com limite). · Motivo para voltar (D1/D7). · S05, relógio do servidor.

### 5.2 Engajamento e retenção

- **S08 — FTUE (primeiros 180 s).** Primeira quebra em segundos, primeira picareta antes de 60 s, primeiro bloco entrando no extrator logo depois; tudo com setas no mundo, sem texto longo. · Decide se o jogador fica. · S01, S02, S05.
- **S09 — Missões e metas.** Lista curta de objetivos (quebre X, compre a próxima picareta, chegue na fase Y) que sempre aponta o próximo passo. · Tira a dúvida "o que faço agora?". · quase todos.
- **S10 — Índice / álbum de coleção.** Registro de todos os tipos de bloco já quebrados, com recompensa por completar páginas. · Meta de longo prazo e motivo para rebirth. · S05, S01.
- **S11 — Blocos especiais e sorte.** Blocos-evento que aparecem no lugar do normal (baú, bloco dourado, bloco "sorte") com prêmio maior na hora. · Picos de emoção no loop repetitivo. · S01, S05.
- **S12 — Recompensas de retorno.** Login diário com sequência e presentes por tempo jogado na sessão. · D1/D7 e tempo de sessão. · S03.
- **S13 — Eventos e live-ops.** Eventos temporários (fase de bloco especial, blocos limitados, moeda de evento que expira). · Motivo para voltar a cada atualização. · S01, S05, S03.

### 5.3 Social (mesmo sendo solo)

- **S14 — Social leve.** Cada jogador tem a própria ilha num servidor compartilhado (decidido). Placares (dinheiro, rebirths, coleção), visitar ou ver a ilha de outros, bônus por jogar com amigo no mesmo servidor, curtir ilhas. Sem combate e sem roubo. · Exposição e retenção sem tirar o foco solo. · S04, S06.

### 5.4 Monetização e conformidade

- **S15 — Loja e monetização ética.** Game passes de conveniência (ex.: quebra automática, 2x dinheiro, extrator extra), produtos de uso único, cosméticos. Nada que só exista pagando no núcleo; checagem de `PolicyService` antes de qualquer item aleatório pago. · Receita sem frustrar o jogador grátis. · S02, S05, S03.
- **S16 — Cosméticos.** Skins de picareta, rastros, efeitos de quebra, decoração da ilha. · Sumidouro sem impacto em poder; combina com S14 (mostrar ilha). · S04, S15.

### 5.5 Transversais (atravessam todos os sistemas)

- **S17 — Game feel ("juice").** Tremor leve, partículas, som em camadas, números de dinheiro voando, quebra instantânea no cliente. · É o que torna "clicar num bloco" gostoso. · S01, S02.
- **S18 — HUD e UI mobile-first.** Botões grandes, segurar para quebrar, UI responsiva, tudo alcançável com o polegar. · Foco principal é celular. · todos.
- **S19 — Telemetria.** Funil de FTUE, eventos de economia e progressão, só no servidor. · Mede onde jogadores desistem para ajustar. · todos.
- **S20 — Dados, salvamento e segurança.** Perfil salvo com migração, tudo de recompensa no servidor, limites por remoto. · Base técnica (Fatia 1). Detalhado no **Portão 3 (`ARCHITECTURE.md`)**.
- **S21 — Configurações e acessibilidade.** Desligar tremor, volume, qualidade gráfica, idioma. · Conforto e desempenho em celular fraco.

### 5.6 Extras — **APROVADOS: S23, S24, S25, S27**

- ~~S22 — Broca automática~~ → entrou no núcleo, dentro de S02.
- **S23 — Depósito (DECIDIDO, sai de sugestão).** Se a fila dos extratores estiver cheia, o bloco vai para um depósito **limitado** (tamanho é upgrade). · Evita a frustração de quebrar e não ganhar nada. · S05.
- **S24 — Blocos brilhantes.** Raramente um bloco vem dourado ou arco-íris e rende bem mais no extrator. · Momento de "uau" só com efeito visual. · S01, S05.
- **S25 — Melhorar a ferramenta.** Subir níveis de velocidade da picareta/broca atual entre uma compra grande e outra. · Sempre tem uma compra pequena ao alcance. · S02.
- **S26 — Chefão.** → virou variação rara do bloco (S01-S02 v0.7 §3.7.2.1).
- **S27 — Bloco salvo.** Um item raro que "segura" um bloco difícil por mais tempo para você conseguir quebrar. · Dá uma escolha ao jogador quando aparece algo raro. · S01, S02.

### 5.7 Multiplayer — **APROVADO: 1, 4, 5, 7, 8, 9, 10** · recusadas: 3, 6 · 2 virou o chefão (v0.7)

Base decidida: cada um tem a sua ilha, todas no mesmo servidor. As opções abaixo dizem **onde os outros jogadores aparecem**. Sem PvP e sem roubo.

1. **Caverna central (ideia do Guilherme) — detalhada abaixo.**
2. ~~**Chefe-bloco do servidor (antigo S26).**~~ (trocado na v0.7) Virou o **chefão**: variação rara de qualquer bloco, na sua própria ilha, com valor multiplicado e vida aumentada (S01-S02 §3.7.2.1). Quando é muito valioso, entra no alerta de raro (opção 5).
3. ~~**Portas de grupo.**~~ (recusada) Na caverna, câmaras secretas só abrem com 2 a 4 pessoas segurando alavancas ao mesmo tempo; dentro, minérios raros para quem entrou.
4. **Meta do servidor.** Uma barra coletiva ("o servidor quebrou X blocos"); ao completar, todo mundo ganha um bônus temporário.
5. **Alerta de raro + chuva de sorte.** Quando alguém acha algo muito raro, o servidor inteiro vê o anúncio e ganha um pouco de sorte por alguns minutos.
6. ~~**Ajudar na ilha do amigo.**~~ (recusada: quebra a ilha solo) Você entra na ilha de outro e segura o bloco dele; os dois ganham.
7. **Bônus de amigo.** Jogar no mesmo servidor que um amigo dá um pequeno bônus de dinheiro.
8. **Visitar e curtir ilhas.** Ver as ilhas dos outros (extratores, bioma, decoração) e dar curtidas; placa com as mais curtidas.
9. **Placares.** No servidor e globais: dinheiro, rebirths, coleção, mais fundo na caverna.
10. **Torneio semanal da caverna.** Placar que zera toda semana, contando os minérios coletados na caverna. Todo mundo que participa ganha prêmio por faixa (bronze, prata, ouro, conforme a quantidade); os primeiros do placar global ganham um cosmético exclusivo da semana (título ou skin de picareta). Cada semana pode destacar um bioma da caverna.

#### S28 — Caverna central (aprofundamento conceitual da ideia do Guilherme)

Referência: em Steal an Egg os biomas ficam em sequência a partir da zona segura, cada um com entrada por requisito (velocidade) e ovos mais raros quanto mais longe; ao pegar, um guardião persegue até a base. Aqui adaptamos sem perseguição nem roubo.

- **Mapa:** as ilhas dos jogadores ficam dos dois lados de uma grande fenda no meio do mapa. A fenda desce em **etapas**, e cada etapa é um dos biomas do jogo (terra → pedra → ... → mais raros no fundo).
- **Entrada:** usa o mesmo **nível de picareta** do jogo. Nenhum status novo: subir de picareta na ilha abre etapas novas na caverna.
- **Veios escassos:** em cada etapa, veios de minério surgem em **ondas** em pontos do mapa, sempre em número **menor** que o de jogadores ali. Quem quebra primeiro leva. Quanto mais fundo, mais raro e mais resistente (precisa segurar mais).
- **Para que servem:** o minério vai para a mochila; levado à ilha, entra nos extratores valendo bem mais que um bloco comum e/ou serve para melhorar ferramentas [definir no aprofundamento].
- **Tremor (no estilo da noite de Steal an Egg):** a caverna alterna entre **aberta** e **tremor**. Quando o tremor chega (com aviso antes), todos são levados de volta à superfície e a caverna fica fechada por um tempo. Durante o tremor, os **extratores da ilha trabalham mais rápido**, então é a hora de cuidar da ilha. Isso cria um ritmo: caverna → ilha → caverna. [SUPOSIÇÃO] Quem é tirado pelo tremor **não perde** a mochila (público casual); revisar no aprofundamento de S28.
- **Anti-frustração (público casual):** ondas frequentes; quem ajudou a bater num veio que outro terminou ganha um fragmento; jogadores muito acima do nível ganham pouco nas etapas rasas (para não "acampar" nos iniciantes); nada de empurrar ou atrapalhar outros.
- **Segurança:** quem quebrou é decidido no servidor (distância, tempo de segurar, limite de taxa), contra autoclicker.

Aprovado para o jogo: **1, 4, 5, 7, 8, 9, 10** (2 virou o chefão, variação do bloco).

---

## 6. Onde cada um dos 10 pilares será tratado

| Pilar (CONFIG §2) | Sistemas responsáveis | Documento |
|---|---|---|
| 1. Empacotamento e CTR | Promessa (§1), Tema (§4) | GDD (seção própria depois do tema) |
| 2. Primeiros 180 s | S08 | aprofundamento S08 |
| 3. Core loop e retenção D1/D7/D30 | S01–S07, S09–S13 | aprofundamentos + GDD |
| 4. Game feel | S17 | aprofundamento S17 |
| 5. Economia | S03, S15 | ECONOMY.md |
| 6. Social | S14 | aprofundamento S14 |
| 7. Telemetria e live-ops | S19, S13 | ARCHITECTURE.md + S13 |
| 8. Mobile-first | S18, S21 | aprofundamento S18 + ARCHITECTURE |
| 9. Engenharia e segurança | S20 | ARCHITECTURE.md |
| 10. Ética e conformidade | S15 | ECONOMY.md + S15 |

---

## 7. Ordem sugerida para aprofundar (um por vez)

1. **S01 Bloco aleatório** + **S02 Picaretas e brocas** (juntos: são a mesma ação vista de dois lados)
2. **S05 Extratores** (+ decidir S23, S24, S27)
3. **S04 Ilha e expansão**
4. **S06 Rebirth** + **S07 Renda offline**
5. **S08 FTUE** (só faz sentido depois de saber o que o jogador encontra)
6. **S09 Missões**, **S10 Índice**, **S11 Blocos especiais**, **S12 Recompensas de retorno**
7. **S17 Game feel** + **S18 HUD mobile**
8. **S14 Social**
9. **S15 Monetização** + **S16 Cosméticos** → fecha o **ECONOMY.md**
10. **S13 Eventos**
11. **S19/S20/S21** → fecham o **ARCHITECTURE.md**

---

## 8. Fora do escopo (por decisão)

- Roubo entre jogadores e PvP (jogo é solo e casual).
- Criaturas, pets e animais (decisão do Guilherme: clichê).
- Fome, morte, monstros noturnos e sobrevivência.
- Troca de itens entre jogadores na v1 [SUPOSIÇÃO — pode voltar depois].

---

## 9. Perguntas abertas

Nenhuma no nível do índice. Detalhes (números, tempos, fórmulas) ficam para o aprofundamento de cada sistema, começando por **S01 + S02**.

---

## 10. Auditoria de Riscos

1. **Retenção — loop repetitivo e cansaço de segurar** (crítica comum a Mining Simulator 2 e Pickaxe Tycoon). *Mitigação:* fases que mudam o bloco (S01), blocos raros aleatórios (S01/S11), coleção (S10) e o chefão (variação rara, S01) quebram a repetição; o tempo de cada bloco antes de sumir precisa ser justo (frustração se raro sumir sempre) e será calibrado no aprofundamento de S01/S02; rebirth (S06) dá meta longa.
2. **Economia — inflação de números e "parede" de grind.** Multiplicadores de ferramenta × extratores × rebirth crescem rápido. *Mitigação:* todo número fica para o `ECONOMY.md`, com constantes centralizadas e simulação fora do Studio antes de codar.
3. **Monetização — percepção de pay-to-win** (crítica forte a Steal a Brainrot). *Mitigação:* passes de conveniência e cosméticos; nada exclusivo pago no núcleo; `PolicyService` antes de itens aleatórios pagos; sem dark patterns.
4. **Mobile — UI lotada e lag com muitos efeitos.** *Mitigação:* S18 mobile-first, orçamento de partículas e reciclagem de VFX no ARCHITECTURE, opção de reduzir efeitos (S21).
5. **Social — caverna vira lugar de frustração** (veteranos pegam tudo, criança perde sempre). *Mitigação:* entrada por nível, pouco ganho para quem está muito acima do nível da etapa, fragmento para quem ajudou, ondas frequentes.
6. **Segurança — autoclicker e exploits de dinheiro** (muitos relatos em Steal a Brainrot). *Mitigação:* quebra validada no servidor com limite de taxa por jogador, recompensa nunca calculada no cliente, renda offline pelo relógio do servidor; quebra automática oferecida de forma legítima (S15/S22) reduz o incentivo ao autoclicker.

---

## Fontes

- Throw Food For Animals — guia: https://bloxodes.com/articles/throw-food-for-animals-beginners-guide
- Steal a Brainrot — visão geral e recepção: https://www.wikiwand.com/en/articles/Steal_a_Brainrot
- Steal an Egg — mecânicas: https://allthings.how/steal-an-egg-hidden-secrets-roblox/
- Break a Lucky Block — guia: https://techwiser.com/break-a-lucky-block-beginner-guide/
- One Block (Roblox) — guia: https://www.sportskeeda.com/roblox-news/one-block-a-beginner-s-guide
- Pickaxe Tycoon vs Mining Simulator 2: https://earnaldo.com/blog/pickaxe-tycoon-vs-mining-simulator-2
- Steal an Egg — biomas e requisitos: https://allthings.how/every-steal-an-egg-biome-and-its-speed-requirement/
