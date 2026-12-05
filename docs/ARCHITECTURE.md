# ARCHITECTURE — "One block" (nome provisório)

**Versão:** v0.3 — APROVADA em 05/12
**Histórico:**
- v0.3 (05/12): ECONOMY v0.2 aprovado: `OfflineSim` usa broca offline a **25 %** (constante em `Balance`); números do `Balance` vêm do ECONOMY §6; rebirth multiplica o **pagamento** (ECONOMY §9.1). Portão 2 fechado.
- v0.2 (05/12): Guilherme aprovou as propostas das 11 perguntas da §15: Blink; sem Server Authority; bloco da tela some ao sair; dinheiro sem centavos (fração guardada no servidor); sem RemoteFunction; `Currency` na Fatia 1; Rokit; limites de taxa da §6.3 e orçamento da §9 como ponto de partida; docs oficiais passam para `One Block/docs/` na Fatia 0; Fatia 0 feita por sessão no PC do Guilherme. Documento APROVADO. Código liberado com o `ECONOMY.md` aprovado em 05/12 (CONFIG §1).
- v0.1 (05/12): o repositório vai morar na pasta `C:\Users\guilh\One Block` do PC do Guilherme (hoje vazia); ele sobe para o GitHub depois. Primeira proposta do Portão 3. Stack, estrutura do repositório, mapa de módulos, modelo de dados salvo com migração, rede e segurança de cada remoto (com limites), servidor com 6 ilhas, relógio e renda offline, compras, telemetria com orçamento, orçamento de desempenho no celular, plano de fatias com critério de pronto e tabela de APIs a confirmar. Perguntas na §15.

> **Base:** CONFIG (§3 stack, §4 segurança, §5 APIs, §9 lições), GDD v0.7, S01-S02 v0.7, S04 v0.4 e S05 v0.5 (APROVADOS) e S08 v0.1 (PROPOSTA). Números de jogo (preços, valores, porcentagens) **não** moram aqui: vêm do `ECONOMY.md` e ficam numa tabela central no código. Sistemas ainda não aprofundados (S06 Rebirth, S07 Offline, S09–S16, S28 Caverna) aparecem só como "espaço reservado" no modelo de dados e nas fatias.
> **Regra deste documento:** nada de código. Todo nome de API está na tabela §13 e só pode ser usado depois de confirmado no Studio ou na documentação oficial. Bibliotecas de terceiros: ler o código-fonte da versão instalada antes de usar (CONFIG §5).

---

## 1. Resumo em 6 linhas

1. **O servidor decide tudo que dá dinheiro ou sorte**: sorteio do bloco, dano, quebra, extração, renda offline e compras. O cliente só mostra, anima e pede.
2. **Dados:** um perfil por jogador no **ProfileStore** (com trava de sessão), com **número de versão e migrações** desde o primeiro dia. Valores de bloco **não** são salvos: são recalculados da tabela central.
3. **Rede:** **Blink** (ou Zap, §15 P1) com eventos de mão única. Nenhuma `RemoteFunction`. Todo pedido do cliente passa pelo `Validate` (limite de taxa → tipos → estado → distância → permissão → aplica).
4. **Segurar para quebrar** é medido pelo **relógio do servidor** (hora em que o pedido chegou), não por cliques; autoclicker não ganha nada.
5. **Servidor de 6 ilhas:** a parte fixa da ilha (quadrados, máquinas, bloco central) é construída pelo servidor e vista por todos; o que se mexe (blocos na esteira, rachaduras, números) é desenhado por cada cliente a partir do estado enviado.
6. **Fatia 1** = base técnica sem gameplay (`DataService`, `Telemetry`, `RateLimiter`, `Validate`, `PolicyGate` + função única de moeda). Depois, uma fatia vertical por vez (§12).

---

## 2. O que as referências ensinam (sem copiar)

| Referência | O que mostra | O que adotamos |
|---|---|---|
| **ProfileStore (doc oficial)** | Trava de sessão contra duplicação; `Reconcile()` preenche campos novos do modelo; `OnSave` antes de cada salvamento; `StartSessionAsync` pode voltar `nil` em caso raro (a doc sugere expulsar o jogador); servidor pode cair sem o último salvamento. | `DataService` em volta do ProfileStore; carimbo de hora gravado em **todo** `OnSave` (não só na saída) para a renda offline não depender do último salvamento. |
| **Doc de Analytics da Roblox** | Limite **global** de `120 + 20 × jogadores conectados` envios por minuto; no máx. **100 nomes** de evento próprio, **3 campos** próprios, **10 tipos de recurso** na economia, **10 funis**. | Orçamento de ~**15 envios por jogador por minuto** com **soma por minuto** dos eventos frequentes (§9). Sem isso, a extração sozinha estouraria o limite. |
| **Server Authority (doc oficial)** | Feito para jogos competitivos com física (tiro, corrida, luta); exige `BindToSimulation`, `StreamingEnabled`, sinais adiados e cuidados com `Destroy` dentro da simulação. | **Não ligar** na v1 (§15 P2): o jogo não tem disputa física; a autoridade vem dos nossos remotos validados. |
| **Input Action System (doc oficial)** | Ação `Bool` com `Pressed`/`Released`, ligação de toque por `UIButton`, contextos com prioridade. | Ação única `Quebrar` com 3 ligações (toque, mouse/tecla, gatilho) que manda "comecei/parei de segurar". |
| **Jogos do gênero com muitos exploits** (Steal a Brainrot, GDD §2) | Automação e ganhos vindos do cliente. | Nenhum remoto do tipo "ganhei" ou "extraí"; recompensa só nasce no servidor. |

Fontes no fim do documento.

---

## 3. Stack e ferramentas (CONFIG §3)

