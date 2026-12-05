--!strict
local T = require("./_lib/Teste")
local TokenBucket = require("../src/shared/Logic/TokenBucket")

local describe, it, expect = T.describe, T.it, T.expect

describe("TokenBucket", function()
	it("começa cheio e deixa gastar até a capacidade", function()
		local b = TokenBucket.novo(4, 0)
		for _ = 1, 4 do
			expect(TokenBucket.gastar(b, 2, 4, 0)).toBe(true)
		end
		expect(TokenBucket.gastar(b, 2, 4, 0)).toBe(false)
	end)

	it("repõe fichas pela taxa", function()
		local b = TokenBucket.novo(4, 0)
		for _ = 1, 4 do
			TokenBucket.gastar(b, 2, 4, 0)
		end
		expect(TokenBucket.gastar(b, 2, 4, 0.4)).toBe(false) -- 0,8 ficha
		expect(TokenBucket.gastar(b, 2, 4, 0.5)).toBe(true) -- 1 ficha
	end)

	it("não passa da capacidade depois de muito tempo parado", function()
		local b = TokenBucket.novo(4, 0)
		TokenBucket.gastar(b, 2, 4, 1000)
		expect(b.fichas).toBe(3)
	end)

	it("relógio voltando não cria fichas", function()
		local b = TokenBucket.novo(1, 10)
		expect(TokenBucket.gastar(b, 1, 1, 10)).toBe(true)
		expect(TokenBucket.gastar(b, 1, 1, 5)).toBe(false)
		expect(TokenBucket.gastar(b, 1, 1, 10.5)).toBe(false)
		expect(TokenBucket.gastar(b, 1, 1, 11)).toBe(true)
	end)
end)
