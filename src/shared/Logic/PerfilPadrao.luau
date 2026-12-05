--!strict
-- Modelo do perfil v1 (ARCHITECTURE §5.2): é o "template" do ProfileStore
-- (perfil novo nasce assim; Reconcile() preenche campos que faltarem em perfis antigos).
-- Valores iniciais de jogo marcados [SUPOSIÇÃO] devem ir para a Balance na Fatia 2.

local Types = require("../Types")
local Migrations = require("./Migrations")

local PerfilPadrao = {}

function PerfilPadrao.novo(): Types.Perfil
	return {
		versao = Migrations.VERSAO_ATUAL,
		criadoEm = 0, -- gravado pelo DataService no primeiro carregamento
		ultimoSalvo = 0,

		dinheiro = 0,
		cofre = 0,
		totalGanho = 0,

		picareta = { nivel = 1, estrelas = 0 },
		broca = { nivel = 0, estrelas = 0 },

		bioma = 1,
		antiSeca = 0,
		janelaImpossiveis = 0,
		blocosSalvos = 0,

		passoIlha = 0,
		expansaoA = false,
		expansaoB = false,
		biomasVistos = { 1 },
		blocoRecorde = nil,

		-- [SUPOSIÇÃO] começa com 0: o Extrator 1 é comprado por $30 (ECONOMY §6.4).
		extratores = { quantidade = 0, nivelDano = 1 },
		fila = { t = {}, esquerda = {}, direita = {} },
		deposito = {},
		emExtracao = {},

		tutorial = { roteiroFeito = {}, dicasVistas = {}, concluidoEm = 0 },

		indice = {},
		recordesPeso = {},

		rebirths = 0,
		multiplicador = 1,

		curtidasRecebidas = 0,
		curtidasDadasHoje = { dia = 0, lista = {} },

		recibos = {},

		-- [SUPOSIÇÃO] padrões dos ajustes (S21 ainda não aprofundado)
		config = { tremorTela = true, volume = 80, efeitosBaixos = false },

		funil = {},
	}
end

return PerfilPadrao
