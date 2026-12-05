--!strict
-- Scheduler: UM laço só (Heartbeat) com passos fixos de 10 Hz, 1 Hz e 1/60 Hz (ARCHITECTURE §4.2, §9.3).
-- Nada de laço por jogador nem por extrator. O Heartbeat é ligado pelo Main; aqui é só a conta (testável no Lune).

export type Passo = "10Hz" | "1Hz" | "1/60Hz"

local PERIODOS: { [Passo]: number } = {
	["10Hz"] = 0.1,
	["1Hz"] = 1,
	["1/60Hz"] = 60,
}

-- Evita "espiral": se o servidor travar, roda no máximo isso de passos atrasados de uma vez.
local MAX_PASSOS_POR_QUADRO = 5

export type Agendador = {
	Registrar: (self: Agendador, passo: Passo, nome: string, fn: (dt: number) -> ()) -> (),
	Avancar: (self: Agendador, dt: number) -> (),
}

type Grupo = {
	periodo: number,
	acumulado: number,
	tarefas: { { nome: string, fn: (dt: number) -> () } },
}

local Scheduler = {}

function Scheduler.novo(aoErro: ((nome: string, erro: string) -> ())?): Agendador
	local self = {} :: Agendador
	local grupos: { Grupo } = {}
	local porPasso: { [Passo]: Grupo } = {}

	for _, passo: Passo in { "10Hz" :: Passo, "1Hz", "1/60Hz" } do
		local g: Grupo = { periodo = PERIODOS[passo], acumulado = 0, tarefas = {} }
		porPasso[passo] = g
		table.insert(grupos, g)
	end

	function self.Registrar(_: Agendador, passo: Passo, nome: string, fn: (dt: number) -> ())
		table.insert(porPasso[passo].tarefas, { nome = nome, fn = fn })
	end

	-- Chamado a cada quadro com o tempo do quadro.
	function self.Avancar(_: Agendador, dt: number)
		for _, g in grupos do
			g.acumulado += dt
			local passos = 0
			while g.acumulado >= g.periodo and passos < MAX_PASSOS_POR_QUADRO do
				g.acumulado -= g.periodo
				passos += 1
				for _, t in g.tarefas do
					-- Uma tarefa com erro não derruba as outras.
					local ok, erro = pcall(t.fn :: any, g.periodo)
					if not ok and aoErro then
						aoErro(t.nome, tostring(erro))
					end
				end
			end
			if g.acumulado >= g.periodo then
				g.acumulado = 0
			end
		end
	end

	return self
end

return Scheduler
