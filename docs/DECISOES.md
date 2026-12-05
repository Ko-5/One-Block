# Decisões técnicas das Fatias 0 e 1 (05/12) — PROPOSTA para o ARCHITECTURE v0.4

O ARCHITECTURE v0.3 continua sendo o documento aprovado. Os pontos abaixo apareceram ao montar o
repositório e precisam virar a v0.4 (proposta → aprovação, CONFIG §1). Nenhum muda design de jogo.

## 1. Testes: mini-executor no lugar do Jest-Lua
O Jest-Lua hoje **só roda dentro do Roblox** (o próprio projeto diz isso e pede ajuda para rodar no Lune).
Para os testes de lógica pura rodarem sem o Studio, `tests/_lib/Teste.luau` imita o básico do Jest
(`describe`, `it`, `beforeEach`, `expect(...).toBe/toEqual/...`). Comando: `lune run test`.
Se um dia o Jest-Lua rodar no Lune, os testes migram quase sem mudança.

## 2. Onde o código fica no Studio (árvore do Rojo)
O código usa `require("../caminho")` por texto, que funciona igual no Lune (pastas) e no Roblox (instâncias).
Para o caminho dar certo nos dois, cada lado do Roblox espelha a raiz do repositório:

| Roblox | Pasta |
|---|---|
| `ServerScriptService.src.server` | `src/server` |
| `ServerScriptService.src.shared` | `src/shared` |
| `ServerScriptService.Packages` / `ServerPackages` | `Packages` / `ServerPackages` |
| `StarterPlayerScripts.src.client` | `src/client` |
| `StarterPlayerScripts.src.shared` | `src/shared` |
| `StarterPlayerScripts.Packages` | `Packages` |

Diferença do §4.1: o `shared` não fica no `ReplicatedStorage`; há uma cópia no servidor e outra no cliente.
Lógica pura não guarda estado, então as duas cópias não brigam. Os remotos do Blink continuam no `ReplicatedStorage`.

## 3. Loja de dados no Studio
O ProfileStore 1.0.3 (código lido) usa **sozinho** uma loja falsa na memória quando o Studio não tem acesso
à API. Com o acesso ligado (Configurações do jogo → Segurança → "Enable Studio Access to API Services"),
ele usa a loja de verdade `PlayerData_v1`. Não usamos o `.Mock` à força, porque o teste "sair e entrar
mantém o valor" precisa da loja de verdade. O jogo ainda não foi lançado, então não há dados de jogadores nela.

## 4. Remoto `Ajuste`
`Chave` vai como número (`u8`) em vez de enum do Blink, e `Valor` como `f64`. Assim o `Validate` é quem
recusa id inexistente, NaN e infinito (critério 5 da Fatia 1). Ids: 1 = tremor de tela (0/1),
2 = volume (0–100), 3 = efeitos baixos (0/1).

## 5. O que o Blink 0.18.9 faz e não faz com dados do cliente (código gerado lido)
- Lê o buffer e chama o nosso ouvinte. **Não confere faixas** (por isso o `Validate` confere tudo).
- Um pacote malformado (buffer curto ou que não é buffer) gera **erro no console do servidor** dentro do
  código gerado, antes do nosso ouvinte. Nada muda no jogo, mas a linha vermelha aparece. Aceito por enquanto;
  se incomodar, dá para filtrar com um ouvinte próprio antes do Blink.
- Um único envio pode trazer vários pedidos; cada um passa pelo balde, então o limite vale igual.

## 6. Perfil v1
- `extratores.quantidade` começa em **0** [SUPOSIÇÃO]: o ECONOMY §6.4 põe o Extrator 1 à venda por $30.
- `config` = `{ tremorTela = true, volume = 80, efeitosBaixos = false }` [SUPOSIÇÃO até o S21].
- "Perfil v0" de teste = formato sem `versao` (`tests/fixtures/perfil_v0.luau`).
- Perfil de versão **mais nova** que o servidor (servidor antigo ainda no ar): a sessão é recusada sem tocar nos dados.

## 7. Suspeita no RateLimiter [SUPOSIÇÃO, ajustar no playtest]
Cada pedido cortado soma 1; cai 2 por segundo. Em 25 → aviso no console + `suspicious_rate`.
Em 150 (≈ 3 s seguidos de spam a 50/s) → expulsão suave com mensagem neutra. Nunca banimento.

## 8. APIs confirmadas (atualiza a tabela §13)

| API / biblioteca | Como foi confirmada | Confirmado |
|---|---|---|
| ProfileStore 1.0.3: `New`, `StartSessionAsync` (`Cancel`), `EndSession`, `Reconcile`, `AddUserId`, `OnSave`, `OnSessionEnd`, `OnAfterSave`, `LastSavedData`, `Save`, `.Mock` | código-fonte instalado | sim |
| ProfileStore no Studio sem API (loja falsa automática) e no desligamento (`BindToClose` próprio) | código-fonte instalado | sim |
| `AnalyticsService`: `LogEconomyEvent`, `LogCustomEvent`, `LogOnboardingFunnelStepEvent`, `LogFunnelStepEvent`, `LogProgressionEvent` | doc oficial da API (05/12) | sim |
| `PolicyService:GetPolicyInfoForPlayerAsync` (`ArePaidRandomItemsRestricted`, `IsPaidItemTradingAllowed`) | doc oficial da API (05/12) | sim |
| `require` por texto (`./`, `../`, `@self`, `@game`) | doc oficial da API (05/12) | sim |
| Blink 0.18.9: sintaxe `.blink`, `On`, `Fire`, `FireAll`, `FireList`, `FireExcept` | doc do Blink + código gerado | sim |
