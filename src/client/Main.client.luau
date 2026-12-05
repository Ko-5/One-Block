--!strict
-- Ponto de entrada do cliente (Fatia 1: sem gameplay nem UI).
-- Só escuta a configuração que o servidor manda. O cliente nunca decide nada que dê dinheiro ou sorte.

local RunService = game:GetService("RunService")

local Net = require("../shared/Net/Client")

local configAtual: Net.Config? = nil

Net.ConfigAtual.On(function(config)
	configAtual = config
	if RunService:IsStudio() then
		print(
			`[Cliente] config: tremor={config.TremorTela} volume={config.Volume} efeitosBaixos={config.EfeitosBaixos}`
		)
	end
end)

-- Usado por controladores futuros (S21).
local function _obterConfig(): Net.Config?
	return configAtual
end
