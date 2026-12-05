--!strict
local T = require("./_lib/Teste")
local Telemetry = require("../src/server/Core/Telemetry")

local describe, it, expect = T.describe, T.it, T.expect

local function montar(depuracao: boolean, jogadores: number)
	local log = { economia = {}, custom = {}, impresso = {} } :: any
	local hora = 0
	local t = Telemetry.nova({
		depuracao = depuracao,
		imprimir = function(s)
			table.insert(log.impresso, s)
		end,
		agora = function()
			return hora
		end,
		quantosJogadores = function()
			return jogadores
		end,
		enviador = {
			economia = function(...)
				table.insert(log.economia, { ... })
			end,
			custom = function(_, nome, valor)
				table.insert(log.custom, { nome, valor })
			end,
			funilOnboarding = function() end,
			funil = function() end,
			progressao = function() end,
		},
	})
	return t, log, function(h)
		hora = h
	end
end

describe("Telemetry", function()
	it("recusa evento fora da lista fechada", function()
		local t, log = montar(false, 1)
		t:Evento(1, "ganhei_dinheiro")
		expect(#log.custom).toBe(0)
		expect(#log.impresso).toBe(1)
	end)

	it("recusa moeda ou transação fora da lista", function()
		local t, log = montar(false, 1)
		t:Economia(1, "Source", "Gemas", 5, 5, "Gameplay")
		t:Economia(1, "Source", "Dinheiro", 5, 5, "Roubo")
		expect(#log.economia).toBe(0)
	end)

	it("contagens frequentes saem somadas no Descarregar", function()
		local t, log = montar(false, 1)
		for _ = 1, 25 do
			t:Contar(1, "block_broken")
		end
		expect(#log.custom).toBe(0)
		t:Descarregar()
		expect(log.custom).toEqual({ { "block_broken", 25 } })
	end)

	it("orçamento: 120 + 20 × jogadores por minuto", function()
		local t, log, setHora = montar(false, 1)
		for _ = 1, 200 do
			t:Evento(1, "suspicious_rate")
		end
		expect(#log.custom).toBe(140)
		setHora(60) -- minuto novo
		t:Evento(1, "suspicious_rate")
		expect(#log.custom).toBe(141)
	end)

	it("modo depuração imprime em vez de enviar", function()
		local t, log = montar(true, 1)
		t:Economia(1, "Source", "Dinheiro", 5, 5, "Gameplay")
		t:Evento(1, "suspicious_rate", 30)
		expect(#log.economia).toBe(0)
		expect(#log.custom).toBe(0)
		expect(#log.impresso).toBe(2)
	end)

	it("ao sair, as somas do jogador são enviadas", function()
		local t, log = montar(false, 2)
		t:Economia("a", "Source", "Dinheiro", 5, 5, "Gameplay", nil, true)
		t:Economia("b", "Source", "Dinheiro", 7, 7, "Gameplay", nil, true)
		t:RemoverJogador("a")
		expect(#log.economia).toBe(1)
		expect(log.economia[1][1]).toBe("a")
	end)
end)
