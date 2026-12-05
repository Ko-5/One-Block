# S01 + S02 — Bloco aleatório e Ferramentas (picaretas e brocas)

**Versão:** v0.8 — APROVADA em 05/12 (com 1 pendência aberta, §7)
**Histórico:**
- v0.8 (05/12): ECONOMY v0.2 aprovado. Preço das picaretas: ×4–5 por degrau só no Prado e no Doce, **×2,4–2,8 do Cristal em diante** (substitui o "×4 a ×6" de 4.2); tabela final no ECONOMY §6.1. Broca offline a **25 %** (4.5). Picareta 2 em ~1 min (meta de 45 s de 4.6 aceita como ~1 min). Rebirth (4.8) detalhado no ECONOMY §9.
- v0.7 (05/12): decisão do Guilherme no S04: o **chefão** não tem área própria; é uma **variação rara do bloco**, como tamanho e material. Qualquer bloco pode nascer chefão, com **valor multiplicado e vida aumentada** (nova camada 3.7.2.1). Números aprovados pelo Guilherme: 1 em 250, vida ×6, valor ×10, até 60 s. Substitui o "chefe-bloco do servidor" (GDD v0.7).
- v0.6 (05/12): ajustes vindos do S05 (respostas do Guilherme): reserva cheia → **venda rápida de 35 %** em vez de só o dinheiro na hora (3.6); a **broca continua quebrando offline**, mais devagar (4.5, detalhe em S05 §7.2).
- v0.5 (05/12): Guilherme aprovou tamanhos (5), materiais (4) e peso oculto + golpe de sorte. Documento APROVADO. Pendência registrada: mecânica de a picareta "quebrar"/desgastar ao coletar blocos mais fortes.
- v0.4 (05/12): pedido do Guilherme de aleatoriedade mais rica. **Fim do cadeado fixo:** bloco acima do nível vira **desafio** com chance de quebrar (dano reduzido + golpes de sorte), e só fica trancado quando a chance é quase zero. Novas **variações**: **peso oculto** (como o peso em kg dos ovos de Steal an Egg) e duas camadas (tamanho: Pequeno → Colossal; material: Prata, Ouro, Diamante, Arco-íris) que mudam valor, vida e tempo. Nova seção 3.7 com a matemática e exemplos.
- v0.3 (05/12): nova divisão do sorteio por bioma, pedida pelo Guilherme: **65 % bioma atual**, o resto entre biomas anteriores e **Comuns do próximo bioma** (3.4.1); a "prévia" da v0.1 vira esses Comuns. **Estrelas somem** ao trocar de ferramenta (DECIDIDO).
- v0.2 — Respostas do Guilherme (05/12): 15 níveis mantidos (planejamento livre); virada de bioma **automática**; blocos de **biomas anteriores continuam saindo** no sorteio, com chance menor (nova seção 3.4.1); **sem botão Pular**; **uma broca** por jogador; rebirth **volta a picareta ao nível 1**. Estrelas (4.7) e Bloco salvo (3.5) reexplicados de forma simples e perguntados de novo.
  - v0.2 (complemento 05/12): **Bloco salvo** ganho jogando (missões, presente diário, eventos) **e também à venda por Robux**.
- v0.1 — Primeiro aprofundamento de S01 (bloco aleatório: raridades, biomas, sorteio, tempo para sumir, blocos acima do nível) e S02 (picaretas e brocas: níveis, poder, segurar para quebrar, melhorias). Todos os números são [SUPOSIÇÃO] e ficam centralizados para ajuste no playtest e no `ECONOMY.md`.

> **Base:** GDD v0.6 (APROVADO como índice). Este documento só detalha S01 e S02. Extratores (S05), depósito (S23), ilha (S04), caverna (S28), rebirth (S06) e economia (S03) aparecem só onde se ligam a este sistema, sem serem detalhados.
> Nenhum código. Valores entre colchetes são chutes para o primeiro playtest.

---

## 1. Resumo em 5 linhas

1. A ilha está sempre em **um bioma** (Prado → Doce → Cristal → Lava → Espaço). O bioma define a **tabela de sorteio** dos blocos.
2. Cada bloco tem **raridade**, **nível mínimo de ferramenta**, **vida (HP)**, **valor** e **tempo para sumir**. Mais raro = nível maior, mais vida, mais valor, mais tempo na tela.
3. Você **segura** para quebrar; a picareta tira vida por segundo. A **broca** ajuda sozinha, mais fraca. Ferramenta abaixo do nível do bloco causa **menos dano**: o bloco vira um **desafio** (pode dar certo ou não). Só fica com cadeado quando a chance é quase zero.
4. Bloco não quebrado a tempo **some**; o próximo vem em menos de meio segundo. Cada bloco ainda pode vir com **tamanho** (Pequeno a Colossal) e **material** (Prata a Arco-íris): maior e mais brilhante = vale mais, mas é mais difícil.
5. Comprar picareta nova dobra o poder e sobe o nível; entre compras, **estrelas** (S25) dão melhorias pequenas e baratas. A picareta que abre o próximo bioma **transforma a ilha**.

---

## 2. O que as referências ensinam (sem copiar)

