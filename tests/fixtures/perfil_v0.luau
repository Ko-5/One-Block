--!strict
-- Perfil "v0" de exemplo (formato antigo de protótipo, sem campo `versao`). Usado nos testes de migração.
return function(): { [string]: any }
	return {
		dinheiro = 1250.4,
		ajustes = { volume = 35, tremor = false },
	}
end
