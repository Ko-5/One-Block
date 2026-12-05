--!strict
-- Telemetry: ÚNICA porta para o AnalyticsService (ARCHITECTURE §8, CONFIG pilar 7).
-- - Só no servidor. No Studio (modo depuração) imprime no console em vez de enviar.
-- - Orçamento global da Roblox: 120 + 20 × jogadores envios por minuto (por servidor).
-- - Eventos frequentes são SOMADOS por minuto (Descarregar() roda a 1/60 Hz pelo Scheduler).
-- - Nomes, moedas e tipos de transação vêm de listas FECHADAS abaixo.
-- Sem dependência do Roblox no carregamento: o "enviador" vem de fora (testável no Lune).

local Telemetry = {}

-- Lista fechada de eventos próprios (máx. 100 na Roblox; usamos ≤ 40). Fatias seguintes acrescentam aqui.
Telemetry.EVENTOS = table.freeze({
	suspicious_rate = true, -- §6.1
	offline_payout = true, -- §6.6 (Fatia 5)
	block_broken = true, -- S01-S02 §6 (Fatia 2)
	block_expired = true, -- S01-S02 §6 (Fatia 2)
	belt_side_idle = true, -- S04 §8 (Fatia 3)
	telemetry_dropped = true, -- quantos envios o orçamento cortou no minuto
})

-- Moedas no painel (ECONOMY §13; a Roblox aceita até 5).
Telemetry.MOEDAS = table.freeze({
	Dinheiro = true,
	Fichas = true,
	BlocoSalvo = true,
})

-- Tipos de transação (ECONOMY §13 = nomes do enum AnalyticsEconomyTransactionType; máx. 20).
Telemetry.TRANSACOES = table.freeze({
	Gameplay = true,
	TimedReward = true,
	Onboarding = true,
	Shop = true,
	IAP = true,
	ContextualPurchase = true,
})

export type Fluxo = "Source" | "Sink"
export type Campos = { [string]: any }

-- O que de fato envia (no jogo: AnalyticsService; nos testes: uma lista).
export type Enviador = {
	economia: (
		jogador: any,
		fluxo: Fluxo,
		moeda: string,
		valor: number,
		saldo: number,
		transacao: string,
		sku: string?,
		campos: Campos?
	) -> (),
	custom: (jogador: any, nome: string, valor: number, campos: Campos?) -> (),
	funilOnboarding: (jogador: any, passo: number, nomePasso: string, campos: Campos?) -> (),
	funil: (jogador: any, funil: string, sessao: string?, passo: number, nomePasso: string, campos: Campos?) -> (),
	progressao: (
		jogador: any,
		caminho: string,
		status: string,
		nivel: number,
		nomeNivel: string,
		campos: Campos?
	) -> (),
}

export type Opcoes = {
	enviador: Enviador,
	depuracao: boolean, -- true no Studio: imprime em vez de enviar
	imprimir: (texto: string) -> (),
	agora: () -> number,
	quantosJogadores: () -> number,
}

export type Telemetria = {
	Economia: (
		self: Telemetria,
		jogador: any,
		fluxo: Fluxo,
		moeda: string,
		valor: number,
		saldo: number,
		transacao: string,
		sku: string?,
		somar: boolean?
	) -> (),
	Evento: (self: Telemetria, jogador: any, nome: string, valor: number?, campos: Campos?) -> (),
	Contar: (self: Telemetria, jogador: any, nome: string, quantidade: number?) -> (),
	FunilOnboarding: (self: Telemetria, jogador: any, passo: number, nomePasso: string) -> (),
	Funil: (self: Telemetria, jogador: any, funil: string, sessao: string?, passo: number, nomePasso: string) -> (),
	Progressao: (
		self: Telemetria,
		jogador: any,
		caminho: string,
		status: string,
		nivel: number,
		nomeNivel: string
	) -> (),
	Descarregar: (self: Telemetria) -> (),
	RemoverJogador: (self: Telemetria, jogador: any) -> (),
	EnviosNoMinuto: (self: Telemetria) -> number,
}

type SomaEconomia = {
	jogador: any,
	fluxo: Fluxo,
	moeda: string,
	transacao: string,
	sku: string?,
	valor: number,
	saldo: number,
}