| Referência | Como fazem | O que adotamos | O que evitamos |
|---|---|---|---|
| **OneBlock (modo AOneBlock, Minecraft/BentoBox)** | O bloco é sorteado por **pesos** dentro da **fase** atual (chance = peso ÷ soma dos pesos). Fases têm duração em blocos. Existem **blocos fixos** garantidos em posições exatas da fase. Baús têm raridade própria (Comum 62 %, Incomum 25 %, Raro 9 %, Épico 4 %). | Sorteio por pesos por bioma; **blocos roteirizados** para o tutorial (os 10 primeiros); fases = biomas com virada marcante. | Fase que avança só por contagem (aqui avança pela ferramenta, que é o que o jogador compra). |
| **Break a Lucky Block (Roblox)** | Poder da picareta **dobra** a cada degrau (1, 2, 4, 8, 16, 32, 64...), preço sobe **4× a 10×** por degrau. Blocos por raridade com vida que cresce muito (6 → 30 → 250 → 600 → 1.250 → 2.500 HP). Blocos raros aparecem por tempo fixo (mítico a cada 5 min). | Poder ×2 por degrau, preço crescente; vida por raridade escalando forte; raros como evento visível. | Guardião/empurrões; picaretas fortes só por Robux (percepção de pay-to-win). |
| **Mine a Mountain (Roblox)** | 13 picaretas; **Poder** e **área** dobram a cada degrau; poder maior quebra blocos mais duros e libera minérios mais fundos. | Ferramenta como "chave": poder maior abre conteúdo novo. | Área de quebra (não se aplica: é um bloco por vez). |
| **My Drill Farm (Roblox)** | Brocas são a renda passiva e funcionam offline; variantes **douradas** rendem mais. | Broca como trabalho automático; variante brilhante (S24) como "uau". | Brocas só por caixa aleatória (aqui broca é escada de compra, sem sorte paga). |
| **Pickaxe Tycoon / Mining Simulator 2** (GDD §2) | Passes baratos de conveniência; começo lento e UI ruim no celular são as críticas. | Primeira picareta em < 60 s; segurar em vez de clicar (bom para polegar). | Começo lento. |

Fontes no fim do documento.

---

## 3. S01 — Bloco aleatório

### 3.1 Atributos de um tipo de bloco

| Atributo | O que é | Quem usa |
|---|---|---|
| `id` / nome | Ex.: Terra, Areia, Pedra | UI, índice (S10) |
| `bioma` | Prado, Doce, Cristal, Lava, Espaço | sorteio, caverna (S28) |
| `raridade` | Comum, Incomum, Raro, Épico, Lendário | cor, som, tempo, valor |
| `nivelMin` | Nível de ferramenta necessário para causar dano | S02 |
| `hp` | Vida; derivada da fórmula em 4.3 | S02 |
| `valor` | Valor-base do bloco (dinheiro na hora + o que o extrator paga) | S05 / ECONOMY |
| `peso` | Peso no sorteio do bioma | sorteio |
| `ttl` | Tempo na tela antes de sumir; derivado em 3.5 | este sistema |

Todos ficam numa **tabela única de dados** (constantes centralizadas, CONFIG §9).

### 3.2 Raridades [SUPOSIÇÃO]

| Raridade | Cor da borda | Peso no bioma | Chance aprox. | Nível mínimo (bioma começa em L) | Tempo de referência para quebrar* |
|---|---|---|---|---|---|
| Comum (2 tipos) | cinza | 35 + 25 | 60 % | L | 1,5 s |
| Incomum | verde | 20 | 20 % | L | 2,5 s |
| Raro | azul | 12 | 12 % | L+1 | 4 s |
| Épico | roxo | 6 | 6 % | L+1 | 6 s |
| Lendário | dourado/laranja | 2 | 2 % | L+2 | 9 s |

\* Tempo para quebrar **segurando**, com a picareta exatamente no nível mínimo do bloco, sem estrelas e sem broca. Ferramenta melhor quebra mais rápido (ver 4.3).

Variações de **tamanho** e **material** (inclui os blocos brilhantes do S24) rolam **depois** do tipo: ver 3.7.

### 3.3 Biomas e níveis [SUPOSIÇÃO]

Cada bioma cobre **3 níveis de ferramenta**. 5 biomas = **15 níveis** na v1 (Break a Lucky Block e Mine a Mountain têm de 9 a 13 degraus; 15 dá espaço para o rebirth sem acabar cedo).

| Bioma (tema ilhas no céu) | Níveis | Exemplos de bloco (nomes provisórios, arte decide) |
|---|---|---|
| 1. Prado nas nuvens | 1–3 | Terra, Areia (Comuns), Grama (Incomum), Pedra (Raro), Argila de nuvem (Épico), Bloco Arco-celeste (Lendário) |
| 2. Doce | 4–6 | Biscoito, Bala, Chocolate, Pirulito, ... |
| 3. Cristal | 7–9 | Quartzo, Ametista, Geodo, ... |
| 4. Lava | 10–12 | Basalto, Brasa, Obsidiana, ... |
| 5. Espaço | 13–15 | Poeira estelar, Meteorito, Núcleo de estrela, ... |

**Virada de bioma:** acontece **automaticamente** ao comprar a primeira picareta do bioma seguinte (nível 4, 7, 10, 13). É um momento de cerimônia: a ilha se transforma, nova música, nova tabela de blocos. **DECIDIDO (v0.2): automática.** Os blocos dos biomas anteriores não desaparecem: continuam saindo com chance menor (3.4.1). É também o melhor momento para captura de thumbnail (pilar 1). O detalhe visual da ilha fica em S04.

**Por que 3 níveis por bioma:** ao entrar num bioma (nível L), Raro e Épico estão 1 nível acima (desafio arriscado) e o Lendário 2 acima (muito difícil). A cada picareta do bioma, esses desafios ficam mais fáceis, até virarem blocos normais; e os Comuns do próximo bioma passam de impossíveis para arriscados (3.4.1 e 3.7). A vontade de subir existe o tempo todo, mas a parte difícil **diminui** conforme você investe.