| Camada | Escolha | Observação |
|---|---|---|
| Linguagem | Luau, `--!strict` em 100% dos arquivos | luau-lsp `analyze` sem erro é critério de pronto |
| Sincronização | Rojo | Código no Git; o place guarda só arte e mapa |
| Pacotes | Wally | Versões **fixas** no `wally.toml` |
| Gerenciador das ferramentas | Rokit [SUPOSIÇÃO: o CONFIG não define] | Fixa versões de Rojo, Wally, selene, StyLua, luau-lsp, Lune e Blink |
| Qualidade | selene + StyLua + luau-lsp | Rodados antes de cada commit |
| Testes de lógica pura | Lune + Jest-Lua | Fórmulas, sorteio, extração, offline, migrações, limitador |
| Dados | ProfileStore (trava de sessão) | Nunca para placar |
| Placares | `OrderedDataStore` por placar/temporada | §8.4 |
| Rede | **Blink** (proposta) ou Zap | §15 P1 |
| Limpeza | Trove | Um Trove por jogador e por ilha |
| UI | React-Luau + StyleSheet; textos numa tabela de localização | Vide fica como alternativa |
| Arquitetura | ModuleScripts desacoplados: serviços no servidor, controladores no cliente | **Sem** Jecs/Planck: ~6 ilhas × ~70 coisas = bem abaixo das ~300 entidades do CONFIG |

**Proibido (CONFIG):** Knit, Roact, Rodux, `UnionAsync`, `InvokeClient`, `wait()`/`spawn()` legados, recompensa no cliente. **Regra extra proposta:** nenhuma `RemoteFunction` (nem `InvokeServer`); pedido do cliente é evento de mão única e a resposta chega como atualização de estado.

---

## 4. Estrutura do repositório e mapa de módulos

### 4.1 Pastas [SUPOSIÇÃO de nomes]

Raiz = `C:\Users\guilh\One Block` (pasta local do Guilherme, conferida vazia em 05/12). É um repositório Git local desde a Fatia 0; o GitHub vem depois, quando o Guilherme quiser (push só quando ele pedir, CONFIG §7).

```
One Block/
├─ default.project.json        (Rojo)
├─ wally.toml · rokit.toml · selene.toml · stylua.toml · .gitignore (Packages/, *.rbxl de teste)
├─ net/                        (arquivos .blink: a definição de todos os remotos)
├─ src/
│  ├─ shared/                  (roda no servidor, no cliente e no Lune)
│  │  ├─ Balance/              (TODAS as constantes; preenchido pelo ECONOMY.md)
│  │  ├─ Logic/                (lógica pura, sem Instance: fórmulas, sorteio, extração, offline, chance)
│  │  ├─ Types.luau            (tipos do perfil e dos eventos)
│  │  └─ Net/                  (código gerado pelo Blink; não editar à mão)
│  ├─ server/
│  │  ├─ Core/                 (Fatia 1: DataService, Telemetry, RateLimiter, Validate, PolicyGate, Currency)
│  │  └─ Services/             (BlockService, ToolService, ExtractorService, IslandService, PlotService, ...)
│  └─ client/
│     ├─ Controllers/          (InputController, BlockView, BeltView, CameraController, ...)
│     └─ UI/                   (React-Luau: HUD, Ferraria, Cofre, Tutorial)
├─ tests/                      (Lune + Jest-Lua; um arquivo por módulo de Logic e Core)
└─ docs/                       (GDD, ECONOMY, ARCHITECTURE, systems/ quando o repositório existir)
```

### 4.2 Serviços do servidor

| Serviço | Faz | Sistema | Fatia |
|---|---|---|---|
| `DataService` | Abre/fecha perfil, migração, `Reconcile`, carimbo de hora no `OnSave`, expulsa se o perfil não abrir | S20 | 1 |
| `Telemetry` | Única porta para o `AnalyticsService`; soma por minuto; orçamento; modo de depuração no Studio | S19 | 1 |
| `RateLimiter` | Balde de fichas por jogador e por remoto; contador de suspeita | S20 | 1 |
| `Validate` | Ordem fixa do CONFIG §4; cada handler chama `Validate` antes de fazer qualquer coisa | S20 | 1 |
| `PolicyGate` | Consulta e guarda a política do jogador; bloqueia (por padrão) item aleatório pago e troca paga | S15 | 1 |
| `Currency` | **Função única** de entrada e saída de dinheiro; chama `Telemetry` (economia) | S03 | 1 |
| `Scheduler` | Um laço só no `Heartbeat` com passos fixos (10 Hz, 1 Hz, 1/60 Hz); nada de laço por jogador | — | 1 |
| `PlotService` | Dá um dos 6 lotes ao entrar, devolve ao sair | S04 | 4 |
| `BlockService` | Sorteio, etiqueta, TTL, segurar, dano, golpe de sorte, quebra, bloco salvo, roteiro do tutorial | S01 | 2 |
| `ToolService` | Picareta, broca, estrelas: compra e poder | S02/S25 | 2 e 5 |
| `ExtractorService` | Esteira por lado, depósito, venda rápida, extração por horário, tremor ×2 | S05/S23 | 3 |
| `IslandService` | Constrói a ilha pelo perfil (`passoIlha`, expansões, bioma), compras de construção | S04 | 4 |
| `OfflineService` | Ao carregar: estoque + broca offline → Cofre; recolher Cofre | S05 §7 / S07 | 5 |
| `TutorialService` | Gatilhos dos blocos roteirizados, passo do funil, dicas | S08 | 6 |
| `ShopService` | `ProcessReceipt`, passes, produtos (Bloco salvo, Turbo) | S15 | depois |
| `WorldEventService` | Tremor do servidor, meta do servidor, alerta de raro, chuva de sorte, bônus de amigo | multiplayer | depois |
| `LeaderboardService` | Placares e torneio semanal | multiplayer | depois |
| `CaveService` | Caverna (S28) | S28 | depois do aprofundamento |

### 4.3 Controladores do cliente

`InputController` (ação `Quebrar`), `BlockView` (bloco, rachaduras previstas, anel do tempo, etiqueta), `BeltView` (blocos da esteira e das máquinas com reaproveitamento), `IslandView` (efeitos de construção e virada de bioma), `CameraController` (zoom por passo da ilha), `FeedbackController` (som, partículas, números voando, tremor desligável), `HudApp` (React-Luau), `TutorialController` (setas e mão, só visual).

### 4.4 Lógica pura (`shared/Logic`, testada no Lune)

