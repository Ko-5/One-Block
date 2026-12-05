--!strict
local T = require("./_lib/Teste")
local RateLimiter = require("../src/server/Core/RateLimiter")
local Limites = require("../src/server/Core/Limites")

local describe, it, expect = T.describe, T.it, T.expect

describe("RateLimiter", function()
	it("deixa passar dentro do balde do Ajuste (2/s, até 4)", function()
		local hora = 0
		local rl = RateLimiter.novo({
			agora = function()
				return hora
			end,
		})
		for _ = 1, 4 do
			expect(rl:Permitir(1, "Ajuste")).toBe(true)
		end
		expect(rl:Permitir(1, "Ajuste")).toBe(false)
		hora = 0.5
		expect(rl:Permitir(1, "Ajuste")).toBe(true)
	end)

	it("cada jogador tem o próprio balde", function()
		local rl = RateLimiter.novo({
			agora = function()
				return 0
			end,
		})
		for _ = 1, 4 do
			rl:Permitir(1, "Ajuste")
		end
		expect(rl:Permitir(1, "Ajuste")).toBe(false)
		expect(rl:Permitir(2, "Ajuste")).toBe(true)
	end)

	it("remotos de compra dividem o mesmo balde", function()
		local rl = RateLimiter.novo({
			agora = function()
				return 0
			end,
		})
		for _ = 1, 3 do
			expect(rl:Permitir(1, "ComprarFerramenta")).toBe(true)
			expect(rl:Permitir(1, "ConstruirIlha")).toBe(true)
		end
		expect(rl:Permitir(1, "ComprarEstrela")).toBe(false)
	end)

	it("remoto fora da tabela é sempre recusado", function()
		local rl = RateLimiter.novo({
			agora = function()
				return 0
			end,
		})
		expect(rl:Permitir(1, "GanheiDinheiro")).toBe(false)
	end)

	it("spam de 50/s por 1 s: corta, avisa suspeita uma vez e não expulsa", function()
		local hora = 0
		local avisos, expulsoes, aceitos = 0, 0, 0
		local rl = RateLimiter.novo({
			agora = function()
				return hora
			end,
			aoAvisar = function()
				avisos += 1
			end,
			aoExpulsar = function()
				expulsoes += 1
			end,
		})
		for i = 1, 50 do
			hora = i / 50
			if rl:Permitir(1, "Ajuste") then
				aceitos += 1
			end
		end
		expect(aceitos).toBeLessThanOrEqual(6) -- 4 do balde + ~2 repostos
		expect(avisos).toBe(1)
		expect(expulsoes).toBe(0)
	end)

	it("spam de 50/s contínuo por 4 s: expulsa uma vez (sem banir)", function()
		local hora = 0
		local expulsoes = 0
		local rl = RateLimiter.novo({
			agora = function()
				return hora
			end,
			aoExpulsar = function()
				expulsoes += 1
			end,
		})
		for i = 1, 200 do
			hora = i / 50
			rl:Permitir(1, "Ajuste")
		end
		expect(expulsoes).toBe(1)
	end)

	it("a suspeita cai com o tempo", function()
		local hora = 0
		local rl = RateLimiter.novo({
			agora = function()
				return hora
			end,
		})
		for _ = 1, 14 do
			rl:Permitir(1, "Ajuste")
		end
		expect(rl:Suspeita(1)).toBe(10)
		hora = 5
		expect(rl:Suspeita(1)).toBe(0)
	end)

	it("a tabela tem todos os remotos do ARCHITECTURE §6.3", function()
		for _, nome in
			{
				"SegurarInicio",
				"SegurarFim",
				"UsarBlocoSalvo",
				"ComprarFerramenta",
				"ComprarEstrela",
				"ComprarExtrator",
				"ConstruirIlha",
				"ComprarExpansao",
				"RecolherCofre",
				"Curtir",
				"DicaVista",
				"Ajuste",
				"IrPara",
			}
		do
			expect(Limites.porRemoto[nome] ~= nil).toBe(true)
		end
	end)
end)