### 3.4 Sorteio

1. O **servidor** sorteia o próximo bloco do jogador com o gerador aleatório do servidor (o cliente nunca sabe o próximo bloco antes).
2. Chance de cada tipo = peso ÷ soma dos pesos do bioma (modelo do AOneBlock).
3. **Sorte** (de eventos, chuva de sorte do multiplayer, poções futuras): multiplica os pesos de Raro para cima, e as chances de material (3.7), **só em blocos que não estão Impossíveis** para o jogador. Sorte nunca aumenta blocos impossíveis, para não virar frustração. Teto de sorte: +100 % [SUPOSIÇÃO].
4. **Regras anti-frustração** (aplicadas depois do sorteio):
   - **Nunca dois blocos Impossíveis seguidos.** Se o sorteio der Impossível logo após outro, sorteia de novo.
   - **Anti-seca:** se passarem **30 blocos** sem nenhum Raro+ que não seja Impossível, o próximo é garantidamente Raro+ com chance Fácil ou Arriscado [SUPOSIÇÃO].
   - **Teto de impossíveis:** no máximo 20 % dos blocos numa janela de 20 podem ser Impossíveis [SUPOSIÇÃO]. Arriscados não têm teto (são a parte divertida), mas são vigiados pela telemetria.
5. **Blocos roteirizados (tutorial):** os 10 primeiros blocos da conta são fixos (ideia dos `fixedBlocks` do AOneBlock): Terra, Terra, Areia, Terra, Grama, *Pedra Pequena* (1 nível acima, mas pequena: ensina que dá para tentar) e depois uma *Pedra Normal* (quase impossível: aponta a loja), ... detalhado em S08.

### 3.4.1 De qual bioma vem o bloco (DECIDIDO v0.3, ideia do Guilherme)

O gerador não solta só blocos do bioma atual. Também vêm blocos dos **biomas anteriores** (quebram num toque e um raro antigo pode valer mais que um comum atual: surpresa boa) e **Comuns do próximo bioma**, que **não são trancados**: viram desafio. Com a picareta certa (a última do bioma) são arriscados; antes disso só os Pequenos têm chance; na primeira picareta do bioma são impossíveis (3.7).

**Como sorteia (2 passos):**
1. Primeiro sorteia **de qual bioma** vem o bloco [SUPOSIÇÃO]:
   - **65 %** bioma atual.
   - **10 %** Comuns do próximo bioma (nível L+3: desafio).
   - **25 %** biomas anteriores, divididos assim: cada bioma mais antigo tem **40 %** da chance do mais novo.
   - Se não existe anterior (Prado), esses 25 % voltam para o bioma atual. Se não existe próximo (Espaço), os 10 % voltam para o bioma atual.

| Você está no | Atual | Próximo (desafio) | Anteriores |
|---|---|---|---|
| Prado | 90 % | 10 % Doce | — |
| Doce | 65 % | 10 % Cristal | Prado 25 % |
| Cristal | 65 % | 10 % Lava | Doce 18 % · Prado 7 % |
| Lava | 65 % | 10 % Espaço | Cristal 16 % · Doce 6 % · Prado 3 % |
| Espaço | 75 % | — | Lava 15 % · Cristal 6 % · Doce 3 % · Prado 1 % |

2. Depois sorteia **o bloco dentro daquele bioma**, com os pesos normais de raridade (3.2). De um bioma antigo continua vindo mais Comum que Lendário. Do próximo bioma vêm só os 2 Comuns.

**Exemplo no Cristal:** em cada 100 blocos, uns 65 são de Cristal, 18 do Doce, 7 do Prado e 10 são Comuns de Lava (desafio). Dos 25 antigos, em média uns 5 são Raro ou melhor.

**Dificuldade no total:** a etiqueta de cada bloco (Fácil, Arriscado, Muito arriscado, Impossível) é calculada por bloco, com a ferramenta que você tem (3.7). Meta de telemetria [SUPOSIÇÃO]: ~65–75 % Fácil, 15–25 % Arriscado ou Muito arriscado, ≤ 15 % Impossível.

**Valor (só a ideia; números finais no ECONOMY):** o valor sobe por bioma e por raridade, de forma que um **Épico ou Lendário antigo vale mais que um Comum atual**, mas um Comum antigo vale pouco. Exemplo [SUPOSIÇÃO]: bioma ×8 de um para o próximo; raridade Comum ×1, Incomum ×2, Raro ×5, Épico ×12, Lendário ×40. Então um Lendário do Doce (8 × 40 = 320) vale mais que um Comum do Cristal (64 × 1 = 64), e um Comum do Doce (8) vale bem menos.

**Regras que continuam valendo:** a sorte também ajuda os raros antigos (são todos Fáceis) e não aumenta os Impossíveis; o anti-seca conta só raros quebráveis do bioma atual; blocos antigos usam o TTL normal da raridade.

**Por que isso é bom:** o índice (S10) continua completável sem voltar de bioma; e o jogador sente a força da picareta nova quando um bloco antigo explode num toque.

### 3.5 Tempo para sumir (TTL)

- **Fórmula:** `ttl = limitar(2,5 × tempoReferência, mínimo 6 s, máximo 25 s)` [SUPOSIÇÃO].
  - Comum 6 s · Incomum 6,3 s · Raro 10 s · Épico 15 s · Lendário 22,5 s.
  - Ou seja: com a picareta mínima e sem ajuda, o jogador tem **2,5× o tempo necessário**. Quem tem a picareta certa nunca perde um bloco por falta de tempo se estiver segurando.