| Módulo | Conteúdo |
|---|---|
| `Formulas` | poder da picareta e da broca, vida, valor, TTL, dano reduzido por nível, estrelas |
| `BlockRoll` | sorteio em 2 passos (bioma → tipo), tamanho, peso, material, chefão, regras anti-frustração; recebe o gerador aleatório de fora (assim o teste fica repetível) |
| `ChanceTable` | tabela de etiquetas (Fácil/Arriscado/...) **gerada no Lune por simulação** e salva como dado em `Balance` |
| `Extraction` | fila por lado, regra do T, troca com venda rápida, `tempo = valor ÷ dano`, recálculo quando o dano muda |
| `OfflineSim` | estoque sem teto + broca a 50 % com teto de 8 h, resultado estatístico |
| `Migrations` | lista `v1→v2→...` do perfil |
| `TokenBucket` | o balde usado pelo `RateLimiter` |

---

## 5. Modelo de dados salvo (ProfileStore)

### 5.1 Princípios

- **Uma chave por jogador** (`Player_<UserId>`) numa loja `PlayerData_v1`. A loja de teste no Studio usa a cópia isolada do ProfileStore (`.Mock`) [VERIFICAR comportamento automático no Studio].
- **`versao` no topo** e migrações em ordem (`Migrations`), rodadas **antes** do `Reconcile()` (CONFIG §9).
- **Salvar o mínimo:** só a "receita" de cada bloco (tipo, tamanho, peso, material, chefão, origem). Valor, vida e tempo são recalculados da `Balance`. Assim, ajuste de economia vale para blocos já guardados.
- **Dinheiro em número inteiro** (sem centavos) e frações guardadas só na memória do servidor (§15 P4).
- **Relógio:** todos os horários salvos são do **servidor** (segundos Unix).
- Tamanho estimado: **< 20 KB** por perfil (limite da Roblox: 4 MB por chave) [VERIFICAR limite atual].

### 5.2 Perfil v1 [nomes SUPOSIÇÃO; tipos fechados em `Types.luau`]

| Grupo | Campo | Tipo | Sistema | Volta no rebirth? |
|---|---|---|---|---|
| Controle | `versao` | inteiro | — | não |
| | `criadoEm`, `ultimoSalvo` | horário | S07 | não |
| Carteira | `dinheiro` | inteiro | S03 | sim (S06) |
| | `cofre` | inteiro | S05 §7 | [S06] |
| | `totalGanho` (vida toda) | inteiro | placares | não |
| Ferramentas | `picareta = { nivel, estrelas }` | 1–15, 0–5 | S02 | sim → nível 1 |
| | `broca = { nivel, estrelas }` (nível 0 = sem broca) | 0–15, 0–5 | S02 | sim → nível 1 [S06] |
| Bloco | `bioma` | 1–5 | S01 | sim → Prado |
| | `antiSeca`, `janelaImpossiveis` (contadores) | inteiros | S01 §3.4 | não |
| | `blocosSalvos` (quantos tem) | inteiro | S27 | não |
| Ilha | `passoIlha` (0–5), `expansaoA`, `expansaoB` | inteiro, sim/não | S04 | → passo 5, sem expansões |
| | `biomasVistos`, `blocoRecorde` | conjunto, receita | S04 | não |
| Extratores | `extratores = { quantidade, nivelDano }` | 1–12, 1–20 | S05 | → 4 e dano inicial |
| | `fila = { t = {...}, esquerda = {...}, direita = {...} }` | listas de receitas | S05 §4.2 | [S06] |
| | `deposito` (até 30 receitas) | lista | S23 | [S06] |
| | `emExtracao` (por extrator: receita + valor que falta) | lista | S05 §9 | [S06] |
| Tutorial | `tutorial = { roteiroFeito, dicasVistas, concluidoEm }` | conjuntos, horário | S08 | não |
| Coleção | `indice` (tipos já quebrados + selos) e `recordesPeso` | mapas | S10 | não |
| Rebirth | `rebirths`, `multiplicador` | reservado | S06 | — |
| Social | `curtidasRecebidas`, `curtidasDadasHoje = { dia, lista }` | inteiro, lista curta | S14 | não |
| Compras | `recibos` (últimos 100 `PurchaseId` concedidos) | lista | S15 | não |
| Ajustes | `config = { tremorTela, volume, efeitos, ... }` | mapa | S21 | não |
| Telemetria | `funil` (passos já enviados) | conjunto | S19 | não |

**Receita de um bloco** (tudo inteiro pequeno, ~6 números): `tipoId`, `tamanho` (1–5), `pesoMil` (700–1300 = 0,7×–1,3×), `material` (0–4 + evento), `chefao` (0/1), `origem` (ilha/broca offline/caverna).

### 5.3 O que **não** é salvo (e por quê)

- **O bloco que está na tela**: ao sair, ele some (como se o tempo acabasse). Salvar abriria brecha de "sair e voltar" para ganhar tempo.
- **Posição do lote**: muda a cada servidor (S04 §7).
- **Estado do tremor, meta do servidor, chuva de sorte**: são do servidor, não do jogador.
- **Valor, vida e tempo de cada bloco**: recalculados (§5.1).

### 5.4 Ciclo de vida do perfil

1. `PlayerAdded` → `StartSessionAsync` com `Cancel` = "o jogador saiu". Volta `nil` → expulsa com mensagem neutra ("Não conseguimos carregar seus dados. Entre de novo.").
2. `AddUserId`, migrações, `Reconcile()`, `OfflineService` calcula o tempo fora e põe no Cofre **e já grava** `ultimoSalvo = agora` (assim a mesma renda não é paga duas vezes).
3. `OnSessionEnd` → expulsa o jogador (outro servidor pegou a sessão).
4. Em **todo** `OnSave`: grava `ultimoSalvo = agora` e "congela" o valor que falta em cada extrator em `emExtracao`.
5. Saída: `EndSession()`. Desligamento do servidor: o ProfileStore faz o último salvamento [VERIFICAR no código-fonte se precisa de `BindToClose` nosso].
6. Até o perfil carregar, **todos** os remotos daquele jogador são recusados pelo passo "estado" do `Validate`.

### 5.5 Migração (exemplo do formato)

`v1 → v2`: "a fila virou três listas por lado" seria uma função pura que recebe o perfil v1 e devolve o v2, testada no Lune com um perfil v1 de exemplo salvo em `tests/fixtures`. Regra: **migração nunca apaga dinheiro nem compra**; se não souber converter um bloco, vende pelo valor cheio e põe no Cofre.

---

## 6. Rede e segurança

### 6.1 Ordem do `Validate` (CONFIG §4, igual para todos)

