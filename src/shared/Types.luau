--!strict
-- Tipos do perfil salvo e dos dados compartilhados (ARCHITECTURE §5.2).
-- Nomes dos campos = [SUPOSIÇÃO] do ARCHITECTURE; tipos fechados aqui.

-- "Receita" de um bloco: só números pequenos; valor/vida/tempo são recalculados da Balance.
export type Receita = {
	tipoId: number,
	tamanho: number, -- 1–5
	pesoMil: number, -- 700–1300 (0,7×–1,3×)
	material: number, -- 0–4 (+ evento)
	chefao: number, -- 0/1
	origem: number, -- 1 = ilha, 2 = broca offline, 3 = caverna
}

export type Ferramenta = {
	nivel: number,
	estrelas: number,
}

export type Config = {
	tremorTela: boolean,
	volume: number, -- 0–100
	efeitosBaixos: boolean,
}

export type EmExtracao = {
	receita: Receita,
	valorQueFalta: number,
}

-- Perfil v1. Campos marcados [reservado] ainda não têm sistema (S06, S10, S14...).
export type Perfil = {
	-- Controle
	versao: number,
	criadoEm: number,
	ultimoSalvo: number,

	-- Carteira (inteiros, sem centavos)
	dinheiro: number,
	cofre: number,
	totalGanho: number,

	-- Ferramentas
	picareta: Ferramenta,
	broca: Ferramenta, -- nivel 0 = sem broca

	-- Bloco
	bioma: number, -- 1–5
	antiSeca: number,
	janelaImpossiveis: number,
	blocosSalvos: number,

	-- Ilha
	passoIlha: number, -- 0–5
	expansaoA: boolean,
	expansaoB: boolean,
	biomasVistos: { number },
	blocoRecorde: Receita?,

	-- Extratores
	extratores: { quantidade: number, nivelDano: number },
	fila: { t: { Receita }, esquerda: { Receita }, direita: { Receita } },
	deposito: { Receita },
	emExtracao: { EmExtracao },

	-- Tutorial
	tutorial: { roteiroFeito: { number }, dicasVistas: { number }, concluidoEm: number },

	-- Coleção [reservado S10]
	indice: { [string]: number },
	recordesPeso: { [string]: number },

	-- Rebirth [reservado S06]
	rebirths: number,
	multiplicador: number,

	-- Social [reservado S14]
	curtidasRecebidas: number,
	curtidasDadasHoje: { dia: number, lista: { number } },

	-- Compras (últimos 100 PurchaseId concedidos)
	recibos: { string },

	-- Ajustes (S21)
	config: Config,

	-- Telemetria: passos do funil já enviados
	funil: { number },
}

return {}