- **Multiplicadores de tempo:** tamanho e material aumentam o tempo (3.7). Teto geral: 45 s.
- **Bloco Impossível:** fica só **3 s** em "vitrine" (gira devagar, cadeado e "Precisa de Picareta nível X") e some com efeito. **Sem botão Pular (DECIDIDO v0.2).**
- **Bloco Arriscado ou Muito arriscado:** se você **não começar a segurar em 3 s**, ele vai embora sozinho (você decidiu não arriscar). Se começar, ele fica o tempo normal: a aposta é o **tempo** (enquanto tenta, nenhum outro bloco vem).
- **Intervalo entre blocos:** 0,4 s [SUPOSIÇÃO] com animação de "surgir" (cai de cima e quica).
- **Visual do tempo:** anel em volta do bloco que vai esvaziando; nos últimos 25 % pisca e toca um tique crescente. Rachaduras em 4 estágios mostram a vida restante (convenção do gênero de mineração).
- **Progresso não se perde ao soltar:** se você soltar e voltar a segurar, a vida tirada continua. Só some quando o tempo acaba.
- **Bloco salvo (S27), explicado de forma simples:** é um item que **para o relógio** do bloco. Exemplo: aparece um Lendário, que você leva 9 s para quebrar, mas você chegou atrasado e só sobram 4 s no anel. Você toca no botão "Salvar bloco": o anel congela por 15 s [SUPOSIÇÃO] e você quebra com calma. Você guarda alguns na mochila e usa quando aparecer algo que não quer perder.
  - **DECIDIDO (v0.2):** ganho jogando (missões, presente diário, eventos) **e à venda por Robux** (produto de uso único, S15). É item fixo, não aleatório; jogo é solo, então não dá vantagem sobre outros jogadores. Preço e pacotes no ECONOMY.

### 3.6 Quando o bloco é quebrado

1. Servidor confirma a quebra.
2. Paga o **dinheiro na hora** (uma fração pequena do valor, definida no ECONOMY).
3. O bloco cai na **esteira dos extratores** (S05). Esteira cheia → **depósito** (S23). Tudo cheio → o bloco mais barato guardado (ou o próprio bloco novo, se for o mais barato) é vendido na hora por **35 %** do valor (venda rápida). (Detalhe em S05 §4.3.)
4. Registra no **índice** (S10) se for a primeira vez.
5. Sorteia o próximo bloco.


### 3.7 Aleatoriedade em camadas: desafio e variações (NOVO v0.4)

**Ideia:** como o peso dos ovos em Steal an Egg (ovo maior vale mais, mas deixa você mais lento e é mais fácil perder), aqui **bloco maior ou mais precioso vale mais, mas tem mais vida**, e o relógio não cresce na mesma proporção. Então cada bloco é uma pequena aposta: dá tempo ou não? Não copiamos o peso nem a perseguição; usamos vida contra relógio, que é o nosso conflito.

**Ordem do sorteio de um bloco (tudo no servidor):**
1. Bioma (3.4.1) → 2. Tipo e raridade (3.2) → 3. **Tamanho** → 4. **Material** → 5. **Chefão** (3.7.2.1) → 6. Cálculo da **chance** com a ferramenta atual → 7. Etiqueta na tela.

#### 3.7.1 Camada 1 — Tamanho (todo bloco tem um) [SUPOSIÇÃO]

| Tamanho | Chance | Escala visual | Vida | Valor | Tempo |
|---|---|---|---|---|---|
| Pequeno | 20 % | 0,7× | ×0,5 | ×0,5 | ×1 |
| Normal | 62 % | 1× | ×1 | ×1 | ×1 |
| Grande | 14 % | 1,4× | ×2 | ×2,5 | ×1,2 |
| Gigante | 3,5 % | 2× | ×4 | ×6 | ×1,5 |
| Colossal | 0,5 % | 2,8× | ×8 | ×15 | ×2 |

O valor cresce **mais rápido** que a vida: tentar o grande sempre compensa, se der tempo. O Pequeno vale menos, mas é a porta de entrada para blocos acima do nível.

**Peso oculto (a fonte principal de incerteza).** Dentro do tamanho, cada bloco tem um **peso** sorteado entre **0,7× e 1,3×** do peso médio daquele tamanho [SUPOSIÇÃO]. Vida e valor acompanham o peso. Você vê o tamanho (escala), mas **não o peso exato**: dois blocos "Grandes" podem ser um leve e um pesado. O peso aparece em kg quando o bloco quebra ("Pedra Grande, 3,4 kg!"), e o **recorde de peso** de cada tipo fica guardado (meta de coleção para S10, como os recordes de peso de Grow a Garden).

#### 3.7.2 Camada 2 — Material (no máximo um por bloco) [SUPOSIÇÃO]

| Material | Chance | Vida | Valor | Tempo | Visual |
|---|---|---|---|---|---|
| Normal | resto | ×1 | ×1 | ×1 | — |
| Prata | 1 em 40 | ×1,25 | ×2 | ×1 | brilho prateado |
| Ouro | 1 em 200 | ×1,5 | ×5 | ×1,5 | dourado + partículas |
| Diamante | 1 em 1.000 | ×2 | ×12 | ×1,5 | cristalino + som próprio |
| Arco-íris | 1 em 5.000 | ×2,5 | ×30 | ×2 | cores girando + anúncio no servidor |
| Materiais de evento (S13) | só no evento | mesma regra | — | — | ex.: Gelo, Elétrico |

Um bloco tem **um** material (como as mutações em Steal a Brainrot), e o tamanho multiplica por cima (como o tamanho em Steal an Egg e em Grow a Garden).