1. **Limite de taxa** (balde do remoto, tabela §6.3). Estourou → descarta e soma suspeita. Suspeita alta → `LogCustomEvent("suspicious_rate")` e expulsão suave com mensagem neutra. **Sem banimento automático.**
2. **Tipos e faixas**: o Blink já confere o formato; mesmo assim, conferimos enum, faixa e `NaN`/infinito em todo número.
3. **Textos**: o jogo **não tem campo de texto** na v1 (sem nome de ilha). Se surgir, `utf8.len` + filtro de texto no servidor.
4. **Estado**: perfil carregado, personagem vivo, não está em outra ação exclusiva (ex.: tutorial bloqueando a loja).
5. **Distância**: pelo `HumanoidRootPart`, medida no servidor.
6. **Permissão**: é o dono da ilha, tem nível/saldo/passo certo.
7. **Aplica** e envia o estado novo.

### 6.2 Como "segurar para quebrar" fica seguro

- O cliente manda só **`SegurarInicio(blocoUid)`** e **`SegurarFim(blocoUid)`**. Não manda dano, hora nem progresso.
- O servidor usa a **hora em que o pedido chegou**. Atraso da internet vira um pequeno atraso no começo e no fim (o TTL já é 2,5× o tempo necessário, S01 §3.5).
- O `Scheduler` roda a quebra a **10 Hz**: para cada jogador segurando, soma `poder × tempo passado`, confere distância (14 studs + 4 de folga [SUPOSIÇÃO]) e se o bloco ainda é o mesmo. O **golpe de sorte** é rolado a cada 0,5 s (S01 §3.7.5) com o gerador do servidor.
- **Broca** e **passe de quebra automática** entram no mesmo cálculo, sem remoto.
- **Peso oculto:** o cliente **não recebe** a vida exata do bloco (ela entregaria o peso). Ele desenha rachaduras com uma estimativa (peso médio) e o servidor manda a fração real 5 vezes por segundo, só para o dono, por evento **não confiável**. A quebra só acontece na tela quando chega `BlocoQuebrado`; se a estimativa chegar a 100 % antes, o bloco treme "quase!" até a confirmação.
- **Autoclicker / macro:** apertar e soltar rápido não dá nada (dano é por tempo). Só gasta o balde.
- **Teleporte / velocidade:** a posição do personagem vem do cliente, então a distância não é prova forte. Não importa: só dá para quebrar o **próprio** bloco, e ficar perto não dá vantagem que segurar normalmente não dê.
- **Sair e voltar para resortear:** o bloco atual some; contadores anti-seca e teto de impossíveis estão no perfil, então sair não "zera" a sorte.

### 6.3 Remotos do cliente para o servidor (todos com `Validate`)

Balde = taxa por segundo / tamanho máximo [SUPOSIÇÃO, ajustar no playtest].

| Remoto | Dados | Balde | Estado / distância / permissão | Idempotente? |
|---|---|---|---|---|
| `SegurarInicio` | `blocoUid` (u32) | 4/s, até 8 | perfil carregado; bloco atual do próprio jogador; não Impossível; perto | sim (já segurando = ignora) |
| `SegurarFim` | `blocoUid` | mesmo balde | — | sim |
| `UsarBlocoSalvo` | `blocoUid` | 1/s, até 2 | tem ≥ 1; bloco atual; ainda não salvo | sim (uma vez por bloco) |
| `ComprarFerramenta` | `tipo` (picareta/broca), `nivel` (u8) | compras: 3/s, até 6 | nível = atual + 1; requisito (broca depois da Picareta 2); saldo; tutorial permite | sim (mesmo nível de novo = ignora) |
| `ComprarEstrela` | `tipo`, `estrela` (1–5) | compras | estrela = atual + 1; saldo | sim |
| `ComprarExtrator` | `melhoria` (quantidade/dano), `alvo` (u8) | compras | alvo = atual + 1; quadrados/expansão exigidos (S04); saldo | sim |
| `ConstruirIlha` | `passo` (u8) | compras | passo = atual + 1; requisitos; saldo (S04 §7) | sim |
| `ComprarExpansao` | `qual` (A/B) | compras | requisitos; saldo | sim |
| `RecolherCofre` | — | 1 a cada 2 s | cofre > 0; perto do cofre **ou** botão da tela de boas-vindas | sim (cofre vira 0) |
| `Curtir` | `donoUserId` | 1 a cada 3 s | dono está no servidor; não é você; ainda não curtiu hoje | sim |
| `DicaVista` | `dicaId` (u8) | 2/s, até 4 | id existe | sim (conjunto) |
| `Ajuste` | `chave` (enum), `valor` | 2/s, até 4 | faixa da chave | sim |
| `IrPara` | `destino` (minha ilha/praça/ilha de X) | 1 a cada 2 s | destino existe; ponte comprada para sair da ilha (S04) | — |

Remotos da **caverna** (S28) e de **missões** (S09) entram quando esses sistemas forem aprofundados.

**Nunca existem:** "ganhei dinheiro", "extraí", "quebrei", "meu dano é X", "meu próximo bloco".

### 6.4 Eventos do servidor para o cliente

| Evento | Para quem | Confiável? | Conteúdo |
|---|---|---|---|
| `EstadoInicial` | dono | sim | Tudo o que a UI precisa ao entrar (sem segredos) |
| `EstadoMudou` | dono | sim | Só o pedaço que mudou (carteira, ferramenta, extratores, ...) |
| `BlocoNovo` | dono | sim | uid, tipo, tamanho, material, chefão, etiqueta, hora de sumir (relógio do servidor). **Sem peso e sem vida.** |
| `BlocoProgresso` | dono | **não** (5 Hz) | uid, fração 0–255 |
| `BlocoQuebrado` | dono | sim | uid, peso em kg, quanto pagou na hora, destino (esteira/depósito/venda rápida) |
| `BlocoSumiu` | dono | sim | uid |
| `IlhaPublica` | todos | sim | Por lote: passo, bioma, expansões, extratores, conteúdo da esteira (para quem visita ver) |
| `Extracao` | todos | sim | Por lote e extrator: receita, hora de início e de fim (cada cliente anima sozinho) |
| `EventoServidor` | todos | sim | Tremor (início/fim), meta do servidor, alerta de raro, chuva de sorte |
| `Aviso` | dono | sim | Mensagens curtas ("Depósito cheio", "+$3 venda rápida") |

