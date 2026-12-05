--!strict
local T = require("./_lib/Teste")
local Migrations = require("../src/shared/Logic/Migrations")
local PerfilPadrao = require("../src/shared/Logic/PerfilPadrao")
local perfilV0 = require("./fixtures/perfil_v0")

local describe, it, expect = T.describe, T.it, T.expect

-- Imita o Reconcile() do ProfileStore: preenche chaves que faltam (recursivo) a partir do modelo.
local function reconciliar(alvo: { [string]: any }, modelo: { [string]: any })
	for k, v in modelo do
		if type(k) == "string" then
			if alvo[k] == nil then
				alvo[k] = if type(v) == "table" then table.clone(v) else v
			elseif type(alvo[k]) == "table" and type(v) == "table" then
				reconciliar(alvo[k], v)
			end
		end
	end
end

describe("Migrations", function()
	it("perfil sem versão é v0", function()
		expect(Migrations.versaoDe({})).toBe(0)
		expect(Migrations.versaoDe({ versao = 1 })).toBe(1)
	end)

	it("v0 → v1: versão, dinheiro arredondado para CIMA e ajustes viram config", function()
		local dados = perfilV0()
		local r = Migrations.migrar(dados)
		expect(r.ok).toBe(true)
		expect(r.de).toBe(0)
		expect(r.para).toBe(1)
		expect(dados.versao).toBe(1)
		expect(dados.dinheiro).toBe(1251)
		expect(dados.ajustes).toBeNil()
		expect(dados.config).toEqual({ volume = 35, tremorTela = false })
	end)

	it("v0 migrado + Reconcile fica com todos os campos do v1 e mantém o que foi migrado", function()
		local dados = perfilV0()
		Migrations.migrar(dados)
		reconciliar(dados, PerfilPadrao.novo() :: any)
		local modelo = PerfilPadrao.novo() :: any
		for k in modelo do
			expect(dados[k] ~= nil).toBe(true)
		end
		expect(dados.config.volume).toBe(35)
		expect(dados.config.efeitosBaixos).toBe(false)
		expect(dados.dinheiro).toBe(1251)
	end)

	it("migração nunca apaga dinheiro (lixo vira 0, não erro)", function()
		for _, d in { -5, 0 / 0, math.huge, "100" } :: { any } do
			local dados = { dinheiro = d }
			expect(Migrations.migrar(dados).ok).toBe(true)
			expect(dados.dinheiro).toBe(0)
		end
	end)

	it("perfil v1 não muda", function()
		local dados = PerfilPadrao.novo() :: any
		dados.dinheiro = 77
		local r = Migrations.migrar(dados)
		expect(r.ok).toBe(true)
		expect(r.de).toBe(1)
		expect(dados.dinheiro).toBe(77)
	end)

	it("perfil de versão mais nova é recusado sem ser tocado", function()
		local dados = { versao = 99, dinheiro = 5 }
		local r = Migrations.migrar(dados)
		expect(r.ok).toBe(false)
		expect(dados.versao).toBe(99)
		expect(dados.dinheiro).toBe(5)
	end)

	it("perfil novo já nasce na versão atual", function()
		expect(PerfilPadrao.novo().versao).toBe(Migrations.VERSAO_ATUAL)
	end)
end)
