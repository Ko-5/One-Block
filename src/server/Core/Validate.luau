--!strict
-- Validate: TODO pedido do cliente passa por aqui, nesta ordem fixa (CONFIG §4, ARCHITECTURE §6.1):
--   1. limite de taxa  2. tipos e faixas  3. textos  4. estado  5. distância  6. permissão  7. aplica
-- Sem dependência do Roblox no carregamento: perfil, limitador e personagem vêm de fora (testável no Lune).

local Validate = {}

---------------------------------------------------------------------------
-- Conferências de tipo puras (passo 2 e 3)
---------------------------------------------------------------------------

-- Número de verdade: não é NaN (x ~= x) nem ±infinito.
function Validate.numeroFinito(x: any): boolean
	return type(x) == "number" and x == x and x ~= math.huge and x ~= -math.huge
end

-- Inteiro finito dentro da faixa [min, max].
function Validate.inteiro(x: any, min: number, max: number): boolean
	return Validate.numeroFinito(x) and x == math.floor(x) and x >= min and x <= max
end

-- Número finito dentro da faixa [min, max].
function Validate.numero(x: any, min: number, max: number): boolean
	return Validate.numeroFinito(x) and x >= min and x <= max
end

-- Id de enum: inteiro que existe na tabela de ids.
function Validate.enumId(x: any, ids: { [number]: any }): boolean
	return Validate.numeroFinito(x) and x == math.floor(x) and ids[x] ~= nil
end

-- Texto: UTF-8 válido e com no máximo `maxLetras` letras (o filtro de texto é feito pelo chamador no servidor).
function Validate.texto(x: any, maxLetras: number): boolean
	if type(x) ~= "string" then
		return false
	end
	local n = utf8.len(x)
	return n ~= nil and n <= maxLetras
end

---------------------------------------------------------------------------
-- Pedido completo (passos 1 a 6)
---------------------------------------------------------------------------

export type Motivo = "taxa" | "tipos" | "estado" | "distancia" | "permissao"

-- Regras de um remoto. Só `remoto` e `tipos` são obrigatórios.
export type Regras = {
	remoto: string,
	-- Passo 2/3: recebe os dados crus e devolve os dados limpos, ou nil se inválidos.
	tipos: (dados: any) -> any?,
	-- Passo 4 extra (além de "perfil carregado", que é sempre conferido).
	precisaPersonagem: boolean?,
	estado: ((jogador: any, perfil: any) -> boolean)?,
	-- Passo 5: confere a distância no servidor (ex.: HumanoidRootPart até o alvo).
	distancia: ((jogador: any, dados: any) -> boolean)?,
	-- Passo 6: posse, nível, saldo, dono da ilha...
	permissao: ((jogador: any, perfil: any, dados: any) -> boolean)?,
}

export type Dependencias = {
	rateLimiter: { Permitir: (self: any, jogador: any, remoto: string) -> boolean },
	obterPerfil: (jogador: any) -> any?,
	-- Personagem vivo? (só usado quando regras.precisaPersonagem)
	personagemVivo: ((jogador: any) -> boolean)?,
	-- Em ação exclusiva? (ex.: tutorial bloqueando a loja) [reservado]
	emAcaoExclusiva: ((jogador: any, remoto: string) -> boolean)?,
	-- Chamado em toda recusa (modo depuração imprime no console).
	aoRecusar: ((jogador: any, remoto: string, motivo: Motivo) -> ())?,
}

export type Validador = {
	Conferir: (self: Validador, jogador: any, regras: Regras, dados: any) -> (boolean, any?, Motivo?),
}

function Validate.novo(dep: Dependencias): Validador
	local self = {} :: Validador

	local function recusar(jogador: any, remoto: string, motivo: Motivo): (boolean, any?, Motivo?)
		if dep.aoRecusar then
			dep.aoRecusar(jogador, remoto, motivo)
		end
		return false, nil, motivo
	end

	-- Devolve (true, dadosLimpos) se tudo passou. Quem chama só aplica (passo 7) se for true.
	-- Nunca lança erro por causa de dados do cliente.
	function self.Conferir(_: Validador, jogador: any, regras: Regras, dados: any): (boolean, any?, Motivo?)
		local remoto = regras.remoto

		-- 1. Limite de taxa
		if not dep.rateLimiter:Permitir(jogador, remoto) then
			return recusar(jogador, remoto, "taxa")
		end

		-- 2/3. Tipos, faixas e textos
		local okTipos, limpos = pcall(regras.tipos, dados)
		if not okTipos or limpos == nil then
			return recusar(jogador, remoto, "tipos")
		end

		-- 4. Estado: perfil carregado (sempre), personagem vivo, ação exclusiva
		local perfil = dep.obterPerfil(jogador)
		if perfil == nil then
			return recusar(jogador, remoto, "estado")
		end
		if regras.precisaPersonagem and not (dep.personagemVivo and dep.personagemVivo(jogador)) then
			return recusar(jogador, remoto, "estado")
		end
		if dep.emAcaoExclusiva and dep.emAcaoExclusiva(jogador, remoto) then
			return recusar(jogador, remoto, "estado")
		end
		if regras.estado and not regras.estado(jogador, perfil) then
			return recusar(jogador, remoto, "estado")
		end

		-- 5. Distância
		if regras.distancia and not regras.distancia(jogador, limpos) then
			return recusar(jogador, remoto, "distancia")
		end

		-- 6. Permissão
		if regras.permissao and not regras.permissao(jogador, perfil, limpos) then
			return recusar(jogador, remoto, "permissao")
		end

		return true, limpos, nil
	end

	return self
end

return Validate
