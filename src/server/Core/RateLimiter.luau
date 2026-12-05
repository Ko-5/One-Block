--!strict
-- RateLimiter: balde de fichas por jogador e por remoto + contador de suspeita (ARCHITECTURE §6.1).
-- Sem dependência do Roblox: o relógio e as reações vêm de fora (testável no Lune).

local TokenBucket = require("../../shared/Logic/TokenBucket")
local LimitesPadrao = require("./Limites")

export type Limite = { balde: string, taxa: number, max: number }

export type Opcoes = {
	agora: () -> number,
	limites: { [string]: Limite }?,
	-- Chamado uma vez quando a suspeita passa de AVISAR_EM.
	aoAvisar: ((jogador: any, remoto: string, suspeita: number) -> ())?,
	-- Chamado uma vez quando a suspeita passa de EXPULSAR_EM.
	aoExpulsar: ((jogador: any, remoto: string, suspeita: number) -> ())?,
}

type EstadoJogador = {
	baldes: { [string]: TokenBucket.Balde },
	suspeita: number,
	suspeitaHora: number,
	avisado: boolean,
	expulso: boolean,
}

export type RateLimiter = {
	Permitir: (self: RateLimiter, jogador: any, remoto: string) -> boolean,
	Suspeita: (self: RateLimiter, jogador: any) -> number,
	Remover: (self: RateLimiter, jogador: any) -> (),
}

local RateLimiter = {}

function RateLimiter.novo(opcoes: Opcoes): RateLimiter
	local limites = opcoes.limites or LimitesPadrao.porRemoto
	local cfgSuspeita = LimitesPadrao.suspeita
	local estados: { [any]: EstadoJogador } = {}

	local function estadoDe(jogador: any, agora: number): EstadoJogador
		local e = estados[jogador]
		if e == nil then
			e = { baldes = {}, suspeita = 0, suspeitaHora = agora, avisado = false, expulso = false }
			estados[jogador] = e
		end
		return e
	end

	-- A suspeita cai com o tempo; voltou abaixo do aviso = pode avisar de novo.
	local function decair(e: EstadoJogador, agora: number)
		local passado = agora - e.suspeitaHora
		if passado > 0 then
			e.suspeita = math.max(0, e.suspeita - passado * cfgSuspeita.QUEDA_POR_SEGUNDO)
		end
		e.suspeitaHora = math.max(e.suspeitaHora, agora)
		if e.suspeita < cfgSuspeita.AVISAR_EM then
			e.avisado = false
		end
	end

	local self = {} :: RateLimiter

	function self.Permitir(_: RateLimiter, jogador: any, remoto: string): boolean
		local agora = opcoes.agora()
		local limite = limites[remoto]
		if limite == nil then
			-- Remoto sem linha na tabela = erro de programação: recusa sempre.
			return false
		end

		local e = estadoDe(jogador, agora)
		local balde = e.baldes[limite.balde]
		if balde == nil then
			balde = TokenBucket.novo(limite.max, agora)
			e.baldes[limite.balde] = balde
		end

		if TokenBucket.gastar(balde, limite.taxa, limite.max, agora) then
			decair(e, agora)
			return true
		end

		-- Estourou: descarta e soma suspeita.
		decair(e, agora)
		e.suspeita += 1
		if not e.avisado and e.suspeita >= cfgSuspeita.AVISAR_EM then
			e.avisado = true
			if opcoes.aoAvisar then
				opcoes.aoAvisar(jogador, remoto, e.suspeita)
			end
		end
		if not e.expulso and e.suspeita >= cfgSuspeita.EXPULSAR_EM then
			e.expulso = true
			if opcoes.aoExpulsar then
				opcoes.aoExpulsar(jogador, remoto, e.suspeita)
			end
		end
		return false
	end

	function self.Suspeita(_: RateLimiter, jogador: any): number
		local e = estados[jogador]
		if e == nil then
			return 0
		end
		decair(e, opcoes.agora())
		return e.suspeita
	end

	function self.Remover(_: RateLimiter, jogador: any)
		estados[jogador] = nil
	end

	return self
end

return RateLimiter
