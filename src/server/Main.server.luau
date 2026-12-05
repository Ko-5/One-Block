--!strict
-- Ponto de entrada do servidor: monta a base técnica da Fatia 1 e liga os remotos.
-- Ordem: Telemetry → RateLimiter → DataService → Validate → Currency → PolicyGate → Scheduler → remotos.

local AnalyticsService = game:GetService("AnalyticsService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Currency = require("./Core/Currency")
local DataService = require("./Core/DataService")
local PolicyGate = require("./Core/PolicyGate")
local RateLimiter = require("./Core/RateLimiter")
local Scheduler = require("./Core/Scheduler")
local Telemetry = require("./Core/Telemetry")
local Validate = require("./Core/Validate")
local AjusteService = require("./Services/AjusteService")
local Net = require("../shared/Net/Server")

local NO_STUDIO = RunService:IsStudio()
local MSG_EXPULSO = "Você foi desconectado. Entre de novo."

---------------------------------------------------------------------------
-- Telemetry (no Studio: só imprime)
---------------------------------------------------------------------------
local function protegido(nome: string, fn: () -> ())
	local ok, erro = pcall(fn :: any)
	if not ok then
		warn(`[Telemetry] falha ao enviar {nome}: {erro}`)
	end
end

local telemetria = Telemetry.nova({
	depuracao = NO_STUDIO,
	imprimir = print,
	agora = os.time,
	quantosJogadores = function()
		return #Players:GetPlayers()
	end,
	enviador = {
		economia = function(jogador, fluxo, moeda, valor, saldo, transacao, sku, campos)
			protegido("economia", function()
				AnalyticsService:LogEconomyEvent(
					jogador,
					if fluxo == "Source"
						then Enum.AnalyticsEconomyFlowType.Source
						else Enum.AnalyticsEconomyFlowType.Sink,
					moeda,
					valor,
					saldo,
					transacao,
					sku,
					campos
				)
			end)
		end,
		custom = function(jogador, nome, valor, campos)
			protegido(nome, function()
				AnalyticsService:LogCustomEvent(jogador, nome, valor, campos)
			end)
		end,
		funilOnboarding = function(jogador, passo, nomePasso, campos)
			protegido("onboarding", function()
				AnalyticsService:LogOnboardingFunnelStepEvent(jogador, passo, nomePasso, campos)
			end)
		end,
		funil = function(jogador, funil, sessao, passo, nomePasso, campos)
			protegido("funil", function()
				AnalyticsService:LogFunnelStepEvent(jogador, funil, sessao :: any, passo, nomePasso, campos)
			end)
		end,
		progressao = function(jogador, caminho, status, nivel, nomeNivel, campos)
			protegido("progressao", function()
				AnalyticsService:LogProgressionEvent(
					jogador,
					caminho,
					if status == "Start"
						then Enum.AnalyticsProgressionType.Start
						elseif status == "Complete" then Enum.AnalyticsProgressionType.Complete
						else Enum.AnalyticsProgressionType.Fail,
					nivel,
					nomeNivel,
					campos
				)
			end)
		end,
	},
})

---------------------------------------------------------------------------
-- RateLimiter (suspeita → aviso e expulsão suave, sem banimento)
---------------------------------------------------------------------------
local rateLimiter = RateLimiter.novo({
	agora = os.clock,
	aoAvisar = function(jogador, remoto, suspeita)
		warn(`[Suspeita] {jogador.Name} estourou o limite de "{remoto}" (suspeita {math.floor(suspeita)})`)
		telemetria:Evento(jogador, "suspicious_rate", math.floor(suspeita))
	end,
	aoExpulsar = function(jogador, remoto, suspeita)
		warn(`[Suspeita] {jogador.Name} desconectado por spam em "{remoto}" (suspeita {math.floor(suspeita)})`)
		jogador:Kick(MSG_EXPULSO)
	end,
})

---------------------------------------------------------------------------
-- Validate
---------------------------------------------------------------------------
local validador = Validate.novo({
	rateLimiter = rateLimiter,
	obterPerfil = DataService.ObterPerfil,
	personagemVivo = function(jogador: Player): boolean
		local personagem = jogador.Character
		local humanoide = personagem and personagem:FindFirstChildOfClass("Humanoid")
		return humanoide ~= nil and humanoide.Health > 0
	end,
	aoRecusar = function(jogador, remoto, motivo)
		-- Estouro de taxa já aparece como suspeita; o resto só é impresso no Studio.
		if NO_STUDIO and motivo ~= "taxa" then
			print(`[Validate] recusado: {jogador.Name} {remoto} ({motivo})`)
		end
	end,
})

---------------------------------------------------------------------------
-- Currency (função única de dinheiro)
---------------------------------------------------------------------------
local moeda = Currency.nova({
	obterPerfil = DataService.ObterPerfil,
	telemetria = telemetria,
})

---------------------------------------------------------------------------
-- PolicyGate (falha = proibido)
---------------------------------------------------------------------------
local portao = PolicyGate.novo({
	consultar = function(jogador)
		-- Teste no Studio: atributo "Teste_FalharPolicy" no ServerStorage simula a falha da consulta.
		if NO_STUDIO and ServerStorage:GetAttribute("Teste_FalharPolicy") == true then
			error("falha simulada (Teste_FalharPolicy)")
		end
		return PolicyService:GetPolicyInfoForPlayerAsync(jogador)
	end,
	aoFalhar = function(jogador, erro)
		warn(`[PolicyGate] consulta falhou para {jogador.Name}; tratando como proibido ({erro})`)
	end,
})

---------------------------------------------------------------------------
-- Ciclo do jogador
---------------------------------------------------------------------------
DataService.AoCarregar(function(jogador, perfil)
	Net.ConfigAtual.Fire(jogador, AjusteService.paraCliente(perfil))
	if NO_STUDIO then
		print(
			`[DataService] {jogador.Name}: perfil v{perfil.versao} carregado (dinheiro={perfil.dinheiro}, volume={perfil.config.volume})`
		)
	end
end)

DataService.AoSair(function(jogador)
	telemetria:RemoverJogador(jogador)
	moeda:RemoverJogador(jogador)
	rateLimiter:Remover(jogador)
	portao:RemoverJogador(jogador)
end)

Players.PlayerAdded:Connect(function(jogador)
	portao:Carregar(jogador)
end)
for _, jogador in Players:GetPlayers() do
	task.spawn(function()
		portao:Carregar(jogador)
	end)
end

DataService.Iniciar()

---------------------------------------------------------------------------
-- Scheduler: um laço só
---------------------------------------------------------------------------
local agendador = Scheduler.novo(function(nome, erro)
	warn(`[Scheduler] tarefa "{nome}" falhou: {erro}`)
end)
agendador:Registrar("1/60Hz", "Telemetry.Descarregar", function()
	telemetria:Descarregar()
end)
RunService.Heartbeat:Connect(function(dt)
	agendador:Avancar(dt)
end)

---------------------------------------------------------------------------
-- Remotos (todos passam pelo Validate)
---------------------------------------------------------------------------
Net.Ajuste.On(function(jogador, dados)
	local ok, limpos = validador:Conferir(jogador, AjusteService.REGRAS, dados)
	if not ok then
		return
	end
	local perfil = DataService.ObterPerfil(jogador)
	if perfil == nil then
		return
	end
	AjusteService.aplicar(perfil, limpos :: any)
	Net.ConfigAtual.Fire(jogador, AjusteService.paraCliente(perfil))
end)

---------------------------------------------------------------------------
-- Só no Studio: ganchos de teste (BindableFunction no ServerStorage; o cliente não alcança)
---------------------------------------------------------------------------
if NO_STUDIO then
	local gancho = Instance.new("BindableFunction")
	gancho.Name = "DevTeste"
	gancho.OnInvoke = function(comando: string, nomeJogador: string, valor: any): any
		local jogador = Players:FindFirstChild(nomeJogador) :: Player?
		if jogador == nil then
			return "jogador não encontrado"
		end
		if comando == "adicionar" then
			return moeda:Adicionar(jogador, valor, "Gameplay", "teste", true)
		elseif comando == "remover" then
			return moeda:Remover(jogador, valor, "Gameplay", "teste")
		elseif comando == "saldo" then
			return moeda:Saldo(jogador)
		elseif comando == "politica" then
			return portao:Carregar(jogador)
		elseif comando == "descarregar" then
			telemetria:Descarregar()
			return true
		elseif comando == "suspeita" then
			return rateLimiter:Suspeita(jogador)
		elseif comando == "perfil" then
			return DataService.ObterPerfil(jogador)
		end
		return "comando desconhecido"
	end
	gancho.Parent = ServerStorage
end