#### 3.7.2.1 Camada 3 — Chefão (DECIDIDO v0.7, ideia do Guilherme; números aprovados em 05/12, ajustáveis no playtest)

O chefão **não é uma tela nem uma área**: é mais uma variação que pode cair em **qualquer** bloco do sorteio, igual a tamanho e material.

| Atributo | Valor |
|---|---|
| Chance | **1 em 250** blocos (0,4 %) |
| Vida | **×6** |
| Valor | **×10** |
| Tempo para sumir | **×2,5**, com teto próprio de **60 s** (o resto continua com teto de 45 s) |
| Combina com | tamanho, peso e material (multiplica por cima) |
| Visual | coroa em cima do bloco, **barra de vida grande** no topo da tela, música curta de chefe, tremor leve ao aparecer |
| Anúncio | entra no alerta de raro do servidor (multiplayer 5) quando o valor final passar de ×30 |
| Broca | ajuda enquanto você segura, mas sozinha não quebra chefão (TTL acaba antes) |
| Proteção | chefão **nunca nasce Impossível**: se a ferramenta não tiver chance, o bloco sai normal (sem coroa). Assim todo chefão que aparece é um desafio possível. |

**Exemplo concreto (Prado, Picareta 2):** cai uma **Pedra Chefão** (Raro, Normal). Uma Pedra normal tem 4 s de quebra e vale $50. O chefão tem **vida ×6** (24 s de quebra com a Picareta 2) e some em **60 s** (teto), então é **Fácil** se você segurar. Ele vale **$500**: $50 na hora (10 %) e $450 no extrator (2 min 30 s a $3/s). Se ele vier Grande e de Ouro: vida 6 × 2 × 1,5 = ×18 (72 s, mais que o tempo) → Arriscado/Impossível; com Picareta 3 cai para 36 s → Arriscado, e vale 50 × 10 × 2,5 × 5 = **$6.250**.

#### 3.7.3 Como tudo se combina

- `vida = vidaBase(bioma, raridade) × tamanho × peso × material × chefão`
- `valor = valorBase(bioma, raridade) × tamanho × peso × material × chefão`
- `tempo = tempoBase(raridade) × tamanho × material × chefão` (teto 45 s; chefão 60 s)
- Exemplo extremo: **Lendário Colossal Arco-íris** = vida ×20, valor ×450, tempo ×4 (limitado a 45 s). Quase sempre exige ferramenta acima do nível do bloco, estrelas e um Bloco salvo. Vira história para contar.
- Para o ECONOMY: em média, tamanho multiplica o valor por **~1,36**, material por **~1,06** e chefão por **~1,04** [SUPOSIÇÃO].

#### 3.7.4 Desafio: ferramenta abaixo do nível do bloco

A picareta abaixo do nível **ainda causa dano, mas reduzido** (substitui o "não causa dano" da v0.3):

| Diferença de nível | Dano |
|---|---|
| 0 ou ferramenta acima | 100 % |
| 1 abaixo | 50 % |
| 2 abaixo | 25 % |
| 3 abaixo | 10 % |
| 4 ou mais | 0 % (cadeado) |

A **broca não faz desafios**: só age em bloco do nível dela ou abaixo (quem está parado não arrisca).

#### 3.7.5 Golpe de sorte (tempero, não a base)

Enquanto você segura, a cada 0,5 s o servidor rola um **golpe de sorte**: 10 % de chance de aquele trecho causar **3× o dano** [SUPOSIÇÃO], com faísca, número grande e som. Em média dá +20 % de dano. Em tentativas longas ele quase se anula (são muitos golpes), então a incerteza de verdade vem do **peso oculto**; o golpe de sorte dá emoção e é onde a **Sorte** (eventos, chuva de sorte) age, aumentando a chance.

#### 3.7.6 Etiqueta de chance (o jogador decide antes de tentar)

O servidor calcula a chance de quebrar a tempo com a ferramenta, as estrelas, o peso possível e os golpes de sorte (tabela pré-calculada por simulação no Lune, não na hora; sem olhar o peso real, senão a etiqueta entregaria o segredo), e mostra uma etiqueta acima do bloco:

| Etiqueta | Chance de quebrar | O que acontece |
|---|---|---|
| Fácil (verde) | ≥ 90 % | bloco normal |
| Arriscado (amarelo) | 40–90 % | se não segurar em 3 s, vai embora |
| Muito arriscado (laranja) | 5–40 % | idem |
| Impossível (cadeado) | < 5 % | 3 s de vitrine e some |

Mostra só a etiqueta, sem porcentagem exata (mais simples para criança e evita prometer um número).

#### 3.7.7 Exemplos (simulação rápida de 20 mil tentativas por caso, com 0,75 s de reação) [SUPOSIÇÃO]

| Situação | Chance | Etiqueta |
|---|---|---|
| Picareta 1, Pedra (Raro, nível 2) Pequena | ~93 % | Fácil |
| Picareta 1, Pedra Normal | ~3 % | Impossível (aponta a loja) |
| Comum do próximo bioma, você na última picareta do bioma, Normal | ~50 % | Arriscado |
| o mesmo, com 5 estrelas | ~97 % | Fácil |
| Comum do próximo bioma Pequeno, 2ª picareta do bioma, 5 estrelas | ~13 % | Muito arriscado |
| Comum do próximo bioma, 1ª picareta do bioma | 0 % | Impossível |
| Comum do seu nível, Colossal | ~65 % | Arriscado |
| Lendário do seu nível, Gigante | ~65 % | Arriscado |
| Lendário do seu nível, Colossal | ~6 % | Muito arriscado |
| o mesmo, com 5 estrelas | ~67 % | Arriscado |
| Qualquer Arriscado + Bloco salvo (+15 s) | — | quase sempre vira Fácil |