O **bloco central** de cada ilha é uma peça criada pelo servidor (todos veem o bloco do vizinho); as rachaduras são só do cliente do dono.

### 6.5 Extração (S05 §9)

- Cada extrator ativo tem `receita`, `valorQueFalta`, `inicio`, `fim` na memória. Pagamento ao dono **a cada 1 s** pelo `Scheduler` (1 Hz), em número inteiro, com a fração guardada na memória.
- Mudou o dano (compra ou tremor)? Recalcula `fim` a partir do `valorQueFalta` e manda `Extracao` de novo.
- Nenhum remoto de extração. O cliente anima entre `inicio` e `fim` com o relógio compartilhado do servidor.

### 6.6 Relógio e renda offline (S05 §7, S07)

- Relógio salvo: hora Unix do servidor. Animação: relógio compartilhado do servidor [VERIFICAR as duas APIs].
- `tempoFora = agora − ultimoSalvo`, **limitado** entre 0 e 30 dias (relógio de um servidor pode estar adiantado ou atrasado). Abaixo de 60 s não conta como offline.
- `OfflineSim` (puro, testado): 1) esvazia `emExtracao`, fila e depósito na ordem e no dano salvos, sem teto; 2) broca a 25 % (ECONOMY v0.2) com teto de 8 h, resultado estatístico (média de blocos por hora × tabela do bioma) com a regra de reserva cheia; 3) total vai para o `cofre` com **um** `LogEconomyEvent` e um `LogCustomEvent("offline_payout")`.
- Como `ultimoSalvo` é gravado em **todo** salvamento automático, uma queda do servidor perde no máximo o tempo entre dois salvamentos, e **nunca** paga duas vezes.

### 6.7 Compras com Robux (S15, a base fica pronta antes)

- **Produtos** (Bloco salvo, Turbo): `ProcessReceipt` idempotente: perfil carregado? (não → "tente depois") → `PurchaseId` já está em `recibos`? (sim → concedido) → concede → grava o `PurchaseId` → **espera o salvamento confirmar** → concedido [VERIFICAR no código do ProfileStore o jeito certo de esperar].
- **Passes**: conferidos ao entrar e no evento de compra concluída; o efeito nunca é salvo como "tenho o passe" sem conferir de novo.
- **`PolicyGate`**: consulta a política ao entrar, guarda na memória. **Se a consulta falhar, trata como "proibido"** (mais seguro). Hoje o jogo **não tem** item aleatório pago nem troca; o portão fica pronto para S15.

---

## 7. Servidor compartilhado com 6 ilhas

| Item | Proposta |
|---|---|
| Jogadores por servidor | **6** (limite nas configurações do jogo) [VERIFICAR onde se define o máximo] |
| Lotes | 6 lotes fixos no mapa (S04 §5). `PlotService` dá o primeiro livre; ao sair, a ilha é desmontada e o lote volta para a fila |
| Quem constrói a ilha | O **servidor**, a partir do perfil (passo, expansões, bioma, quantidade de extratores) |
| Colisão entre jogadores | Desligada (grupos de colisão) — visitas sem empurra-empurra (S04) |
| Streaming | `StreamingEnabled` ligado. A **própria ilha** fica sempre carregada para o dono (modelo persistente só para ele) [VERIFICAR]; ilhas vizinhas e caverna entram pela distância; extratores como modelos "atômicos" (chegam inteiros) [VERIFICAR] |
| Cliente e streaming | `WaitForChild` com tempo limite; atributo `Montado` na ilha para não reexecutar efeitos quando ela entra de novo (CONFIG pilar 8) |
| Tremor e meta do servidor | `WorldEventService` com o relógio do servidor; um ciclo por servidor |
| Placares | Lidos a cada 2–5 min e guardados na memória; escrita ao sair e a cada 5 min se mudou (§8.4) |

---

## 8. Telemetria (pilar 7)

### 8.1 Regras

- Só no servidor, só pelo módulo `Telemetry`. No Studio, imprime no console em vez de enviar (modo depuração).
- **Orçamento:** limite global da Roblox = `120 + 20 × jogadores` por minuto. Com 6 jogadores, um servidor "tem" ~240/min; reservamos **~15 por jogador por minuto** em média e **somamos por minuto** o que é frequente.
- **Nomes registrados** numa lista fechada (máx. 100 nomes de evento próprio; usamos ≤ 40). **Campos próprios:** no máx. 3, sempre os mesmos 3 por evento (ex.: bioma, raridade, etiqueta).
- **Economia:** no máx. 10 tipos de recurso (usamos 2–3: Dinheiro, Bloco salvo, moeda de evento futura); tipos de transação ≤ 20 nomes.
- **Funis:** 1 de onboarding (S08) + até 2 de loja; passos só do servidor.

### 8.2 O que é somado por minuto (em vez de 1 envio por vez)

| Fonte | Frequência real | Envio |
|---|---|---|
| Dinheiro de extração | até 1 bloco/s por jogador | 1 `LogEconomyEvent` por minuto por jogador com a soma |
| Dinheiro na hora (quebra) | ~1 a cada 2–3 s | idem |
| Venda rápida | variável | idem |
| `block_broken` / `block_expired` | ~20–30/min | 1 `LogCustomEvent` por minuto com contagem; raros (Épico+, chefão, materiais) vão na hora |
| Compras (picareta, extrator, construção) | poucas | na hora |
| Progressão (bioma, ilha completa) | rara | na hora |

### 8.3 Eventos já pedidos nos sistemas

S01-S02 §6 (quebra, sumiço, desafios por etiqueta), S04 §8 (passos da ilha, expansões, `belt_side_idle`), S05 §10 (reserva cheia, máquina parada, offline), S08 §8 (funil de 14 passos). Todos entram na lista fechada da Fatia 1.

### 8.4 Placares

`OrderedDataStore` por placar e por temporada (ex.: `torneio_2026S49`). Guarda só números inteiros; valores enormes de dinheiro vão como "dígitos + 3 casas" ou só os placares que cabem (rebirths, coleção, profundidade) [VERIFICAR o maior número aceito].

---

## 9. Orçamento de desempenho (celular primeiro) [SUPOSIÇÃO, medir no playtest]

### 9.1 Metas gerais

