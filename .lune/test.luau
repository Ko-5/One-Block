--!strict
-- Roda todos os testes de lógica pura: `lune run test`
-- Procura tests/*.spec.luau, carrega cada um e mostra o resultado.

local fs = require("@lune/fs")
local process = require("@lune/process")

local Teste = require("../tests/_lib/Teste")

local arquivos = {}
for _, nome in fs.readDir("tests") do
	if string.match(nome, "%.spec%.luau$") then
		table.insert(arquivos, nome)
	end
end
table.sort(arquivos)

for _, nome in arquivos do
	local caminho = "../tests/" .. string.gsub(nome, "%.luau$", "")
	require(caminho)
end

local passaram, falharam = Teste.rodar()
print(`\n{passaram} passaram, {falharam} falharam ({#arquivos} arquivos)`)
process.exit(if falharam > 0 then 1 else 0)
