--!strict
-- AjusteService: remoto de teste da Fatia 1 (`Ajuste`, ARCHITECTURE §6.3) passando pelo Validate.
-- O cliente pede "mude o ajuste X para Y"; o servidor confere tudo, grava no perfil e devolve a config atual.

local Validate = require("../Core/Validate")
local Types = require("../../shared/Types")

-- Ids das chaves (o cliente manda o número; o Validate confere se existe).
export type Chave = { campo: string, tipo: "booleano" | "inteiro", min: number?, max: number? }

local CHAVES: { [number]: Chave } = {
	[1] = { campo = "tremorTela", tipo = "booleano" },
	[2] = { campo = "volume", tipo = "inteiro", min = 0, max = 100 },
	[3] = { campo = "efeitosBaixos", tipo = "booleano" },
}

local AjusteService = {}

AjusteService.CHAVES = CHAVES

-- Passo 2 do Validate: { Chave: u8, Valor: f64 } → { chave, valor } limpos ou nil.
function AjusteService.conferirTipos(dados: any): { chave: Chave, valor: number | boolean }?
	if type(dados) ~= "table" then
		return nil
	end
	local id = dados.Chave
	local valor = dados.Valor
	if not Validate.enumId(id, CHAVES) then
		return nil
	end
	if not Validate.numeroFinito(valor) then
		return nil -- NaN e ±infinito
	end
	local chave = CHAVES[id]
	if chave.tipo == "booleano" then
		if valor ~= 0 and valor ~= 1 then
			return nil
		end
		return { chave = chave, valor = valor == 1 }
	end
	if not Validate.inteiro(valor, chave.min or 0, chave.max or 0) then
		return nil
	end
	return { chave = chave, valor = valor }
end

AjusteService.REGRAS = {
	remoto = "Ajuste",
	tipos = AjusteService.conferirTipos,
	-- Ajuste não precisa de personagem, distância nem permissão extra.
} :: Validate.Regras

-- Passo 7: aplica no perfil (só chamado depois do Validate). Idempotente.
function AjusteService.aplicar(perfil: Types.Perfil, limpos: { chave: Chave, valor: number | boolean })
	(perfil.config :: any)[limpos.chave.campo] = limpos.valor
end

-- Formato que vai para o cliente (evento ConfigAtual).
function AjusteService.paraCliente(
	perfil: Types.Perfil
): { TremorTela: boolean, Volume: number, EfeitosBaixos: boolean }
	local c = perfil.config
	return {
		TremorTela = c.tremorTela,
		Volume = math.clamp(math.floor(c.volume), 0, 100),
		EfeitosBaixos = c.efeitosBaixos,
	}
end

return AjusteService