| Item | Meta |
|---|---|
| Quadros por segundo no celular médio | 60; nunca abaixo de 30 no celular fraco |
| Memória do cliente no celular | ≤ 800 MB |
| Tempo de script no servidor | ≤ 3 ms por quadro em média com 6 jogadores |
| Rede, servidor → cada cliente | ≤ 5 KB/s em média; ≤ 20 KB/s em picos (entrada, virada de bioma) |
| Rede, cliente → servidor | ≤ 1 KB/s |
| Tempo até jogar (entrar → bloco na tela) | ≤ 8 s no celular |
| Instâncias no Workspace | ≤ 6.000 com 6 ilhas completas |

### 9.2 Por peça

| Peça | Triângulos | Peças | Outros |
|---|---|---|---|
| Bloco central | ≤ 500 | 1–3 | rachaduras por textura/decalque trocado, não por peças novas |
| Quadrado de ilha (16 studs) | ≤ 300 | ≤ 4 | até 40 por ilha |
| Extrator | ≤ 2.000 | ≤ 20 | 1 emissor de partícula, ligado só trabalhando |
| Bloco na esteira | ≤ 200 | 1 | **reaproveitado** (pool), máx. 28 visíveis por ilha; depósito só número |
| Ilha completa (12 extratores) | ≤ 40.000 | ≤ 450 | — |
| Partículas vivas no cliente | ≤ 300 no total | — | ilhas vizinhas **sem** partículas além de ~150 studs; opção "efeitos baixos" corta pela metade (S21) |
| Luzes dinâmicas | ≤ 8 por cliente | — | brilho do material por textura, não por luz |
| Sons simultâneos | ≤ 12 | — | os da ilha do dono têm prioridade |

### 9.3 Regras de código para caber nisso

- Um único `Scheduler` no servidor; nada de laço por jogador nem por extrator.
- Animação da esteira e dos extratores **no cliente**, por horário; o servidor não move peça nenhuma.
- Pool de blocos e de efeitos (reaproveitar em vez de criar e destruir).
- Nada de `Instance.new` por quadro no cliente; UI React-Luau sem re-render por segundo (o número subindo é um componente isolado).

---

## 10. Os 10 pilares neste documento

| Pilar | Como o ARCHITECTURE atende |
|---|---|
| 1. CTR | Não é deste documento; o orçamento de desempenho garante que o que aparece na thumbnail roda no celular. |
| 2. Primeiros 180 s | Bloco na tela em ≤ 8 s; perfil novo não precisa de migração; funil de onboarding só no servidor. |
| 3. Retenção | Renda offline correta e sem perda (carimbo em todo salvamento); perfil com migração para mudar o jogo sem apagar progresso. |
| 4. Game feel | Rachaduras, esteira e números no cliente sem esperar o servidor; correção suave pela fração real. |
| 5. Economia | `Currency` única; `Balance` central; valores recalculados; simulação no Lune. |
| 6. Social | Ilhas públicas para visitas, alertas e tremor do servidor; placares com orçamento. |
| 7. Telemetria | §8 com orçamento e soma por minuto. |
| 8. Mobile | Input Action System, `StreamingEnabled`, orçamento por peça, metas de memória e quadros. |
| 9. Segurança | `Validate` em todo remoto, tabela de baldes, nenhum remoto de ganho, relógio do servidor, compras idempotentes. |
| 10. Ética | `PolicyGate` pronto e "fechado" se falhar; nenhum item aleatório pago na v1. |

---

## 11. Testes

| Tipo | Ferramenta | O que cobre |
|---|---|---|
| Lógica pura | Lune + Jest-Lua | `Formulas`, `BlockRoll` (distribuições batem com as tabelas dos sistemas em 100 mil sorteios), `Extraction`, `OfflineSim`, `Migrations`, `TokenBucket`, conferências do `Validate` |
| Tabelas geradas | Lune | `ChanceTable` (as etiquetas) e a simulação de ritmo do ECONOMY |
| No Studio | teste manual com roteiro | Cada fatia traz "o que testar" em passos curtos |
| Celular | emulador do Studio | Toque, segurar, HUD, quadros |
| Rede ruim | Studio com atraso de rede simulado [VERIFICAR a opção] | Segurar com 250 ms de atraso ainda quebra o bloco "Fácil" |

---

## 12. Plano de fatias (uma por vez, na mesma branch de teste)

**Critério de pronto de toda fatia (CONFIG §1):** luau-lsp sem erro, selene sem erro, StyLua aplicado, console limpo no Studio, teste manual no Studio em **PC e celular emulado**, testes do Lune passando, capturas em ≥ 4 ângulos quando tiver arte, e a lista "o que testar" entregue.

### Fatia 0 — Repositório (pré-requisito, sem jogo)
Na pasta `C:\Users\guilh\One Block`: `git init` local, commit na branch aberta (sem branch por fatia), e o repositório com Rojo, Wally, Rokit, selene, StyLua, luau-lsp, Lune, Blink e a estrutura §4.1. **Pronto quando:** `rojo serve` sincroniza um place vazio no Studio do Guilherme; os 4 comandos de qualidade rodam sem erro; um teste de exemplo passa no Lune.

### Fatia 1 — Base técnica (sem gameplay)
`DataService`, `Telemetry`, `RateLimiter`, `Validate`, `PolicyGate`, `Currency`, `Scheduler`, `Balance` vazio, `Types` do perfil v1, `Migrations`, e um remoto de teste (`Ajuste`) passando pelo `Validate`.
**Pronto quando:**
1. Entrar cria perfil v1; sair e entrar de novo mantém um valor alterado (ex.: um ajuste).
2. Perfil "v0" de teste é migrado para v1 (teste no Lune **e** no Studio).
3. Abrir duas sessões do mesmo jogador: a segunda espera/expulsa a primeira sem duplicar nada.
4. Spam do remoto `Ajuste` (50 por segundo por script de teste) é cortado pelo balde e aparece como suspeita no console; nenhum erro.
5. Mandar `NaN`, infinito e enum inválido: recusados, sem erro.
6. `Currency` soma e tira dinheiro, recusa saldo negativo e registra (em modo depuração) o evento de economia somado por minuto.
7. `PolicyGate` devolve "proibido" quando a consulta falha (falha simulada).
8. Testes do Lune: balde, `Validate`, migrações, `Currency` (sem Studio).

