# One Block (nome provisório)

Jogo Roblox. Documentos oficiais em `docs/` (GDD, ECONOMY, ARCHITECTURE). Regras de trabalho em `CLAUDE.md`.

## Primeira vez neste PC
1. Instale o [Rokit](https://github.com/rojo-rbx/rokit) e rode `rokit install` (instala Rojo, Wally, selene, StyLua, luau-lsp, Lune e Blink nas versões do `rokit.toml`).
2. `wally install` (baixa ProfileStore e Trove).
3. `rojo plugin install` (plugin do Rojo no Studio).

## Dia a dia
- `rojo serve` e, no Studio, aba **Plugins → Rojo → Connect**.
- Rede: edite `net/rede.blink` e rode `blink rede` dentro de `net/` (gera `src/shared/Net`, não editar à mão).
- Checagens antes de cada commit: `.\scripts\check.ps1` (StyLua, selene, luau-lsp e testes do Lune).
- Só os testes: `lune run test`.

## Estrutura
- `src/server/Core`: base técnica (DataService, Telemetry, RateLimiter, Validate, PolicyGate, Currency, Scheduler).
- `src/server/Services`: serviços de gameplay (um por sistema).
- `src/shared/Logic`: lógica pura testada no Lune. `src/shared/Balance`: todas as constantes do ECONOMY.
- `src/client`: controladores e UI.
- `tests`: testes do Lune (`*.spec.luau`).
- Decisões técnicas pendentes de entrar no ARCHITECTURE: `docs/DECISOES.md`.