#### 3.7.8 Regras de proteção

- Material Ouro ou melhor **nunca** cai num bloco Impossível: se cair, o tamanho é re-sorteado para Pequeno; se ainda for Impossível, o material vira Prata. (Ver Ouro sumir sem chance nenhuma só frustra.)
- Anúncio no servidor (alerta de raro): Arco-íris, Colossal, ou qualquer bloco com multiplicador de valor ≥ ×30 [SUPOSIÇÃO].
- Índice (S10): tamanhos e materiais podem virar "selos" extras em cada bloco; decidir em S10.
- Telemetria: tentativas e acertos por etiqueta (meta: Arriscado acerta 50–75 % na prática) para ajustar dano reduzido e golpes de sorte.
---

## 4. S02 — Ferramentas: picaretas e brocas

### 4.1 Dois atributos por ferramenta

- **Nível (1–15):** define o dano cheio. Abaixo do `nivelMin` do bloco, o dano cai (50 %, 25 %, 10 %, e zero a partir de 4 níveis abaixo); ver 3.7.4.
- **Poder:** vida tirada por segundo enquanto age.

### 4.2 Picareta (a sua mão)

| Item | Regra [SUPOSIÇÃO] |
|---|---|
| Escada | 15 picaretas, uma por nível. Picareta 1 é grátis e você já nasce com ela. |
| Poder | `poderPicareta(N) = 2^(N−1)` (1, 2, 4, 8, ... 16.384). Dobra a cada degrau, como em Break a Lucky Block e Mine a Mountain. |
| Preço | Cresce mais que o poder (×4 a ×6 por degrau). O valor exato sai do `ECONOMY.md`, a partir das **metas de ritmo** em 4.6. |
| Compra | Só na ordem (não dá para pular). A nova substitui a antiga; a antiga não tem uso. |
| Como age | Só enquanto o jogador **segura** e está perto do bloco (raio de 14 studs, medido no servidor) [SUPOSIÇÃO]. |

### 4.3 Vida do bloco e tempo de quebra

- `hp(bloco) = poderPicareta(nivelMin) × tempoReferência(raridade)`
- `tempoDeQuebra = hp ÷ (poderPicareta × bônusEstrelas × redução de nível × golpes de sorte + poderBroca, se a broca tiver nível)`; hp já inclui tamanho e material (3.7.3).
- Consequência: **cada picareta nova corta pela metade** o tempo de quebra dos blocos que você já quebrava. Exemplo (Prado): Pedra (Raro, nível 2) leva 4 s com a Picareta 2, 2 s com a 3 e 1 s com a 4.
- Blocos de biomas anteriores voltam com 25 % de chance e quebram quase na hora (3.4.1): é a vitória fácil no meio dos desafios.

### 4.4 Segurar para quebrar (e "tempo máximo")

Leitura adotada do pedido: **o tempo máximo de segurar é o TTL do bloco** (3.5). Não há cansaço nem limite extra de segurar.

- **Entrada (Input Action System, pilar 8):** celular = segurar em qualquer ponto livre da tela **ou** no botão grande "Quebrar" no canto do polegar; PC = segurar o botão do mouse ou espaço; controle = gatilho direito. Uma única ação `Quebrar` com três ligações.
- **Câmera e personagem:** ao segurar, o personagem vira para o bloco sozinho; se estiver longe, aparece uma seta "volte para o bloco".
- **Ritmo visual:** o personagem bate em ciclo de ~0,35 s [SUPOSIÇÃO] só para animação e som; o dano é contínuo (vida por segundo), então quebra o mesmo bloco no mesmo tempo em celular lento ou PC rápido.
- **Autoridade:** o cliente mostra as rachaduras na hora (sem esperar o servidor); o servidor calcula a vida tirada pelo **tempo real segurando** × poder, com tolerância de latência, e é quem confirma a quebra. Autoclicker não ganha nada (segurar já é o máximo). Detalhe técnico no ARCHITECTURE.
- **Passe de quebra automática (S15):** se existir, equivale a "segurar sozinho" enquanto o jogador está na ilha. Não aumenta poder.

### 4.5 Broca (ajuda automática, mais fraca)

| Item | Regra [SUPOSIÇÃO] |
|---|---|
| O que é | Uma máquina fixa ao lado do bloco, na ilha. **Uma broca por jogador (DECIDIDO v0.2).** |
| Escada | Níveis 1–15, compra separada. Primeira broca liberada depois da Picareta 2 (≈ minuto 3 a 5). |
| Poder | `poderBroca(N) = 30 % × poderPicareta(N)`. |
| Nível | Mesma regra da picareta: só age em bloco com `nivelMin ≤ nívelBroca`. |
| Quando age | **Sempre** que há um bloco que ela alcança, segurando ou não. Quando você segura junto, os poderes **somam**. |
| Efeito no ritmo | Sozinha, uma broca do nível do bloco quebra **Comuns** antes de sumirem (5 s de 6 s), mas **não** Incomuns e raros. Ou seja: quem está parado só junta o básico; o valioso exige você segurando. |
| Na caverna (S28) | Não funciona (caverna é ativa) [SUPOSIÇÃO]. |
| Offline | Continua quebrando, a **50 %** do ritmo, com teto de **8 h** [SUPOSIÇÃO]; os blocos seguem para a esteira e o dinheiro vai para o Cofre. Detalhe em S05 §7.2. |