### Fatia 2 — Bloco e picareta (S01-S02 núcleo)
Sorteio completo (bioma, tipo, tamanho, peso, material, chefão, anti-frustração), etiquetas, TTL, segurar com Input Action System, rachaduras previstas, golpe de sorte, quebra, dinheiro na hora, comprar picaretas pelo HUD. Sem extrator ainda (o bloco quebrado só paga a parte da hora).
**Pronto quando:** 100 mil sorteios no Lune batem com as tabelas (±1 %); no Studio, segurar quebra no tempo esperado no PC e no celular; soltar e voltar mantém o progresso; com 250 ms de atraso, bloco Fácil ainda quebra; spam de início/fim não muda nada; cliente nunca recebe peso nem vida.

### Fatia 3 — Esteira, extratores e depósito (S05)
Fila por lado com a regra do T, extração por horário, pagamento a 1 Hz, depósito 30, venda rápida 35 %, compra de quantidade e dano, tremor ×2 com um botão de teste.
**Pronto quando:** testes do Lune reproduzem a simulação do S05 §4.4; no Studio a esteira anda igual nos dois lados e a renda do HUD bate com `quantidade × dano`; sair com a fila cheia e voltar mostra a fila igual.

### Fatia 4 — Ilha, lotes e 6 jogadores (S04)
`PlotService`, construção da ilha pelo perfil, passos 0–5 pelo HUD, expansões, ponte, praça simples, streaming, sem colisão entre jogadores.
**Pronto quando:** teste local com 6 jogadores no Studio: cada um recebe um lote, vê os vizinhos, a ilha é reconstruída igual ao reentrar; métricas de §9 medidas (quadros, memória, rede) e anotadas.

### Fatia 5 — Broca, Cofre e renda offline (S02 §4.5, S05 §7; S07 quando aprofundado)
Broca online, `OfflineSim`, tela de boas-vindas e Cofre.
**Pronto quando:** testes do Lune com 0 s, 59 s, 1 h, 8 h, 12 h e 40 dias fora (com relógio atrasado e adiantado); no Studio, sair e voltar mostra o Cofre certo **uma vez só**.

### Fatia 6 — Tutorial (S08, depois de aprovado)
Blocos por gatilho, setas e dicas, funil de 14 passos.

### Fatia 7 — Estrelas e Bloco salvo (S25, S27)
### Depois (cada uma só após o aprofundamento do sistema)
S06 Rebirth · S07 Offline (ajustes) · S09 Missões · S10 Índice · S11/S24 Blocos especiais · S12 Retorno · S14 Social e placares · S15/S16 Loja e cosméticos (`ShopService` + `PolicyGate` em uso) · S28 Caverna e torneio · S13 Eventos.

---

## 13. APIs a confirmar antes de codificar (CONFIG §5)

Nada desta tabela é usado antes da coluna "Confirmado" virar "sim".

