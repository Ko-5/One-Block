--!strict
-- Mini-executor de testes no estilo Jest (describe / it / expect) para o Lune.
-- Motivo: o Jest-Lua hoje só roda dentro do Roblox (não no Lune); ver docs/DECISOES.md.

type Caso = { nome: string, fn: () -> () }
type Grupo = { nome: string, casos: { Caso }, antes: { () -> () } }

local Teste = {}

local grupos: { Grupo } = {}
local grupoAtual: Grupo? = nil

local function formatar(v: any): string
	if type(v) == "string" then
		return string.format("%q", v)
	elseif type(v) == "table" then
		local partes = {}
		for k, x in v do
			table.insert(partes, `{tostring(k)}={formatar(x)}`)
		end
		table.sort(partes)
		return "{" .. table.concat(partes, ", ") .. "}"
	end
	return tostring(v)
end

local function iguaisProfundo(a: any, b: any): boolean
	if a == b then
		return true
	end
	if a ~= a and b ~= b then
		return true -- NaN == NaN para fins de teste
	end
	if type(a) ~= "table" or type(b) ~= "table" then
		return false
	end
	for k, v in a do
		if not iguaisProfundo(v, b[k]) then
			return false
		end
	end
	for k in b do
		if a[k] == nil then
			return false
		end
	end
	return true
end

function Teste.describe(nome: string, fn: () -> ())
	local g: Grupo = { nome = nome, casos = {}, antes = {} }
	table.insert(grupos, g)
	grupoAtual = g
	fn()
	grupoAtual = nil
end

function Teste.it(nome: string, fn: () -> ())
	assert(grupoAtual, "it() fora de describe()")
	table.insert(grupoAtual.casos, { nome = nome, fn = fn })
end

function Teste.beforeEach(fn: () -> ())
	assert(grupoAtual, "beforeEach() fora de describe()")
	table.insert(grupoAtual.antes, fn)
end

export type Expect = {
	toBe: (esperado: any) -> (),
	toEqual: (esperado: any) -> (),
	toBeTruthy: () -> (),
	toBeFalsy: () -> (),
	toBeNil: () -> (),
	toBeCloseTo: (esperado: number, casas: number?) -> (),
	toBeGreaterThanOrEqual: (n: number) -> (),
	toBeLessThanOrEqual: (n: number) -> (),
	never: Expect,
}

local function criarExpect(valor: any, negado: boolean): Expect
	local e = {} :: any
	local function conferir(ok: boolean, msg: string)
		if negado then
			ok = not ok
			msg = "NÃO " .. msg
		end
		if not ok then
			error(msg, 3)
		end
	end
	function e.toBe(esperado)
		conferir(valor == esperado, `esperado {formatar(esperado)}, veio {formatar(valor)}`)
	end
	function e.toEqual(esperado)
		conferir(iguaisProfundo(valor, esperado), `esperado {formatar(esperado)}, veio {formatar(valor)}`)
	end
	function e.toBeTruthy()
		conferir(not not valor, `esperado verdadeiro, veio {formatar(valor)}`)
	end
	function e.toBeFalsy()
		conferir(not valor, `esperado falso, veio {formatar(valor)}`)
	end
	function e.toBeNil()
		conferir(valor == nil, `esperado nil, veio {formatar(valor)}`)
	end
	function e.toBeCloseTo(esperado, casas)
		local tol = 10 ^ -(casas or 2) / 2
		conferir(math.abs(valor - esperado) < tol, `esperado ~{esperado}, veio {formatar(valor)}`)
	end
	function e.toBeGreaterThanOrEqual(n)
		conferir(valor >= n, `esperado >= {n}, veio {formatar(valor)}`)
	end
	function e.toBeLessThanOrEqual(n)
		conferir(valor <= n, `esperado <= {n}, veio {formatar(valor)}`)
	end
	if not negado then
		e.never = criarExpect(valor, true)
	end
	return e
end

function Teste.expect(valor: any): Expect
	return criarExpect(valor, false)
end

-- Roda tudo e devolve (passaram, falharam).
function Teste.rodar(): (number, number)
	local passaram, falharam = 0, 0
	for _, g in grupos do
		print(g.nome)
		for _, c in g.casos do
			for _, antes in g.antes do
				antes()
			end
			local ok, erro = pcall(c.fn)
			if ok then
				passaram += 1
				print(`  ✓ {c.nome}`)
			else
				falharam += 1
				print(`  ✗ {c.nome}\n      {erro}`)
			end
		end
	end
	return passaram, falharam
end

return Teste
