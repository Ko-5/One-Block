--!strict
local T = require("./_lib/Teste")
local PolicyGate = require("../src/server/Core/PolicyGate")

local describe, it, expect = T.describe, T.it, T.expect

describe("PolicyGate", function()
	it("consulta que falha = proibido", function()
		local falhas = 0
		local p = PolicyGate.novo({
			consultar = function()
				error("HTTP 500")
			end,
			aoFalhar = function()
				falhas += 1
			end,
		})
		local pol = p:Carregar(1)
		expect(pol.consultou).toBe(false)
		expect(p:PodeItemAleatorioPago(1)).toBe(false)
		expect(p:PodeTrocaPaga(1)).toBe(false)
		expect(falhas).toBe(1)
	end)

	it("antes de consultar = proibido", function()
		local p = PolicyGate.novo({
			consultar = function()
				return {}
			end,
		})
		expect(p:PodeItemAleatorioPago(1)).toBe(false)
		expect(p:PodeTrocaPaga(1)).toBe(false)
	end)

	it("resposta explícita libera", function()
		local p = PolicyGate.novo({
			consultar = function()
				return { ArePaidRandomItemsRestricted = false, IsPaidItemTradingAllowed = true }
			end,
		})
		p:Carregar(1)
		expect(p:PodeItemAleatorioPago(1)).toBe(true)
		expect(p:PodeTrocaPaga(1)).toBe(true)
	end)

	it("restrito = proibido; campo faltando = proibido", function()
		local p = PolicyGate.novo({
			consultar = function()
				return { ArePaidRandomItemsRestricted = true }
			end,
		})
		p:Carregar(1)
		expect(p:PodeItemAleatorioPago(1)).toBe(false)
		expect(p:PodeTrocaPaga(1)).toBe(false)
	end)

	it("resposta que não é tabela = proibido", function()
		local p = PolicyGate.novo({
			consultar = function()
				return nil :: any
			end,
		})
		expect(p:Carregar(1).consultou).toBe(false)
	end)
end)