| API / biblioteca | Para quê | Fonte já vista | Confirmado |
|---|---|---|---|
| ProfileStore: `New`, `StartSessionAsync` (`Cancel`), `EndSession`, `Reconcile`, `AddUserId`, `OnSave`, `OnSessionEnd`, `OnAfterSave`, `LastSavedData`, `Save`, `.Mock` | §5 | doc oficial do ProfileStore (lida 05/12) | não (ler o código da versão instalada) |
| ProfileStore: comportamento no Studio sem acesso a API e no desligamento do servidor | §5.4 | — | não |
| `AnalyticsService`: `LogEconomyEvent`, `LogProgressionEvent`, `LogOnboardingFunnelStepEvent`, `LogFunnelStepEvent`, `LogCustomEvent` (assinaturas e enums) | §8 | doc de tipos de evento (limites lidos 05/12) | não |
| Input Action System: `InputContext`, `InputAction` (`Pressed`, `Released`), `InputBinding` (`KeyCode`, `UIButton`), `Workspace.PlayerScriptsUseInputActionSystem` | Segurar | doc oficial (lida 05/12) | não; status de lançamento a conferir |
| Toque longo no botão + câmera no celular (conflito) | S02 §4.4 | — | não |
| `MarketplaceService.ProcessReceipt` e `Enum.ProductPurchaseDecision` | §6.7 | — | não |
| `MarketplaceService:UserOwnsGamePassAsync` e evento de compra de passe | §6.7 | — | não |
| `PolicyService:GetPolicyInfoForPlayerAsync` (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`) | `PolicyGate` | CONFIG | não |
| Relógio: `os.time()` / `DateTime.now()` no servidor; `Workspace:GetServerTimeNow()` para animação | §6.6 | — | não |
| `Random.new` (gerador do servidor) | Sorteio | — | não |
| `HttpService:GenerateGUID` | UIDs de compra/log | CONFIG | não |
| `UnreliableRemoteEvent` (ou modo não confiável do Blink) | `BlocoProgresso` | — | não |
| Blink: sintaxe `.blink`, eventos confiáveis e não confiáveis, `SingleSync`/`SingleAsync`, validação do que chega | §6 | tópico do Blink no DevForum (0.18.x) | não |
| `StreamingEnabled`, `ModelStreamingMode` (Atomic/Persistent), `Model:AddPersistentPlayer` | §7 | — | não |
| Grupos de colisão (`PhysicsService`) para jogadores sem colisão | §7 | — | não |
| Máximo de jogadores por servidor (configuração do jogo) | §7 | — | não |
| `OrderedDataStore`: maior número aceito, `GetSortedAsync`, custo de escrita | §8.4 | — | não |
| Limites de DataStore (4 MB por chave, orçamento de pedidos) | §5 | doc de limites (a ler) | não |
| `StyleSheet` / `StyleRule` / `StyleQuery` | UI | DevForum: lançamento completo | não (sintaxe) |
| `Workspace.AuthorityMode` / `RunService:BindToSimulation` | Só se P2 = ligar | doc oficial (lida 05/12) | não |
| Simulação de atraso de rede no Studio | §11 | — | não |
| React-Luau (pacote e versão no Wally), Trove, Jest-Lua | UI, limpeza, testes | — | não |

---

## 14. Ligações com os outros documentos

| Documento | O que este documento recebe / entrega |
|---|---|
| ECONOMY.md | Recebe todos os números para `Balance`; entrega a simulação no Lune e a função única de moeda. |
| S01-S02 | Remotos de segurar, sorteio e etiquetas no servidor; peso nunca vai ao cliente. |
| S04 | `PlotService`, `IslandService`, `ConstruirIlha`, streaming dos lotes. |
| S05 | Extração por horário, fila por lado, `OfflineSim`, Cofre. |
| S08 | Funil só do servidor, roteiro no perfil, dicas só visuais. |
| S06, S07, S09–S16, S28 | Campos reservados no perfil; remotos entram quando forem aprofundados (nova versão deste documento). |

---

## 15. Perguntas (com a minha proposta em cada uma)

**Respondidas em 05/12 (v0.2):** todas as 11 propostas abaixo foram **aprovadas** pelo Guilherme, como escritas.

1. **Blink ou Zap para a comunicação entre servidor e celular?** Os dois fazem a mesma coisa (mandam dados compactos e já conferem o formato). **Proposta: Blink**, que está em versão nova (0.18) e tem documentação ativa. Confirmo a versão ao criar o repositório.
2. **Ligar o "modo servidor manda em tudo" da Roblox (Server Authority)?** Ele foi feito para jogos de tiro e corrida, onde a física decide quem ganha, e complica bastante o código. **Proposta: não ligar** na v1. A segurança vem dos nossos remotos validados, que já cobrem tudo o que dá dinheiro.
3. **O bloco que está na tela quando o jogador sai deve sumir?** **Proposta: sim, some.** Se ficasse salvo, daria para "sair e voltar" para ganhar tempo num bloco difícil.
4. **Dinheiro com centavos?** O S05 cita "+$3,50 venda rápida". **Proposta: sem centavos.** O jogo mostra números inteiros; a fração fica guardada no servidor e entra no próximo pagamento, então nada se perde. O aviso vira "+$3" (ou "+$4").
5. **Remover as "RemoteFunctions" por completo?** **Proposta: sim.** O celular pede ("comprar picareta 3") e o servidor responde atualizando a tela. Fica mais simples e sem travar esperando resposta.
6. **Incluir a função única de dinheiro (`Currency`) já na Fatia 1?** O CONFIG lista 5 módulos; essa seria o 6º. **Proposta: sim**, porque ela liga dados e telemetria e toda fatia seguinte usa.
7. **Gerenciador das ferramentas (Rokit)?** O CONFIG não diz qual. **Proposta: Rokit**, que instala Rojo, Wally, selene, StyLua, luau-lsp, Lune e Blink nas versões fixas do projeto.
8. **Limites de taxa da §6.3 (ex.: até 4 pedidos de segurar por segundo, 3 compras por segundo)?** **Proposta: aprovar como ponto de partida** e ajustar com a telemetria de suspeita do playtest. Ninguém é banido automaticamente, só desconectado com mensagem neutra.
9. **Orçamento de desempenho da §9 (60 quadros, ≤ 800 MB no celular, ≤ 5 KB/s por jogador)?** **Proposta: aprovar como meta** e medir na Fatia 4 com 6 jogadores.
10. **Onde ficam os documentos oficiais?** **Proposta:** continuam na pasta do projeto até os 3 portões serem aprovados. Na Fatia 0 eu copio para `One Block/docs/` no seu PC, e daí em diante **a pasta do PC é a oficial** (a do projeto vira cópia antiga, CONFIG §1).
11. **Ferramentas no seu PC:** a Fatia 0 precisa instalar Rokit e, por ele, Rojo, Wally, Lune etc., e rodar comandos na pasta. **Proposta:** depois dos 3 portões aprovados, eu faço isso por uma sessão no seu computador (você aprova na hora) e você só instala o plugin do Rojo no Studio. Não criei nada na pasta ainda.

---

## 16. Auditoria de Riscos

1. **Segurança — dinheiro falso e autoclicker** (a crítica nº 1 do gênero). *Mitigação:* nenhum remoto de ganho; dano por tempo medido no relógio do servidor; `Validate` em ordem fixa; baldes por remoto; compras só aceitam "próximo nível" e são idempotentes; peso e vida nunca vão ao cliente.
2. **Dados — perda de progresso ou duplicação.** *Mitigação:* ProfileStore com trava de sessão; migração versionada testada no Lune com perfis de exemplo; `ultimoSalvo` gravado em todo salvamento; renda offline paga uma vez só; compras gravadas por `PurchaseId` antes de confirmar; migração nunca apaga dinheiro.
3. **Telemetria — estourar o limite e perder dados** (a extração sozinha mandaria ~60 eventos por minuto por jogador). *Mitigação:* orçamento de ~15 por jogador por minuto, soma por minuto dos eventos frequentes, lista fechada de nomes (≤ 40 de 100) e 3 campos fixos.
4. **Celular — travar com 6 ilhas cheias.** *Mitigação:* orçamento por peça (§9.2), animação só no cliente, pool de blocos, depósito sem peças, partículas cortadas longe, streaming com a própria ilha sempre carregada; medição obrigatória na Fatia 4 antes de seguir.
5. **Rede — segurar com internet ruim parece "quebrado".** *Mitigação:* rachaduras previstas na hora, correção suave 5 vezes por segundo, TTL com folga de 2,5×, teste com 250 ms de atraso no critério de pronto da Fatia 2.
6. **Relógio — renda offline com relógio errado ou servidor que caiu.** *Mitigação:* só relógio do servidor; tempo fora limitado entre 0 e 30 dias; offline calculado uma vez ao carregar e já gravado no Cofre; teste com relógio adiantado e atrasado.

---

## Fontes

- ProfileStore — API: https://madstudioroblox.github.io/ProfileStore/api
- Roblox — Tipos de evento de Analytics e limites: https://create.roblox.com/docs/en-us/production/analytics/event-types
- Roblox — Server Authority: https://create.roblox.com/docs/projects/server-authority
- Roblox — Input Action System: https://create.roblox.com/docs/en-us/input/input-action-system
- Blink (DevForum, 0.18.x): https://devforum.roblox.com/t/blink-an-idl-compiler-written-in-luau-for-roblox-buffer-networking-0185/2959671
- Zap: https://github.com/red-blox/zap
- UI Styling — lançamento completo: https://devforum.roblox.com/t/full-release-ui-styling-is-officially-released/4275082
- Roblox — Limites de DataStore: https://create.roblox.com/docs/cloud-services/data-stores/error-codes-and-limits