function Telemetry.nova(op: Opcoes): Telemetria
	local self = {} :: Telemetria

	local minutoAtual = math.floor(op.agora() / 60)
	local enviosNoMinuto = 0
	local cortadosNoMinuto = 0

	-- Somas por minuto
	local somasEconomia: { [string]: SomaEconomia } = {}
	local contagens: { [any]: { [string]: number } } = {}

	local function virarMinuto()
		local m = math.floor(op.agora() / 60)
		if m ~= minutoAtual then
			minutoAtual = m
			enviosNoMinuto = 0
		end
	end

	-- Confere o orçamento global e conta o envio. Devolve false se cortou.
	local function cabeNoOrcamento(): boolean
		virarMinuto()
		local limite = 120 + 20 * op.quantosJogadores()
		if enviosNoMinuto >= limite then
			cortadosNoMinuto += 1
			return false
		end
		enviosNoMinuto += 1
		return true
	end

	local function nomeJogador(jogador: any): string
		if type(jogador) == "table" or type(jogador) == "userdata" then
			local ok, nome = pcall(function()
				return (jogador :: any).Name
			end)
			if ok and type(nome) == "string" then
				return nome
			end
		end
		return tostring(jogador)
	end

	local function enviarEconomia(s: SomaEconomia)
		if not cabeNoOrcamento() then
			return
		end
		if op.depuracao then
			op.imprimir(
				`[Telemetry] economia {nomeJogador(s.jogador)} {s.fluxo} {s.moeda} {s.valor} saldo={s.saldo} {s.transacao} {s.sku or "-"}`
			)
		else
			op.enviador.economia(s.jogador, s.fluxo, s.moeda, s.valor, s.saldo, s.transacao, s.sku, nil)
		end
	end

	local function enviarCustom(jogador: any, nome: string, valor: number, campos: Campos?)
		if not cabeNoOrcamento() then
			return
		end
		if op.depuracao then
			op.imprimir(`[Telemetry] evento {nomeJogador(jogador)} {nome} = {valor}`)
		else
			op.enviador.custom(jogador, nome, valor, campos)
		end
	end

	function self.Economia(
		_: Telemetria,
		jogador: any,
		fluxo: Fluxo,
		moeda: string,
		valor: number,
		saldo: number,
		transacao: string,
		sku: string?,
		somar: boolean?
	)
		if not Telemetry.MOEDAS[moeda] or not Telemetry.TRANSACOES[transacao] then
			op.imprimir(`[Telemetry] economia recusada: moeda/transação fora da lista ({moeda}, {transacao})`)
			return
		end
		if valor <= 0 then
			return
		end
		if somar then
			local chave = `{tostring(jogador)}|{fluxo}|{moeda}|{transacao}|{sku or ""}`
			local s = somasEconomia[chave]
			if s == nil then
				s = {
					jogador = jogador,
					fluxo = fluxo,
					moeda = moeda,
					transacao = transacao,
					sku = sku,
					valor = 0,
					saldo = saldo,
				}
				somasEconomia[chave] = s
			end
			s.valor += valor
			s.saldo = saldo
			return
		end
		enviarEconomia({
			jogador = jogador,
			fluxo = fluxo,
			moeda = moeda,
			transacao = transacao,
			sku = sku,
			valor = valor,
			saldo = saldo,
		})
	end

	function self.Evento(_: Telemetria, jogador: any, nome: string, valor: number?, campos: Campos?)
		if not Telemetry.EVENTOS[nome] then
			op.imprimir(`[Telemetry] evento recusado: "{nome}" não está na lista fechada`)
			return
		end
		enviarCustom(jogador, nome, valor or 1, campos)
	end

	-- Eventos frequentes: só conta; o envio sai somado no Descarregar().
	function self.Contar(_: Telemetria, jogador: any, nome: string, quantidade: number?)
		if not Telemetry.EVENTOS[nome] then
			op.imprimir(`[Telemetry] contagem recusada: "{nome}" não está na lista fechada`)
			return
		end
		local c = contagens[jogador]
		if c == nil then
			c = {}
			contagens[jogador] = c
		end
		c[nome] = (c[nome] or 0) + (quantidade or 1)
	end

	function self.FunilOnboarding(_: Telemetria, jogador: any, passo: number, nomePasso: string)
		if not cabeNoOrcamento() then
			return
		end
		if op.depuracao then
			op.imprimir(`[Telemetry] onboarding {nomeJogador(jogador)} passo {passo} {nomePasso}`)
		else
			op.enviador.funilOnboarding(jogador, passo, nomePasso, nil)
		end
	end

	function self.Funil(_: Telemetria, jogador: any, funil: string, sessao: string?, passo: number, nomePasso: string)
		if not cabeNoOrcamento() then
			return
		end
		if op.depuracao then
			op.imprimir(`[Telemetry] funil {nomeJogador(jogador)} {funil} passo {passo} {nomePasso}`)
		else
			op.enviador.funil(jogador, funil, sessao, passo, nomePasso, nil)
		end
	end

	function self.Progressao(
		_: Telemetria,
		jogador: any,
		caminho: string,
		status: string,
		nivel: number,
		nomeNivel: string
	)
		if not cabeNoOrcamento() then
			return
		end
		if op.depuracao then
			op.imprimir(`[Telemetry] progressão {nomeJogador(jogador)} {caminho} {status} {nivel} {nomeNivel}`)
		else
			op.enviador.progressao(jogador, caminho, status, nivel, nomeNivel, nil)
		end
	end

	-- Manda as somas do minuto. Chamado a cada 60 s pelo Scheduler e ao sair do jogador.
	local function descarregarJogador(jogador: any?)
		for chave, s in somasEconomia do
			if jogador == nil or s.jogador == jogador then
				somasEconomia[chave] = nil
				enviarEconomia(s)
			end
		end
		for j, c in contagens do
			if jogador == nil or j == jogador then
				contagens[j] = nil
				for nome, n in c do
					enviarCustom(j, nome, n, nil)
				end
			end
		end
	end

	function self.Descarregar(_: Telemetria)
		descarregarJogador(nil)
		if cortadosNoMinuto > 0 then
			op.imprimir(`[Telemetry] orçamento cortou {cortadosNoMinuto} envio(s) no último minuto`)
			cortadosNoMinuto = 0
		end
	end

	function self.RemoverJogador(_: Telemetria, jogador: any)
		descarregarJogador(jogador)
	end

	function self.EnviosNoMinuto(_: Telemetria): number
		virarMinuto()
		return enviosNoMinuto
	end

	return self
end

return Telemetry
