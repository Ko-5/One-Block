--!strict
-- Tabela de limites de taxa por remoto (ARCHITECTURE §6.3, aprovada como ponto de partida).
-- taxa = fichas por segundo; max = tamanho do balde. [SUPOSIÇÃO: ajustar no playtest]
-- Remotos que dividem o mesmo balde usam o mesmo `balde`.

export type Limite = { balde: string, taxa: number, max: number }

local COMPRAS: Limite = { balde = "Compras", taxa = 3, max = 6 }
local SEGURAR: Limite = { balde = "Segurar", taxa = 4, max = 8 }

local Limites: { [string]: Limite } = {
	SegurarInicio = SEGURAR,
	SegurarFim = SEGURAR,
	UsarBlocoSalvo = { balde = "UsarBlocoSalvo", taxa = 1, max = 2 },
	ComprarFerramenta = COMPRAS,
	ComprarEstrela = COMPRAS,
	ComprarExtrator = COMPRAS,
	ConstruirIlha = COMPRAS,
	ComprarExpansao = COMPRAS,
	RecolherCofre = { balde = "RecolherCofre", taxa = 0.5, max = 1 },
	Curtir = { balde = "Curtir", taxa = 1 / 3, max = 1 },
	DicaVista = { balde = "DicaVista", taxa = 2, max = 4 },
	Ajuste = { balde = "Ajuste", taxa = 2, max = 4 },
	IrPara = { balde = "IrPara", taxa = 0.5, max = 1 },
}

-- Suspeita (ARCHITECTURE §6.1): cada pedido descartado soma 1; a suspeita cai sozinha com o tempo.
-- [SUPOSIÇÃO] Com spam de 50/s: avisa em ~1 s e expulsa (sem banir) só se continuar por ~3 s.
local Suspeita = {
	QUEDA_POR_SEGUNDO = 2,
	AVISAR_EM = 25, -- registra `suspicious_rate` (1 vez por ciclo)
	EXPULSAR_EM = 150, -- expulsão suave com mensagem neutra
}

return {
	porRemoto = Limites,
	suspeita = Suspeita,
}
