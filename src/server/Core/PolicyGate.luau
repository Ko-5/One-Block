--!strict
-- PolicyGate (ARCHITECTURE §6.7, CONFIG pilar 10): consulta a política do jogador ao entrar e guarda na memória.
-- Regra: se a consulta FALHAR (ou ainda não terminou), trata como PROIBIDO.
-- Hoje o jogo não tem item aleatório pago nem troca; o portão fica pronto para o S15.
-- Sem dependência do Roblox no carregamento: a consulta vem de fora (testável no Lune).

export type Politica = {
	consultou: boolean, -- false = a consulta falhou; tudo proibido
	aleatorioPagoPermitido: boolean,
	trocaPagaPermitida: boolean,
}

export type Dependencias = {
	-- No jogo: PolicyService:GetPolicyInfoForPlayerAsync(jogador). Pode lançar erro.
	consultar: (jogador: any) -> { [string]: any },
	aoFalhar: ((jogador: any, erro: string) -> ())?,
}

export type Portao = {
	Carregar: (self: Portao, jogador: any) -> Politica,
	Politica: (self: Portao, jogador: any) -> Politica,
	PodeItemAleatorioPago: (self: Portao, jogador: any) -> boolean,
	PodeTrocaPaga: (self: Portao, jogador: any) -> boolean,
	RemoverJogador: (self: Portao, jogador: any) -> (),
}

local PROIBIDO: Politica = table.freeze({
	consultou = false,
	aleatorioPagoPermitido = false,
	trocaPagaPermitida = false,
})

local PolicyGate = {}

PolicyGate.PROIBIDO = PROIBIDO

function PolicyGate.novo(dep: Dependencias): Portao
	local self = {} :: Portao
	local politicas: { [any]: Politica } = {}

	-- Faz a consulta (pode esperar a internet). Qualquer falha = PROIBIDO.
	function self.Carregar(_: Portao, jogador: any): Politica
		local ok, info = pcall(dep.consultar, jogador)
		local politica: Politica
		if ok and type(info) == "table" then
			local restrito = info.ArePaidRandomItemsRestricted
			local troca = info.IsPaidItemTradingAllowed
			politica = {
				consultou = true,
				-- Só libera com resposta explícita; campo faltando = proibido.
				aleatorioPagoPermitido = restrito == false,
				trocaPagaPermitida = troca == true,
			}
		else
			if dep.aoFalhar then
				dep.aoFalhar(jogador, tostring(info))
			end
			politica = PROIBIDO
		end
		politicas[jogador] = politica
		return politica
	end

	function self.Politica(_: Portao, jogador: any): Politica
		return politicas[jogador] or PROIBIDO
	end

	function self.PodeItemAleatorioPago(_: Portao, jogador: any): boolean
		return self:Politica(jogador).aleatorioPagoPermitido
	end

	function self.PodeTrocaPaga(_: Portao, jogador: any): boolean
		return self:Politica(jogador).trocaPagaPermitida
	end

	function self.RemoverJogador(_: Portao, jogador: any)
		politicas[jogador] = nil
	end

	return self
end

return PolicyGate
