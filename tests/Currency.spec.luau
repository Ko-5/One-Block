--!strict
local T = require("./_lib/Teste")
local Currency = require("../src/server/Core/Currency")
local Telemetry = require("../src/server/Core/Telemetry")
local PerfilPadrao = require("../src/shared/Logic/PerfilPadrao")

local describe, it, expect, beforeEach = T.describe, T.it, T.expect, T.beforeEach

describe("Currency", function()
	local perfil: any
	local enviados: { any }
	local impressos: { string }
	local telemetria: any
	local moeda: any

	beforeEach(function()
		perfil = PerfilPadrao.novo()
		enviados = {}
		impressos = {}
		telemetria = Telemetry.nova({
			depuracao = false,
			imprimir = function(t)
				table.insert(impressos, t)
			end,
			agora = function()
				return 0
			end,
			quantosJogadores = function()
				return 1
			end,
			enviador = {
				economia = function(_, fluxo, m, valor, saldo, transacao, sku)
					table.insert(enviados, { fluxo, m, valor, saldo, transacao, sku })
				end,
				custom = function() end,
				funilOnboarding = function() end,
				funil = function() end,
				progressao = function() end,
			},
		})
		moeda = Currency.nova({
			obterPerfil = function()
				return perfil
			end,
			telemetria = telemetria,
		})
	end)

	it("soma dinheiro e totalGanho e registra fonte", function()
		expect(moeda:Adicionar(1, 100, "Gameplay", "quebra")).toBe(true)
		expect(perfil.dinheiro).toBe(100)
		expect(perfil.totalGanho).toBe(100)
		expect(enviados).toEqual({ { "Source", "Dinheiro", 100, 100, "Gameplay", "quebra" } })
	end)

	it("tira dinheiro e registra sumidouro", function()
		moeda:Adicionar(1, 100, "Gameplay")
		expect(moeda:Remover(1, 30, "Gameplay", "picareta_2")).toBe(true)
		expect(perfil.dinheiro).toBe(70)
		expect(perfil.totalGanho).toBe(100)
		expect(enviados[2]).toEqual({ "Sink", "Dinheiro", 30, 70, "Gameplay", "picareta_2" })
	end)

	it("recusa saldo negativo sem mudar nada", function()
		moeda:Adicionar(1, 10, "Gameplay")
		expect(moeda:Remover(1, 11, "Gameplay")).toBe(false)
		expect(perfil.dinheiro).toBe(10)
		expect(#enviados).toBe(1)
	end)

	it("recusa valor inválido (zero, negativo, fração, NaN, infinito)", function()
		for _, v in { 0, -5, 1.5, 0 / 0, math.huge } do
			expect(moeda:Adicionar(1, v, "Gameplay")).toBe(false)
			expect(moeda:Remover(1, v, "Gameplay")).toBe(false)
		end
		expect(perfil.dinheiro).toBe(0)
		expect(#enviados).toBe(0)
	end)

	it("recusa quando o perfil não carregou", function()
		local m = Currency.nova({
			obterPerfil = function()
				return nil
			end,
			telemetria = telemetria,
		})
		expect(m:Adicionar(1, 5, "Gameplay")).toBe(false)
		expect(m:Remover(1, 5, "Gameplay")).toBe(false)
		expect(m:Saldo(1)).toBeNil()
	end)

	it("frações ficam na memória e entram no próximo pagamento", function()
		expect(moeda:AdicionarComFracao(1, 0.4, "Gameplay")).toBe(0)
		expect(moeda:AdicionarComFracao(1, 0.4, "Gameplay")).toBe(0)
		expect(moeda:AdicionarComFracao(1, 0.4, "Gameplay")).toBe(1)
		expect(perfil.dinheiro).toBe(1)
		expect(moeda:AdicionarComFracao(1, 2.9, "Gameplay")).toBe(3)
		expect(perfil.dinheiro).toBe(4)
	end)

	it("pagamentos somados saem num envio só por minuto", function()
		for _ = 1, 60 do
			moeda:Adicionar(1, 5, "Gameplay", "extracao", true)
		end
		expect(#enviados).toBe(0)
		telemetria:Descarregar()
		expect(enviados).toEqual({ { "Source", "Dinheiro", 300, 300, "Gameplay", "extracao" } })
	end)
end)
