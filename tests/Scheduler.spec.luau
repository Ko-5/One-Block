--!strict
local T = require("./_lib/Teste")
local Scheduler = require("../src/server/Core/Scheduler")

local describe, it, expect = T.describe, T.it, T.expect

describe("Scheduler", function()
	it("roda cada passo na frequência certa", function()
		local s = Scheduler.novo()
		local c = { r10 = 0, r1 = 0, r60 = 0 }
		s:Registrar("10Hz", "a", function()
			c.r10 += 1
		end)
		s:Registrar("1Hz", "b", function()
			c.r1 += 1
		end)
		s:Registrar("1/60Hz", "c", function()
			c.r60 += 1
		end)
		for _ = 1, 60 * 61 do -- 61 s a 60 quadros por segundo
			s:Avancar(1 / 60)
		end
		expect(c.r10).toBeGreaterThanOrEqual(609)
		expect(c.r10).toBeLessThanOrEqual(611)
		expect(c.r1).toBe(61)
		expect(c.r60).toBe(1)
	end)

	it("tarefa com erro não derruba as outras", function()
		local erros = 0
		local s = Scheduler.novo(function()
			erros += 1
		end)
		local rodou = 0
		s:Registrar("1Hz", "ruim", function()
			error("x")
		end)
		s:Registrar("1Hz", "boa", function()
			rodou += 1
		end)
		s:Avancar(1)
		expect(erros).toBe(1)
		expect(rodou).toBe(1)
	end)

	it("servidor travado não dispara centenas de passos de uma vez", function()
		local s = Scheduler.novo()
		local n = 0
		s:Registrar("10Hz", "a", function()
			n += 1
		end)
		s:Avancar(30)
		expect(n).toBe(5)
	end)
end)