### 4.6 Metas de ritmo (para o ECONOMY calcular preços) [SUPOSIÇÃO]

Tempo de jogo **ativo** acumulado, jogador grátis, sem rebirth, para comprar:

| Marco | Meta | Por quê |
|---|---|---|
| Picareta 2 | ≤ 45 s | FTUE: primeira compra antes de 60 s (pilar 2) |
| Broca 1 | 3–5 min | segunda novidade dentro da primeira sessão |
| Picareta 3 | ~5 min | primeiro bioma "completo" |
| Picareta 4 → bioma Doce | 12–15 min | primeira virada de ilha ainda na 1ª sessão (D1) |
| Picareta 7 → bioma Cristal | ~1 h 30 | meta do D1–D3 |
| Picareta 10 → bioma Lava | ~5 h | meta da 1ª semana (D7) |
| Picareta 13 → bioma Espaço | ~12 h | onde o rebirth (S06) passa a valer muito a pena |
| Picareta 15 | ~20 h | teto pré-rebirth; motor longo vem de S06/S10/S28 (D30) |

Regra de projeto: entre duas compras grandes, **sempre existe uma compra pequena** (estrela) que cabe em 1–3 min de jogo.

### 4.7 Melhorias da ferramenta atual — Estrelas (S25)

| Item | Regra [SUPOSIÇÃO] |
|---|---|
| Em palavras simples | Estrela = **melhorar a picareta que você já tem**, sem trocar por outra. Exemplo: você tem a Picareta 3 e a Picareta 4 custa 1.000. Enquanto junta os 1.000, compra 1 estrela por 40, depois outra por 80... cada uma deixa a sua Picareta 3 **10 % mais rápida**. É o que outros simuladores chamam de "upgrade" da ferramenta. |
| O que é | Cada picareta e cada broca têm **5 estrelas** compráveis. |
| Efeito | +10 % de poder por estrela (máx. +50 %). Não muda o nível. |
| Preço | Estrela k custa `4 % × k × preço da próxima ferramenta`. As 5 juntas custam 60 % da próxima, e dão +50 % (a próxima dá +100 % e mais um nível): a próxima ferramenta continua sendo a melhor compra, a estrela é o "degrau pequeno". |
| Ao comprar a próxima ferramenta | **DECIDIDO (v0.3): as estrelas somem**, porque pertencem à picareta antiga. A loja avisa antes e mostra que a nova sem estrelas já é mais forte que a antiga com 5 (×2 contra ×1,5). |

### 4.8 Rebirth (só a ligação)

**DECIDIDO (v0.2):** o rebirth volta picareta e broca para o **nível 1** e a ilha para o Prado, em troca de multiplicador permanente. O resto (o que mais reinicia, tamanho do multiplicador) fica para S06.

---

## 5. Ligações com outros sistemas (sem detalhar)

| Sistema | O que S01/S02 entrega | O que fica para lá |
|---|---|---|
| S05 Extratores + S23 Depósito | Bloco quebrado com `raridade`, `valor`, variante | Tempo de extração, quanto paga, tamanho da fila/depósito |
| S04 Ilha | Bioma atual e momento da virada | Visual da ilha, terreno, slots |
| S28 Caverna | Mesma escala de níveis (etapa = bioma = níveis), mesmo `poderPicareta` | Veios, ondas, tremor |
| S10 Índice | Lista de tipos por bioma e raridade | Recompensas por página |
| S11 Blocos especiais / S24 Brilhantes | Ponto do sorteio onde entram e regra de TTL | Prêmios e chances finais |
| S27 Bloco salvo | Efeito: pausa o TTL | Como se ganha |
| Multiplayer (alerta de raro, chuva de sorte, meta do servidor) | Gatilho "Lendário/brilhante quebrado" e o multiplicador de sorte | Duração, tamanho do bônus |
| S03/ECONOMY | Valores, metas de ritmo, fórmula de poder | Preços e valores finais |
| S19 Telemetria | Eventos listados em 6 | Implementação |

---

## 6. Os 10 pilares neste sistema

| Pilar | Como S01/S02 atende |
|---|---|
| 1. CTR | Virada de bioma e Lendário dourado são as cenas de thumbnail ("de um bloco de terra a um núcleo de estrela"). |
| 2. Primeiros 180 s | 10 blocos roteirizados; primeira quebra em ~1,5 s; desafio ensinado no bloco 6; Picareta 2 em ≤ 45 s. |
| 3. Retenção | 3 camadas: segurar (segundos) → comprar estrela/ferramenta (minutos) → virar bioma (horas/dias). Metas D1/D7/D30 na tabela 4.6. |
| 4. Game feel | Rachaduras no cliente sem esperar servidor, hitstop curto (~6 ms) na quebra, tremor leve só em Épico+ (desligável), som por raridade, VFX reciclado. Detalhe em S17. |
| 5. Economia | Ferramentas são o principal sumidouro; estrelas criam sumidouro contínuo; preços via ECONOMY a partir de 4.6. |
| 6. Social | Quebra de Lendário/brilhante dispara o alerta do servidor; ilha de bioma alto é vitrine para visitas. |
| 7. Telemetria | `LogProgressionEvent` na virada de bioma; `LogEconomyEvent` em toda compra de ferramenta/estrela; `LogCustomEvent` para `block_broken`, `block_expired` (com raridade, tamanho, material e etiqueta), `challenge_attempt`/`challenge_result` por etiqueta. Taxa de bloco perdido por raridade é o principal sinal de balanceamento. |
| 8. Mobile | Segurar em qualquer ponto da tela; botão grande no polegar; uma ação para toque/mouse/controle. |
| 9. Segurança | Sorteio, dano, quebra e pagamento só no servidor; dano calculado por tempo, não por clique; distância pelo `HumanoidRootPart`; limite de taxa nos remotos de segurar. |
| 10. Ética | Nenhuma sorte paga neste sistema. Bloco salvo vendido por Robux é item fixo (não aleatório), sem linguagem de pressão no botão ("Ver Preço"). Se no futuro houver poção de sorte por Robux, ela entra na checagem de `PolicyService` (item aleatório pago) no S15. Sem contador falso. |

