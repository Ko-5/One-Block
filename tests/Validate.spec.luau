--!strict
local T = require("./_lib/Teste")
local Validate = require("../src/server/Core/Validate")
local AjusteService = require("../src/server/Services/AjusteService")
local PerfilPadrao = require("../src/shared/Logic/PerfilPadrao")

local describe, it, expect = T.describe, T.it, T.expect

local NAN = 0 / 0
local INF = math.huge

describe("Validate: conferências de tipo", function()
	it("numeroFinito recusa NaN, ±infinito e não-números", function()
		expect(Validate.numeroFinito(1.5)).toBe(true)
		expect(Validate.numeroFinito(NAN)).toBe(false)
		expect(Validate.numeroFinito(INF)).toBe(false)
		expect(Validate.numeroFinito(-INF)).toBe(false)
		expect(Validate.numeroFinito("1")).toBe(false)
		expect(Validate.numeroFinito(nil)).toBe(false)
	end)

	it("inteiro confere faixa e fração", function()
		expect(Validate.inteiro(5, 1, 10)).toBe(true)
		expect(Validate.inteiro(5.5, 1, 10)).toBe(false)
		expect(Validate.inteiro(0, 1, 10)).toBe(false)
		expect(Validate.inteiro(11, 1, 10)).toBe(false)
		expect(Validate.inteiro(NAN, 1, 10)).toBe(false)
	end)

	it("enumId só aceita ids que existem", function()
		local ids = { [1] = "a", [2] = "b" }
		expect(Validate.enumId(1, ids)).toBe(true)
		expect(Validate.enumId(3, ids)).toBe(false)
		expect(Validate.enumId(1.5, ids)).toBe(false)
		expect(Validate.enumId(NAN, ids)).toBe(false)
	end)

	it("texto confere UTF-8 e tamanho", function()
		expect(Validate.texto("ilha", 10)).toBe(true)
		expect(Validate.texto("ação", 4)).toBe(true)
		expect(Validate.texto("muito longo", 4)).toBe(false)
		expect(Validate.texto("\255\254", 10)).toBe(false)
		expect(Validate.texto(5, 10)).toBe(false)
	end)
end)

describe("Validate: ordem fixa do pedido", function()
	local function montar(perfil: any, permitirTaxa: boolean)
		local recusas = {}
		local v = Validate.novo({
			rateLimiter = {
				Permitir = function()
					return permitirTaxa
				end,
			},
			obterPerfil = function()
				return perfil
			end,
			aoRecusar = function(_, _, motivo)
				table.insert(recusas, motivo)
			end,
		})
		return v, recusas
	end

	it("passa e devolve os dados limpos", function()
		local v = montar(PerfilPadrao.novo(), true)
		local ok, limpos = v:Conferir(1, AjusteService.REGRAS, { Chave = 2, Valor = 40 })
		expect(ok).toBe(true)
		expect(limpos.valor).toBe(40)
	end)

	it("1º confere a taxa (antes de olhar os dados)", function()
		local v, recusas = montar(nil, false)
		local ok, _, motivo = v:Conferir(1, AjusteService.REGRAS, { Chave = 99, Valor = NAN })
		expect(ok).toBe(false)
		expect(motivo).toBe("taxa")
		expect(recusas).toEqual({ "taxa" })
	end)

	it("recusa NaN, infinito e enum inválido sem lançar erro", function()
		local v = montar(PerfilPadrao.novo(), true)
		for _, dados in
			{
				{ Chave = 2, Valor = NAN },
				{ Chave = 2, Valor = INF },
				{ Chave = 2, Valor = -INF },
				{ Chave = 0, Valor = 1 },
				{ Chave = 200, Valor = 1 },
				{ Chave = 1, Valor = 2 }, -- booleano só aceita 0/1
				{ Chave = 2, Valor = 101 },
				{ Chave = 2, Valor = 50.5 },
				"lixo",
				nil,
			} :: { any }
		do
			local ok, _, motivo = v:Conferir(1, AjusteService.REGRAS, dados)
			expect(ok).toBe(false)
			expect(motivo).toBe("tipos")
		end
	end)

	it("recusa enquanto o perfil não carregou (estado)", function()
		local v = montar(nil, true)
		local ok, _, motivo = v:Conferir(1, AjusteService.REGRAS, { Chave = 2, Valor = 40 })
		expect(ok).toBe(false)
		expect(motivo).toBe("estado")
	end)

	it("função de tipos que lança erro vira recusa, não erro", function()
		local v = montar(PerfilPadrao.novo(), true)
		local ok, _, motivo = v:Conferir(1, {
			remoto = "Ajuste",
			tipos = function()
				error("boom")
			end,
		}, {})
		expect(ok).toBe(false)
		expect(motivo).toBe("tipos")
	end)

	it("distância vem antes da permissão", function()
		local v = montar(PerfilPadrao.novo(), true)
		local chamouPermissao = false
		local ok, _, motivo = v:Conferir(1, {
			remoto = "Ajuste",
			tipos = function(d)
				return d
			end,
			distancia = function()
				return false
			end,
			permissao = function()
				chamouPermissao = true
				return true
			end,
		}, {})
		expect(ok).toBe(false)
		expect(motivo).toBe("distancia")
		expect(chamouPermissao).toBe(false)
	end)

	it("permissão negada", function()
		local v = montar(PerfilPadrao.novo(), true)
		local _, _, motivo = v:Conferir(1, {
			remoto = "Ajuste",
			tipos = function(d)
				return d
			end,
			permissao = function()
				return false
			end,
		}, {})
		expect(motivo).toBe("permissao")
	end)

	it("precisaPersonagem sem personagem vivo = estado", function()
		local v = Validate.novo({
			rateLimiter = {
				Permitir = function()
					return true
				end,
			},
			obterPerfil = function()
				return {}
			end,
			personagemVivo = function()
				return false
			end,
		})
		local _, _, motivo = v:Conferir(1, {
			remoto = "Ajuste",
			precisaPersonagem = true,
			tipos = function(d)
				return d
			end,
		}, {})
		expect(motivo).toBe("estado")
	end)
end)

describe("AjusteService", function()
	it("aplica booleano e inteiro no perfil", function()
		local perfil = PerfilPadrao.novo()
		AjusteService.aplicar(perfil, AjusteService.conferirTipos({ Chave = 1, Valor = 0 }) :: any)
		AjusteService.aplicar(perfil, AjusteService.conferirTipos({ Chave = 2, Valor = 15 }) :: any)
		expect(perfil.config.tremorTela).toBe(false)
		expect(perfil.config.volume).toBe(15)
		expect(AjusteService.paraCliente(perfil)).toEqual({ TremorTela = false, Volume = 15, EfeitosBaixos = false })
	end)
end)
