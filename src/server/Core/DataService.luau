--!strict
-- DataService (ARCHITECTURE §5.4): abre e fecha o perfil de cada jogador no ProfileStore.
-- Ciclo: StartSessionAsync (Cancel = saiu) → nil? expulsa → AddUserId → migrações → Reconcile
--        → carimbo em todo OnSave → OnSessionEnd expulsa → saída: EndSession.
-- Desligamento do servidor: o próprio ProfileStore salva tudo no BindToClose (conferido no
-- código-fonte da versão 1.0.3 instalada), então não registramos outro.
-- No Studio sem acesso à API, o ProfileStore usa sozinho uma loja falsa na memória (também conferido).

local Players = game:GetService("Players")

local ProfileStore = require("../../../ServerPackages/ProfileStore")
local Migrations = require("../../shared/Logic/Migrations")
local PerfilPadrao = require("../../shared/Logic/PerfilPadrao")
local Types = require("../../shared/Types")

type Perfil = Types.Perfil

local NOME_LOJA = "PlayerData_v1"
local MSG_NAO_CARREGOU = "Não conseguimos carregar seus dados. Entre de novo."
local MSG_OUTRA_SESSAO = "Sua conta entrou em outro servidor."

local DataService = {}

local loja = ProfileStore.New(NOME_LOJA, PerfilPadrao.novo())
-- O tipo exportado não atravessa o arquivo-link do Wally; deduzimos pelo retorno (não executa nada).
type Profile = typeof(assert(loja:StartSessionAsync("", {})))
local perfis: { [Player]: Profile } = {}
local aoCarregar: { (jogador: Player, perfil: Perfil) -> () } = {}
local aoSalvar: { (jogador: Player, perfil: Perfil) -> () } = {}
local aoSair: { (jogador: Player) -> () } = {}

local function chamarTodos(lista: { (...any) -> () }, ...: any)
	for _, fn in lista do
		local ok, erro = pcall(fn :: any, ...)
		if not ok then
			warn(`[DataService] erro num ouvinte: {erro}`)
		end
	end
end

-- Perfil carregado do jogador (nil = ainda carregando ou já saiu). O Validate usa isto no passo "estado".
function DataService.ObterPerfil(jogador: Player): Perfil?
	local profile = perfis[jogador]
	if profile ~= nil and profile:IsActive() then
		return profile.Data
	end
	return nil
end

-- Ouvintes (registrar antes de DataService.Iniciar()).
function DataService.AoCarregar(fn: (jogador: Player, perfil: Perfil) -> ())
	table.insert(aoCarregar, fn)
end
function DataService.AoSalvar(fn: (jogador: Player, perfil: Perfil) -> ())
	table.insert(aoSalvar, fn)
end
function DataService.AoSair(fn: (jogador: Player) -> ())
	table.insert(aoSair, fn)
end

local function carregar(jogador: Player)
	local profile = loja:StartSessionAsync(
		`Player_{jogador.UserId}`,
		{
			Cancel = function()
				return jogador.Parent ~= Players
			end,
		} :: any
	)

	if profile == nil then
		-- Raro (a doc sugere expulsar) ou o jogador saiu durante o carregamento.
		if jogador.Parent == Players then
			jogador:Kick(MSG_NAO_CARREGOU)
		end
		return
	end

	profile:AddUserId(jogador.UserId) -- GDPR

	-- Migrações ANTES do Reconcile (CONFIG §9).
	local resultado = Migrations.migrar(profile.Data :: any)
	if not resultado.ok then
		-- Perfil de versão mais nova que este servidor: não toca nos dados.
		warn(`[DataService] perfil v{resultado.de} mais novo que o servidor (v{Migrations.VERSAO_ATUAL})`)
		profile:EndSession()
		if jogador.Parent == Players then
			jogador:Kick(MSG_NAO_CARREGOU)
		end
		return
	end
	if resultado.de ~= resultado.para then
		print(`[DataService] {jogador.Name}: perfil migrado de v{resultado.de} para v{resultado.para}`)
	end
	profile:Reconcile()

	local dados = profile.Data
	local agora = os.time()
	if dados.criadoEm == 0 then
		dados.criadoEm = agora
	end

	-- Carimbo de hora em TODO salvamento (não só na saída) para a renda offline (§6.6).
	profile.OnSave:Connect(function()
		dados.ultimoSalvo = os.time()
		chamarTodos(aoSalvar :: any, jogador, dados)
	end)

	-- Outro servidor pegou a sessão: expulsa daqui.
	profile.OnSessionEnd:Connect(function()
		perfis[jogador] = nil
		if jogador.Parent == Players then
			jogador:Kick(MSG_OUTRA_SESSAO)
		end
	end)

	if jogador.Parent ~= Players then
		-- Saiu enquanto carregava.
		profile:EndSession()
		return
	end

	perfis[jogador] = profile
	chamarTodos(aoCarregar :: any, jogador, dados)
end

local function sair(jogador: Player)
	chamarTodos(aoSair :: any, jogador)
	local profile = perfis[jogador]
	perfis[jogador] = nil
	if profile ~= nil then
		profile:EndSession()
	end
end

function DataService.Iniciar()
	Players.PlayerAdded:Connect(carregar)
	Players.PlayerRemoving:Connect(sair)
	for _, jogador in Players:GetPlayers() do
		task.spawn(carregar, jogador)
	end
end

return DataService