---

## 7. Perguntas abertas (para você decidir)

**Respondidas em 05/12 (v0.2):** 15 níveis mantidos · virada automática · biomas antigos continuam saindo (3.4.1) · sem botão Pular · uma broca · rebirth volta ao nível 1 · bloco salvo ganho jogando e vendido por Robux · estrelas somem ao trocar de ferramenta · sorteio 65 % atual / 25 % anteriores / 10 % Comuns do próximo.

**Respondidas em 05/12 (v0.5):** 5 tamanhos · 4 materiais · peso oculto + golpe de sorte.

**Pendência aberta (pensar depois, não detalhada):**
- **Picareta que "quebra" ou se desgasta** ao coletar blocos mais fortes (ex.: em desafios acima do nível). Ideia do Guilherme, a desenhar num aprofundamento próprio. Ao detalhar, conferir o impacto em: desafios (3.7.4), estrelas (4.7), monetização (S15, sem virar pay-to-win) e frustração do público casual.
---

## 8. Auditoria de Riscos

1. **Retenção — frustração de ver blocos sumindo.** Se raros somem sempre, o jogador desiste. *Mitigação:* TTL é 2,5× o tempo necessário com a ferramenta certa; progresso não se perde ao soltar; nunca dois Impossíveis seguidos; teto de 20 % de Impossíveis; Impossível fica só 3 s; Arriscado vai embora sozinho se você não quiser tentar; Ouro+ nunca é Impossível; anti-seca de 30 blocos; blocos de biomas antigos que quebram num toque dão vitórias fáceis no meio; telemetria de "bloco perdido por raridade" com alvo de < 10 % de perda para quem está no nível [SUPOSIÇÃO].
2. **Retenção — "segurar" cansa e fica repetitivo.** *Mitigação:* cada compra corta o tempo pela metade (sensação clara de ficar forte); broca faz o básico sozinha; raridades com som e luz próprios; virada de bioma a cada 3 picaretas; passe de quebra automática legítimo (S15) para quem prefere.
3. **Economia — números dobrando explodem rápido.** Poder 2^14 e valores juntos podem gerar inflação e paredes de grind. *Mitigação:* preços e valores não estão aqui: saem do `ECONOMY.md` a partir das metas de ritmo (4.6) e de uma simulação fora do Studio (Lune) antes de codar; todas as constantes numa tabela central.
4. **Mobile — segurar conflita com câmera e UI.** No celular, segurar na tela também gira a câmera. *Mitigação:* botão "Quebrar" dedicado no polegar como opção principal; segurar na tela só em área livre; teste em celular emulado obrigatório no critério de pronto; [VERIFICAR NO STUDIO] como o Input Action System trata toque longo junto com o controle de câmera.
5. **Clareza — aleatoriedade demais confunde criança.** Tamanho, peso, material, desafio e golpe de sorte são 5 camadas. *Mitigação:* o jogador só precisa ler **uma** etiqueta colorida (Fácil, Arriscado, Impossível); tamanho e material são visuais (escala e brilho), sem texto; o tutorial (S08) apresenta uma camada por vez.
6. **Segurança — autoclicker, macro e quebra falsa.** *Mitigação:* dano por tempo segurando (clicar rápido não ajuda), servidor decide sorteio, tamanho, material, golpes de sorte, dano, quebra e pagamento; distância medida no servidor; limite de taxa nos remotos de início/fim de segurar; o cliente não conhece o próximo bloco; nenhum valor de recompensa vem do cliente.

---

## Fontes

- OneBlock (AOneBlock / BentoBox) — fases, pesos, blocos fixos, raridade de baús: https://docs.bentobox.world/en/latest/gamemodes/AOneBlock/Phases/
- Break a Lucky Block — picaretas, poder e preço por degrau: https://www.ofzenandcomputing.com/break-a-lucky-block-pickaxes-guide/
- Break a Lucky Block — tipos de bloco, vida por raridade e tempos de aparição: https://techwiser.com/break-a-lucky-block-all-block-types/
- Mine a Mountain — poder e área das picaretas: https://allthings.how/mine-a-mountain-pickaxes-every-pick-with-power-and-mine-size/
- My Drill Farm — brocas como renda passiva, variantes douradas: https://allthings.how/how-to-upgrade-drills-in-roblox-my-drill-farm-noob-to-mythic/
- Steal an Egg — ovos maiores valem mais e pesam mais (deixam o jogador lento); tamanho sorteado separado da mutação de cor: https://rblxguide.com/games/steal-an-egg/mechanics
- Steal a Brainrot — uma mutação por item (Ouro 1,25×, Diamante 1,5×, Arco-íris 10×...), traços somam por cima: https://www.eldorado.gg/blog/steal-a-brainrot-mutations-guide/
- Grow a Garden — variante base (Ouro, Arco-íris) multiplica e tamanho/peso aumenta o valor: https://allthings.how/stacking-mutations-in-grow-a-garden-2-how-the-multiplier-math-works/
- Demais referências (Pickaxe Tycoon, Mining Simulator 2): ver Fontes do GDD.
