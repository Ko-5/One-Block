--!strict
-- Currency: FUNÇÃO ÚNICA de entrada e saída de dinheiro (CONFIG §9, ARCHITECTURE §4.2, ECONOMY §13).
-- - Dinheiro salvo é sempre inteiro; frações ficam só na memória do servidor e entram no próximo pagamento.
-- - Nunca deixa saldo negativo.
-- - Toda mudança chama a Telemetry (economia). Pagamentos frequentes podem ser somados por minuto.
-- Sem dependência do Roblox no carregamento (testável no Lune).

local Validate = require("./Validate")

export type Telemetria = {
	Economia: (
		self: any,
		jogador: any,
		fluxo: "Source" | "Sink",
		moeda: string,
		valor: number,
		saldo: number,
		transacao: string,
		sku: string?,
		somar: boolean?
	) -> (),
}

export type Dependencias = {
	obterPerfil: (jogador: any) -> any?,
	telemetria: Telemetria,
	-- Avisado depois de toda mudança aceita (para mandar o estado novo ao cliente).
	aoMudar: ((jogador: any, saldo: number) -> ())?,
}

export type Moeda = {
	Saldo: (self: Moeda, jogador: any) -> number?,
	Adicionar: (self: Moeda, jogador: any, valor: number, transacao: string, sku: string?, somar: boolean?) -> boolean,
	AdicionarComFracao: (self: Moeda, jogador: any, valor: number, transacao: string, sku: string?) -> number,
	Remover: (self: Moeda, jogador: any, valor: number, transacao: string, sku: string?) -> boolean,
	RemoverJogador: (self: Moeda, jogador: any) -> (),
}

local MOEDA = "Dinheiro"
-- Teto de segurança: maior inteiro exato num número Luau (2^53).
local MAXIMO = 2 ^ 53

local Currency = {}

function Currency.nova(dep: Dependencias): Moeda
	local self = {} :: Moeda
	local fracoes: { [any]: number } = {}

	local function avisar(jogador: any, saldo: number)
		if dep.aoMudar then
			dep.aoMudar(jogador, saldo)
		end
	end

	function self.Saldo(_: Moeda, jogador: any): number?
		local perfil = dep.obterPerfil(jogador)
		if perfil == nil then
			return nil
		end
		return perfil.dinheiro
	end

	-- Soma um valor inteiro positivo. Devolve false (e não muda nada) se o valor for inválido ou o perfil não estiver carregado.
	function self.Adicionar(
		_: Moeda,
		jogador: any,
		valor: number,
		transacao: string,
		sku: string?,
		somar: boolean?
	): boolean
		if not Validate.inteiro(valor, 1, MAXIMO) then
			return false
		end
		local perfil = dep.obterPerfil(jogador)
		if perfil == nil then
			return false
		end
		perfil.dinheiro = math.min(MAXIMO, perfil.dinheiro + valor)
		perfil.totalGanho = math.min(MAXIMO, perfil.totalGanho + valor)
		dep.telemetria:Economia(jogador, "Source", MOEDA, valor, perfil.dinheiro, transacao, sku, somar)
		avisar(jogador, perfil.dinheiro)
		return true
	end

	-- Para pagamentos com fração (ex.: extração a cada 1 s): guarda a fração na memória
	-- e paga só a parte inteira acumulada. Sempre somado por minuto na telemetria.
	-- Devolve quanto foi pago agora (inteiro, pode ser 0).
	function self.AdicionarComFracao(_: Moeda, jogador: any, valor: number, transacao: string, sku: string?): number
		if not Validate.numero(valor, 0, MAXIMO) then
			return 0
		end
		if dep.obterPerfil(jogador) == nil then
			return 0
		end
		local total = (fracoes[jogador] or 0) + valor
		local inteiro = math.floor(total)
		fracoes[jogador] = total - inteiro
		if inteiro >= 1 and self:Adicionar(jogador, inteiro, transacao, sku, true) then
			return inteiro
		end
		return 0
	end

	-- Tira um valor inteiro positivo. Recusa (false) se o saldo não der: nunca fica negativo.
	function self.Remover(_: Moeda, jogador: any, valor: number, transacao: string, sku: string?): boolean
		if not Validate.inteiro(valor, 1, MAXIMO) then
			return false
		end
		local perfil = dep.obterPerfil(jogador)
		if perfil == nil or perfil.dinheiro < valor then
			return false
		end
		perfil.dinheiro -= valor
		dep.telemetria:Economia(jogador, "Sink", MOEDA, valor, perfil.dinheiro, transacao, sku, false)
		avisar(jogador, perfil.dinheiro)
		return true
	end

	-- Ao sair: a fração (< $1) é descartada. [SUPOSIÇÃO: aceitável, ARCHITECTURE §15 P4]
	function self.RemoverJogador(_: Moeda, jogador: any)
		fracoes[jogador] = nil
	end

	return self
end

return Currency
