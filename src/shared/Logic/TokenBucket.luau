--!strict
-- Balde de fichas (token bucket) usado pelo RateLimiter (ARCHITECTURE §6.1 passo 1).
-- Lógica pura: recebe a hora de fora (testável no Lune).

export type Balde = {
	fichas: number,
	ultimo: number,
}

local TokenBucket = {}

-- Cria um balde cheio.
function TokenBucket.novo(capacidade: number, agora: number): Balde
	return { fichas = capacidade, ultimo = agora }
end

-- Repõe fichas pelo tempo passado (taxa por segundo) sem passar da capacidade,
-- e tenta gastar 1 ficha. Devolve true se havia ficha.
function TokenBucket.gastar(balde: Balde, taxa: number, capacidade: number, agora: number): boolean
	local passado = agora - balde.ultimo
	if passado > 0 then
		balde.fichas = math.min(capacidade, balde.fichas + passado * taxa)
	end
	-- Relógio que volta (não deveria no servidor) não gera fichas.
	balde.ultimo = math.max(balde.ultimo, agora)

	if balde.fichas >= 1 then
		balde.fichas -= 1
		return true
	end
	return false
end

return TokenBucket
