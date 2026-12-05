--!strict
-- Migrações do perfil (ARCHITECTURE §5.5, CONFIG §9).
-- Rodam ANTES do Reconcile(). Cada passo é uma função pura que muda o perfil no lugar.
-- Regra: migração nunca apaga dinheiro nem compra.

local Migrations = {}

Migrations.VERSAO_ATUAL = 1

type Dados = { [string]: any }

-- Lista de passos: PASSOS[n] leva o perfil da versão n-1 para a versão n.
local PASSOS: { (Dados) -> () } = {}

-- v0 -> v1
-- "v0" = perfil de teste sem o campo `versao` (formato antigo de protótipo):
--   { dinheiro = número (podia ter fração), ajustes = { volume = 0–100, tremor = bool } }
-- O v1 é o modelo do ARCHITECTURE §5.2. Campos que faltarem são preenchidos pelo Reconcile.
PASSOS[1] = function(dados: Dados)
	-- Dinheiro: vira inteiro arredondando PARA CIMA (nunca perde nada).
	local dinheiro = dados.dinheiro
	if type(dinheiro) == "number" and dinheiro == dinheiro and dinheiro > 0 and dinheiro < math.huge then
		dados.dinheiro = math.ceil(dinheiro)
	else
		dados.dinheiro = 0
	end

	-- Ajustes antigos viram `config`.
	local ajustes = dados.ajustes
	if type(ajustes) == "table" then
		local config: Dados = {}
		if type(ajustes.volume) == "number" and ajustes.volume == ajustes.volume then
			config.volume = math.clamp(math.floor(ajustes.volume), 0, 100)
		end
		if type(ajustes.tremor) == "boolean" then
			config.tremorTela = ajustes.tremor
		end
		dados.config = config
	end
	dados.ajustes = nil
end

export type Resultado = {
	ok: boolean,
	de: number,
	para: number,
	motivo: string?,
}

-- Lê a versão salva. Sem campo `versao` = v0.
function Migrations.versaoDe(dados: Dados): number
	local v = dados.versao
	if type(v) == "number" and v == math.floor(v) and v >= 0 then
		return v
	end
	return 0
end

-- Migra no lugar até VERSAO_ATUAL.
-- Perfil de uma versão MAIS NOVA que este servidor (servidor antigo ainda no ar) não é tocado:
-- devolve ok = false para o DataService recusar a sessão sem estragar os dados.
function Migrations.migrar(dados: Dados): Resultado
	local de = Migrations.versaoDe(dados)
	if de > Migrations.VERSAO_ATUAL then
		return { ok = false, de = de, para = de, motivo = "versao_mais_nova" }
	end

	for versao = de + 1, Migrations.VERSAO_ATUAL do
		PASSOS[versao](dados)
		dados.versao = versao
	end

	return { ok = true, de = de, para = Migrations.VERSAO_ATUAL }
end

return Migrations
