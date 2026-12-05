# ECONOMY — "One block" (nome provisório)

**Versão:** v0.2 — APROVADA em 05/12
**Histórico:**
- v0.2 (05/12): Guilherme aprovou as 12 propostas da §15 ("todos sim"). Valem: broca offline **25 %**, degraus de dano +1/+4/+20/+140/+1.000, picaretas ×2,4–2,8 do Cristal em diante, tabela de preços da §6, Picareta 2 em ~1 min, rebirth (P13, $100 mi × 2^r, +0,5×), sem moeda de rebirth, Fichas de evento, passe ×2 sem placar de dinheiro, sem pacotes de dinheiro, missões e presente proporcionais à renda, minério da caverna = Raro da etapa. Muda S05 (v0.6), S01-S02 (v0.8) e ARCHITECTURE (v0.3).
- v0.1 (05/12): primeira versão do Portão 2. Junta os números já aprovados (GDD v0.7, S01-S02 v0.7, S05 v0.5, S04 v0.4, ARCHITECTURE v0.2) e o S08 v0.1 (PROPOSTA), fecha **todos os preços** com uma **simulação bloco a bloco** (pasta `docs/economy/sim/`) e propõe o que ainda não existe: rebirth (S06), Robux (S15), moeda de evento (S13), missões e presentes (S09/S12). Doze perguntas na §15.

> **Como ler.** Tudo o que não veio de um documento aprovado está marcado **[SUPOSIÇÃO]**. Os preços abaixo **não são chutes soltos**: saem da simulação, calibrada para bater as metas de ritmo aprovadas no S02 §4.6 e no S05 §5. Se você mudar uma meta, a simulação recalcula os preços.
> Nenhum código de jogo. Os scripts da simulação são Python só para esta proposta; no repositório eles viram testes em Lune (CONFIG §1 e §9).

---

## 1. Resumo em 5 linhas

1. **Uma moeda de jogo só: Dinheiro ($).** Robux compra conveniência, itens fixos e cosméticos. Moeda de evento ("Fichas") só existe durante eventos e expira.
2. **A renda vem de quebrar** (10 % na hora + 100 % no extrator). Na simulação, **90 % de todo o dinheiro sai dos extratores**, 9 % na hora e menos de 1 % de venda rápida.
3. **O dinheiro vai embora em 6 escadas:** picaretas (26 %), dano dos extratores (22 %), estrelas da broca (21 %), estrelas da picareta (16 %), brocas (13 %) e extratores + terra (3 %). Depois, o **rebirth** zera o que sobrou.
4. **Ritmo simulado** (jogador grátis, ativo, 20 % do tempo parado): Doce em **15 min**, Cristal em **1 h 28**, Lava em **5 h**, Espaço em **12 h 54**, Picareta 15 em **20 h 38**. Primeiro rebirth em **~15 h** de jogo ativo.
5. **Fontes − Sumidouros ≈ 0** em todas as faixas até 12 h (o jogador gasta 85–99 % do que ganha). Depois de Espaço sobra dinheiro de propósito: é o que paga o rebirth.

---

## 2. O que as referências ensinam (sem copiar)

| Referência | Como fazem | O que adotamos | O que evitamos |
|---|---|---|---|
| **Roblox — "Balance virtual economies"** (documentação oficial) | Mapear fontes e sumidouros, calcular o **valor esperado** de cada ação antes de lançar, planejar sumidouros antes de criar fontes, moeda própria para eventos, Experiments para preço e Configs para ajustar sem reiniciar servidor. | Valor esperado por bloco (§4), simulação antes de codar (§12), "Fichas" separadas para evento (§3), Configs para os números (§13). | — |
| **Roblox — Economy events** (`LogEconomyEvent`) | Fonte/sumidouro por moeda, saldo depois da transação, SKU por item, até **5 moedas** no painel. A regra da página: fontes − sumidouros perto de zero; se o saldo médio sobe, faltam sumidouros. | Uma função única de moeda que registra tudo (§13); meta de saldo médio estável por faixa. | — |
| **Steal a Brainrot** | Passes **2× Dinheiro (299 R$)** e VIP (375 R$); offline paga metade do ritmo ativo. | Faixa de preço dos passes como referência (§11). | Itens fortes só por Robux; crítica de pay-to-win. |
| **Race for Eggs** | Rebirth zera o dinheiro e dá multiplicador permanente que dobra no começo (2×, 4×, 8×... até 512×). | Rebirth zera dinheiro e dá multiplicador permanente. | Multiplicador que dobra: explode os números e obriga custos absurdos depois. Aqui o ganho é **linear** (+0,5× por rebirth). |
| **Chicken Farm** | Rebirth 1 custa 5 M e dá 2×; o 2º já custa 150 B; dá para comprar o rebirth com Robux. Reinicia dinheiro, ovos, galinhas e o nível de processamento. | Lista clara do que reinicia e do que fica (§9). | **Rebirth por Robux** (pular a meta longa por dinheiro real). |
| **Break a Lucky Block / Mine a Mountain** (S01-S02) | Poder da picareta dobra por degrau, preço sobe mais que o poder. | Já aprovado no S02; aqui só os preços. | — |
| **Pickaxe Tycoon** (GDD) | Poucos passes baratos, dá para terminar sem pagar. | Catálogo curto (4 passes, 2 consumíveis). | — |

Fontes no fim do documento.

---

## 3. Moedas

| Moeda | Para que serve | Como ganha | Como gasta | Salva? |
|---|---|---|---|---|
| **Dinheiro ($)** | Toda a progressão. | Quebrar blocos, extratores, venda rápida, Cofre offline, missões. | Picaretas, brocas, estrelas, extratores, dano, terra, rebirth. | Sim. **Zera no rebirth.** |
| **Robux (R$)** | Conveniência, itens fixos, cosméticos. | Só comprando na Roblox. | Loja (§11). | — |
| **Fichas de evento** [SUPOSIÇÃO, S13] | Loja do evento. | Blocos de evento e metas do evento. | Cosméticos do evento, Bloco salvo, decoração. **Nunca** compra picareta nem Dinheiro. | Expira no fim do evento (aviso 3 dias antes, sem contador piscando). |

**Sem segunda moeda de rebirth na v1** (pergunta 7). O rebirth dá só multiplicador permanente. Menos uma coisa para a criança entender.

**Como mostrar números grandes** (celular, pt-BR): `$950`, `$12,5 mil`, `$1,7 mi`, `$26 mi`, `$4,2 bi`, `$1,1 tri`. Nunca mais de 4 dígitos visíveis.

---

## 4. Quanto vale cada bloco

### 4.1 Valor base (S01 §3.4.1, aprovado como exemplo: bioma ×8, raridade ×1/2/5/12/40)

| Bioma | Comum | Incomum | Raro | Épico | Lendário |
|---|---|---|---|---|---|
| Prado | $10 | $20 | $50 | $120 | $400 |
| Doce | $80 | $160 | $400 | $960 | $3.200 |
| Cristal | $640 | $1.280 | $3.200 | $7.680 | $25.600 |
| Lava | $5.120 | $10.240 | $25.600 | $61.440 | $204.800 |
| Espaço | $40.960 | $81.920 | $204.800 | $491.520 | $1.638.400 |

Depois multiplicam: tamanho (×0,5 a ×15), peso oculto (×0,7 a ×1,3), material (×2 a ×30) e chefão (×10). Média: tamanho ×1,36, material ×1,06, chefão ×1,04 (S01 §3.7.3).

### 4.2 Valor esperado de um bloco sorteado

`média da raridade = 0,60×1 + 0,20×2 + 0,12×5 + 0,06×12 + 0,02×40 = 3,12` → com tamanho, material e chefão, **~4,7 × o Comum do bioma**.

**Exemplo:** no Cristal, um bloco sorteado vale em média **~$3.000**. Mas logo ao entrar no Cristal você ainda não quebra os Raros e Lendários (estão acima do nível), então o que você **realmente** recebe por segundo é menor. É isso que a simulação mede (§7.2).

---

## 5. Fontes de dinheiro

| Fonte | Regra | Origem | Peso na simulação (até a Picareta 15) |
|---|---|---|---|
| **Na hora** | 10 % do valor ao quebrar (45 % antes do 1º extrator) | S05 §4, S04 §4.1 | 9,3 % |
| **Extração** | 100 % do valor, a "dano" $/s por extrator | S05 §4.1 | 90 % |
| **Venda rápida** | 35 % do bloco mais barato quando a reserva enche | S05 §4.3 | 0,8 % |
| **Cofre offline** | Estoque guardado (sem teto) + broca offline (§8) | S05 §7 | fora da conta acima; ver §8 e §12.4 |
| **Missões** [SUPOSIÇÃO, S09] | Cada missão paga **3 min da sua renda atual** (o servidor mede a renda dos últimos 10 min). ~6 missões por dia. | proposta | não simulado (~+10 % para o casual) |
| **Presente diário** [SUPOSIÇÃO, S12] | Itens (Bloco salvo no dia 3, Turbo no dia 5, cosmético no dia 7) + **2 min de renda** em dinheiro. | proposta | não simulado (pequeno) |
| **Caverna** [SUPOSIÇÃO, S28] | Minério vale como um **Raro do bioma da etapa** (5× o Comum) e entra no fim da esteira, como um bloco. Meta: render por minuto **parecido** com ficar na ilha, nunca muito mais (é escolha, não obrigação). | proposta | não simulado |
| **Bônus de amigo** [SUPOSIÇÃO] | +10 % em todo dinheiro se houver ≥ 1 amigo no servidor (não soma por amigo). | GDD multiplayer 7 | não simulado |

**Regra de ouro das fontes:** nenhuma fonte paga um valor **fixo** grande. Tudo é proporcional ao bioma ou à renda atual, então um presente do dia 1 não quebra o dia 30 e vice-versa.

---

## 6. Sumidouros (todos os preços)

### 6.1 Picaretas (S02: poder ×2 por degrau)

| Picareta | Bioma que abre | Preço | × anterior | Renda típica antes de comprar* | Comprada em (simulação) | Meta aprovada |
|---|---|---|---|---|---|---|
| 1 | Prado | grátis | — | — | 0 s | — |
| 2 | | $90 | — | $3–4/s | 1 min 00 | ≤ 45 s |
| 3 | | $350 | ×3,9 | $9–11/s | 9 min 02 | ~5 min (S02) / depois da ilha completa (S08) |
| 4 | **Doce** | $1.500 | ×4,3 | $17–22/s | 14 min 46 | 12–15 min ✔ |
| 5 | | $7.500 | ×5 | $26–33/s | 29 min | — |
| 6 | | $28.000 | ×3,7 | $62–75/s | 56 min | — |
| 7 | **Cristal** | $90.000 | ×3,2 | $101–128/s | 1 h 28 | ~1 h 30 ✔ |
| 8 | | $220.000 | ×2,4 | $204–256/s | 2 h 30 | — |
| 9 | | $600.000 | ×2,7 | $490–600/s | 3 h 35 | — |
| 10 | **Lava** | $1,7 mi | ×2,8 | $800–1.000/s | 5 h 03 | ~5 h ✔ |
| 11 | | $4 mi | ×2,4 | $1,6–2 mil/s | 7 h 21 | — |
| 12 | | $11 mi | ×2,75 | $3,9–4,7 mil/s | 9 h 34 | — |
| 13 | **Espaço** | $26 mi | ×2,4 | $6,4–8,1 mil/s | 12 h 54 | ~12 h ✔ |
| 14 | | $65 mi | ×2,5 | $15–19 mil/s | 16 h 03 | — |
| 15 | | $220 mi | ×3,4 | $36–46 mil/s | 20 h 38 | ~20 h ✔ |

\* Renda de quebra com a picareta anterior, sem e com 5 estrelas (simulação, 20 % do tempo parado).

**Mudança em relação ao S02:** o S02 chutava "×4 a ×6 por degrau". A simulação mostra que **×4–5 só cabe no Prado e no Doce**; do Cristal em diante o degrau precisa ficar em **×2,4–2,8**, porque a renda também só cresce ~×2,3 por picareta. Com ×5 o Espaço levaria mais de 100 h.

**Exemplo concreto:** você acabou de comprar a Picareta 9 no Cristal e ganha uns $950/s. A Picareta 10 (Lava) custa $1,7 mi: **30 min** só de renda. Na prática você leva ~1 h 30, porque no caminho compra estrelas, broca e dano (todos ajudam a chegar mais rápido no bloco seguinte).

### 6.2 Estrelas (S25, aprovado: estrela k = 4 % × k × próxima ferramenta)

| Estrela | Custo (% da próxima picareta) | Exemplo com Picareta 9 (próxima = $1,7 mi) |
|---|---|---|
| 1 | 4 % | $68 mil |
| 2 | 8 % | $136 mil |
| 3 | 12 % | $204 mil |
| 4 | 16 % | $272 mil |
| 5 | 20 % | $340 mil |
| Total | 60 % | $1,02 mi |

Mesma regra para as estrelas da broca (com o preço da próxima broca).

### 6.3 Brocas (S02: poder = 30 % da picareta do mesmo nível)

Regra de preço: **50 % da picareta do nível seguinte**, nunca menos que 1,5× a broca anterior. A Broca 1 é $400 (S08). Só dá para comprar broca de nível **≤ picareta**.

| Broca | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Preço | $400 | $600 | $900 | $3.800 | $14 mil | $45 mil | $110 mil | $300 mil |
| **Broca** | **9** | **10** | **11** | **12** | **13** | **14** | **15** | |
| Preço | $850 mil | $2 mi | $5,5 mi | $13 mi | $33 mi | $110 mi | $275 mi | |

### 6.4 Extratores e terra (S04, S05)

| Compra | Preço | Simulação | Meta aprovada |
|---|---|---|---|
| Extrator 1 | $30 | 22 s | ~20–25 s ✔ |
| Extrator 2 | $150 | 1 min 40 | 1–2 min ✔ |
| Terreno da frente | $250 | 2 min 18 | ~2–3 min ✔ |
| Ponte | $600 | 4 min 47 | ~3–5 min ✔ |
| Extrator 3 | $700 | 6 min 25 | ~5 min (S04) |
| Extrator 4 → ilha completa | $1.000 | 7 min 27 | ~6–7 min ✔ |
| **Expansão A** | $7.500 | 35 min | 20–40 min ✔ |
| Extrator 5 | $12.000 | 39 min | — |
| Extrator 6 | $30.000 | 1 h 06 | ~1 h ✔ |
| Extrator 7 | $110.000 | 2 h 08 | — |
| Extrator 8 | $300.000 | 3 h 10 | — |
| **Expansão B** | $850.000 | 4 h 38 | 3–5 h ✔ |
| Extrator 9 | $1,7 mi | 5 h 55 | — |
| Extrator 10 | $4,5 mi | 7 h 59 | — |
| Extrator 11 | $11 mi | 10 h 28 | — |
| Extrator 12 | $25 mi | 12 h 08 | ~12 h ✔ |

Os preços até o Extrator 4 são os do S08 (tutorial), sem mudança.

### 6.5 Dano dos extratores (S05: 4 níveis por bioma, degrau cresce por bioma)

| Bioma | Níveis | Degrau | Dano no fim do bioma | Preços dos 4 níveis |
|---|---|---|---|---|
| Prado | 1–4 | +$1/s | $7/s | $150 · $330 · $700 · $1.500 |
| Doce | 5–8 | +$4/s | $23/s | $2.000 · $3.000 · $8.500 · $27.000 |
| Cristal | 9–12 | +$20/s | $103/s | $35 mil · $66 mil · $180 mil · $510 mil |
| Lava | 13–16 | +$140/s | $663/s | $660 mil · $1,2 mi · $3,3 mi · $7,8 mi |
| Espaço | 17–20 | +$1.000/s | $4.663/s | $10 mi · $20 mi · $66 mi · $165 mi |

Um nível só aparece quando a ilha já está naquele bioma. Começa em $3/s.

**Mudança em relação ao S05:** o S05 dava como exemplo degraus de ×8 por bioma (+$1, +$8, +$64...). Com ×8 a ilha ficava com **2 a 3 vezes mais capacidade** do que o jogador consegue quebrar: os extratores passavam metade do tempo parados, e o tremor e o Turbo não serviam para nada. Com os degraus acima, as máquinas ficam **ocupadas 60–95 % do tempo** (alvo do S05: 70–95 %) e a ilha alcança o limite de vez em quando, que é quando "picareta e extrator puxam um ao outro".

### 6.6 Rebirth: ver §9.

---

## 7. Curva de progressão

### 7.1 Por bioma (simulação, mediana de 20 jogadores, tempo **ativo**)

| Bioma | Entra em | Fica | Compras nesse bioma | Renda no fim do bioma |
|---|---|---|---|---|
| Prado | 0 s | 15 min | tutorial inteiro, Picareta 2–3, Brocas 1–3, dano 1–4 | ~$22/s |
| Doce | 15 min | 1 h 13 | Picareta 4–6, Expansão A, Extratores 5–6 | ~$130/s |
| Cristal | 1 h 28 | 3 h 35 | Picareta 7–9, Extratores 7–8, Expansão B | ~$1.000/s |
| Lava | 5 h 03 | 7 h 51 | Picareta 10–12, Extratores 9–11 | ~$8.000/s |
| Espaço | 12 h 54 | até o rebirth | Picareta 13–15, Extrator 12 | ~$78.000/s |

### 7.2 Por que cada bioma dura mais que o anterior

- A renda cresce **×8 por bioma** (valor ×8), mas o preço cresce **×20 a ×25 por bioma**. Resultado: cada bioma dura ~2,5× o anterior. É a curva das metas do S02 (15 min → 1 h 15 → 3 h 30 → 7 h 50).
- **Logo depois de virar de bioma a renda quase não sobe** (×1,6), porque os Raros e Lendários do bioma novo ainda estão acima do nível e uns 20 % dos blocos são perdidos. Ela sobe de verdade nas 2 picaretas seguintes. Isso é intencional: a virada é festa visual, e a recompensa em dinheiro vem logo depois.

---

## 8. Renda offline (S05 §7, S07)

**Já aprovado:** estoque guardado (esteira + depósito) é extraído **por inteiro, sem teto**; a **broca continua quebrando a 50 %** do ritmo dela online; teto de **8 h** para a broca; dinheiro vai para o **Cofre**. Alvo aprovado no S05 §10: **8 h fora devem render 20–40 % de 1 h ativa**.

**O que a simulação mostrou:** com 50 %, as 8 h fora rendem de **10 % a 86 %** de 1 h ativa (depende de quanto a broca está atrás da picareta). Pior: o casual que joga 2 sessões de 20 min por dia sai **duas vezes** (2 × 8 h de broca) e ganha **~4× mais fora do que jogando**.

| Momento | 1 h ativa | 8 h fora, broca a 50 % | 8 h fora, broca a **25 %** |
|---|---|---|---|
| Picareta 3 (Prado) | $73 mil | $44 mil (60 %) | $22 mil (30 %) |
| Picareta 6 (fim do Doce) | $430 mil | $371 mil (86 %) | $186 mil (43 %) |
| Picareta 7 (acabou de entrar no Cristal) | $787 mil | $112 mil (14 %) | $56 mil (7 %) |
| Picareta 9 (fim do Cristal) | $3,4 mi | $2,9 mi (85 %) | $1,4 mi (43 %) |
| Picareta 13 (acabou de entrar no Espaço) | $60 mi | $6,2 mi (10 %) | $3,1 mi (5 %) |
| Picareta 15 | $262 mi | $216 mi (83 %) | $108 mi (41 %) |

(Broca um nível atrás da picareta, com 3 estrelas; +10 % de "na hora" incluído.)

**DECIDIDO (v0.2):** broca offline a **25 %** (pergunta 1). Fica dentro do alvo de 20–40 % na maior parte do jogo, e o casual passa a ganhar **1 a 2×** fora o que ganha jogando, em vez de 4×. O resto continua: estoque sem teto, teto de 8 h por ausência, Cofre, tela de boas-vindas.

**Exemplo (25 %):** você está no fim do Cristal (Picareta 9, Broca 8) e vai dormir. Volta 10 h depois: a broca trabalhou 8 h (teto) e quebrou ~1.400 blocos, quase todos Comuns e blocos de biomas antigos. O Cofre tem **~$1,4 mi** + o que estava na esteira. Isso compra a Broca 9 ($850 mil) e duas estrelas, mas não a Picareta 10 ($1,7 mi): você ainda precisa jogar para virar de bioma.

---

## 9. Rebirth (APROVADO como base do S06 em 05/12; números ajustáveis no playtest)

### 9.1 Regra proposta

| Item | Proposta |
|---|---|
| Quando libera | Ter a **Picareta 13** (chegou no Espaço). |
| Custo | Ter **$100 mi × 2^r** na mão (r = rebirths já feitos): $100 mi, $200 mi, $400 mi, $800 mi, $1,6 bi... O dinheiro inteiro zera (como em Race for Eggs). |
| Ganho | Multiplicador permanente de dinheiro **1 + 0,5 × r**: ×1,5, ×2, ×2,5, ×3... Vale para tudo que paga (na hora, extração, venda rápida, Cofre). |
| Reinicia | Dinheiro, picareta e broca (nível 1, sem estrelas), dano dos extratores, extratores 5–12, Expansões A e B, bioma volta ao Prado (S02 e S04 aprovados). |
| Fica | Ilha no tamanho de fim de tutorial (4 extratores, terreno, ponte), multiplicador, contagem de rebirths, índice (S10), recordes de peso, Blocos salvos, cosméticos, passes. |
| Por Robux | **Não existe** (diferente de Chicken Farm). |

**Por que o multiplicador vale o dinheiro e não o bloco:** se o rebirth aumentasse o valor do bloco, o extrator levaria mais tempo para tirar o mesmo dinheiro e a ilha engasgaria. Multiplicando o pagamento, o rótulo do extrator mostra "$X/s × 2" e tudo anda no mesmo ritmo, só pagando mais.

### 9.2 Simulação dos rebirths (jogador ativo que para de comprar e guarda dinheiro ao chegar na Picareta 13)

| Rebirth | Custo | Multiplicador depois | Tempo ativo da volta |
|---|---|---|---|
| 1º | $100 mi | ×1,5 | 14,7 h (12,9 h até o Espaço + ~1,8 h guardando) |
| 2º | $200 mi | ×2 | 11,2 h |
| 3º | $400 mi | ×2,5 | 10,7 h |
| 4º | $800 mi | ×3 | 12,1 h |
| 5º | $1,6 bi | ×3,5 | 15,8 h |
| 6º | $3,2 bi | ×4 | 23,3 h |
| 7º | $6,4 bi | ×4,5 | 37,7 h |
| 8º | $12,8 bi | ×5 | 63,9 h |

Leitura: as 3 primeiras voltas ficam **mais rápidas** (sensação de ficar forte); da 5ª em diante ficam **mais lentas** de propósito, e o motor longo passa a ser caverna, torneio, índice e eventos. Testei outras 5 combinações (custo ×2,5 ou ×3, ganho +1 por rebirth, exigir Picareta 14/15): três trazem a parede mais cedo (o 5º rebirth já passa de 27–31 h), uma deixa o 1º rebirth longo demais (21 h) e uma (custo $150 mi × 2,2, exigindo Picareta 14 a partir do 4º e 15 a partir do 7º) fica parecida com esta, só mais complicada de explicar.

---

## 10. Como os multiplicadores se combinam

`dinheiro recebido = valor tirado do bloco × rebirth × passe 2× × amigo 1,1 × evento`

- Todos **multiplicam o pagamento**, nunca o valor do bloco nem o poder (ver §9.1).
- **Sorte** (eventos, chuva de sorte, meta do servidor) não é dinheiro: mexe nas chances de raridade e material (S01 §3.4), teto +100 %.
- **Tremor** dobra o **dano** (velocidade de extração), não o total (S05 §6).
- Pior caso v1: rebirth 8 (×5) × passe (×2) × amigo (×1,1) = **×11**. Os números chegam a dezenas de bilhões (o 8º rebirth custa $12,8 bi). Cabe com folga no `number` do Luau (inteiros exatos até 9 × 10^15).

---

## 11. Robux e monetização ética (S15 ainda não detalhado: [SUPOSIÇÃO])

### 11.1 Catálogo proposto

| Item | Tipo | Preço | O que faz | Por que não é pay-to-win |
|---|---|---|---|---|
| **Bloco salvo** ×1 / ×5 / ×15 | Produto (uso único) | **25 / 99 / 249 R$** | Para o relógio do bloco por 15 s (S01 §3.5, aprovado). | Item fixo, também ganho jogando (missões, presente diário, fim do tutorial). Jogo solo. |
| **Turbo de extração** | Produto | **39 R$** | Dano dos extratores ×2 por 15 min (S05). | Muda o ritmo, não o total do bloco. |
| **Quebra automática** | Passe | **199 R$** | Segura o bloco sozinho enquanto você está na ilha. Só tenta blocos **Fácil**; Arriscados continuam sendo escolha sua. | Mesmo poder; é o que o autoclicker faria (S02 §4.4). |
| **Dinheiro ×2** | Passe | **299 R$** | Dobra todo pagamento. | Referência do gênero (Steal a Brainrot, 299 R$). Ver pergunta 9 sobre placares. |
| **Extrator extra** | Passe | **149 R$** | 13º extrator (+2 vagas). | Pequeno (+8 % de capacidade). Ver risco 2. |
| **Noite longa** | Passe | **149 R$** | Teto da broca offline 8 h → 12 h. | Conveniência de quem dorme mais; S05 já previa. |
| Cosméticos (S16) | Passe ou produto | 49–199 R$ | Skins de picareta, rastros, efeito de quebra, decoração da ilha. | Zero efeito em poder. |

### 11.2 O que **não** existe na v1

- Picareta, broca ou extrator **só por Robux**.
- **Pacotes de Dinheiro** por Robux (pergunta 10).
- **Rebirth por Robux**.
- **Qualquer item aleatório pago** (caixas, roletas, ovos). Se um dia entrar, passa pelo `PolicyGate` (`ArePaidRandomItemsRestricted`) antes de aparecer.
- **Trocas** entre jogadores (GDD §8). Se voltarem, cada troca cobra taxa-sumidouro de 10 % e respeita `IsPaidItemTradingAllowed`.

### 11.3 Regras de vitrine (pilar 10)

- Loja Robux **escondida até a ilha completa** (~7 min, S08).
- Botões neutros: "Ver Item", "Ver Preço", "Abrir Loja". Nada de "COMPRE JÁ", "ÚLTIMA CHANCE", desconto falso, contador que reinicia.
- Nenhuma oferta aparece **no meio** de um bloco Arriscado (o momento de maior pressão). O botão "Salvar bloco" só aparece se você **tem** Bloco salvo; sem nenhum, aparece um ícone pequeno "Ver Item" que não pausa nada.
- O valor de cada item fica claro antes da compra ("Dobra todo o dinheiro, para sempre").

### 11.4 Quanto o pagante ganha de vantagem (simulação rápida)

Com **Dinheiro ×2 + Quebra automática** (simulado como ×2 no pagamento e zero tempo parado), o mesmo jogador chega no Espaço em **~5 h 36** em vez de 12 h 54. Ele chega antes, mas não chega **num lugar diferente**: o conteúdo é o mesmo e o grátis alcança tudo.

---

## 12. Simulação

### 12.1 Como funciona

Arquivos em `docs/economy/sim/` (Python 3, sem bibliotecas):

| Arquivo | O que faz |
|---|---|
| `sim.py` | Modelo bloco a bloco com **todas as regras aprovadas**: sorteio por bioma (65/25/10), raridade, tamanho, peso oculto, material, chefão, dano reduzido abaixo do nível, golpe de sorte (média +20 %), TTL, 0,75 s de reação, 0,4 s entre blocos, 10 % na hora, esteira `4 + 2 × extratores`, depósito 30, venda rápida 35 %, tremor 90 s a cada 8 min, estrelas, broca, preços desta versão. |
| `calib.py` | Ajusta os preços sozinho até bater as metas de ritmo (S02 §4.6, S05 §5, S04 §4.2). |
| `relatorio.py` | Marcos, fontes × sumidouros por faixa, gasto por categoria. |
| `sessoes.py` | Perfis de jogador por dia (D1 a D30) com offline e rebirth. |
| `rebirth.py` | Compara regras de rebirth. |
| `broca.py`, `taxa.py`, `cap.py` | Renda da broca × ativa, renda por picareta, ocupação dos extratores. |

**Jogador simulado:** grátis, sem Robux, 20 % do tempo ativo parado (menus, olhar a ilha), segue a ordem do tutorial do S08 até a ilha completa e depois **compra sempre a coisa mais barata disponível** (é o que o casual faz). Tenta blocos Arriscados quando a chance parece boa.

**O que não está na simulação:** caverna, missões, presente diário, bônus de amigo, Blocos salvos, eventos. Todos **aceleram** o jogo; então os tempos daqui são o caso **mais lento** de um jogador grátis.

### 12.2 Fontes × Sumidouros por faixa (10 jogadores, mediana)

| Faixa (tempo ativo) | Ganhou | Gastou | Gastou / Ganhou | Renda média | Saldo no fim da faixa |
|---|---|---|---|---|---|
| 0–15 min | $12 mil | $11 mil | 0,93 | $14/s | $480 |
| 15–90 min | $461 mil | $456 mil | 0,99 | $102/s | $14 mil |
| 1 h 30 – 5 h | $8,9 mi | $7,6 mi | 0,85 | $708/s | $1,2 mi |
| 5 h – 12 h | $143 mi | $123 mi | 0,86 | $5,7 mil/s | $21 mi |
| 12 h – 20 h | $1,01 bi | $922 mi | 0,91 | $35 mil/s | $114 mi → **rebirth** |

O saldo nunca cresce sem parar: ele fica guardado poucos minutos esperando a próxima compra. A sobra do Espaço é o custo do rebirth, que zera tudo.

### 12.3 Para onde vai o dinheiro (até a Picareta 15)

| Categoria | Gasto | % |
|---|---|---|
| Picaretas | $329 mi | 26 % |
| Dano dos extratores | $275 mi | 22 % |
| Estrelas da broca | $264 mi | 21 % |
| Estrelas da picareta | $197 mi | 16 % |
| Brocas | $165 mi | 13 % |
| Extratores | $43 mi | 3 % |
| Terra (terreno, ponte, expansões) | $0,86 mi | 0,1 % |

### 12.4 Sessões: onde cada tipo de jogador está em cada dia (broca offline a 25 %)

Cada perfil joga sessões fixas por dia; entre elas, o offline do §8 roda (teto 8 h por ausência). Ao chegar na Picareta 13 ele guarda dinheiro e faz o rebirth.

| Perfil | D1 | D3 | D7 | D14 | D30 |
|---|---|---|---|---|---|
| **Casual** (2 × 20 min/dia) | Doce (P6) | Cristal (P9) | Lava (P11) | 1 rebirth | 3 rebirths |
| **Engajado** (2 × 45 min/dia) | Cristal (P8) | Lava (P11) | 1 rebirth | 2 rebirths | 4 rebirths |
| **Dedicado** (3 × 60 min/dia) | Cristal (P9) | Espaço (P13) | 2 rebirths | 4 rebirths | 6 rebirths |

Com a broca offline a **50 %** (como está aprovado), o casual chega no Cristal já no D1, no Espaço no D7, e ganha ~4× mais fora do que jogando.

**Leitura para retenção (pilar 3):**
- **D1:** o casual vê 2 biomas e a ilha completa; o engajado vê 3. Sempre existe uma virada de bioma "logo ali".
- **D7:** casual na Lava, engajado no primeiro rebirth. Bom ponto para a caverna e o torneio semanal virarem a meta.
- **D30:** todos os perfis ainda têm rebirth para fazer; o dedicado começa a sentir a parede do 7º rebirth (37 h). É ali que eventos (S13) e conteúdo novo precisam chegar (atualização grande a cada 2–3 meses, CONFIG pilar 7).
- O engajado passa do teto de **60 min/dia** do sinal RFY (CONFIG pilar 3); o casual fica abaixo. O jogo não depende de sessões longas.

### 12.5 Tutorial na simulação × S08

| Compra | S08 (proposta) | Simulação (20 % parado) |
|---|---|---|
| Extrator 1 | ~20 s | 22 s |
| Picareta 2 | ~45 s | ~1 min |
| Extrator 2 | ~1 min 15 | 1 min 40 |
| Terreno | ~2 min | 2 min 18 |
| Broca 1 | ~3 min | 3 min 17 |
| Ponte | ~4 min | 4 min 47 |
| Ilha completa (E4) | ~6 min 30 | 7 min 27 |

Bate, com ~15 % de folga (o S08 não conta tempo parado). A Picareta 2 em ~1 min fica um pouco acima da meta de 45 s; mesmo baixando o preço para $60 ela só cai para 52 s, porque o limite é o tempo dos primeiros blocos, não o preço. A primeira vitória antes de 60 s continua sendo o Extrator 1 (22 s).

---

## 13. Telemetria e live-ops

- **Função única de moeda** (CONFIG §9): todo ganho e gasto passa por ela, que chama `LogEconomyEvent` **só no servidor** com moeda, valor positivo, **saldo depois**, tipo e SKU.
- **Moedas no painel:** `Dinheiro`, `Fichas` e `Bloco salvo` (a página de eventos de economia fala em até 5 moedas no painel; o ARCHITECTURE §8 registra até 10 tipos de recurso). Itens da loja entram como SKU.
- **Tipos de transação** (enum `AnalyticsEconomyTransactionType`, confirmar no Studio): `Gameplay` (quebra, extração, venda rápida, compras de ferramenta), `TimedReward` (Cofre, presente diário), `Onboarding` (presente do tutorial), `Shop` (loja de evento), `IAP` (produto Robux), `ContextualPurchase` (estrela comprada pelo aviso).
- **Extração** registrada como **um evento por minuto por jogador com a soma** (ARCHITECTURE §8, que substitui o "por bloco" do S05 §9) e o **Cofre** como um evento só.
- **Sinais de alerta** [SUPOSIÇÃO]: saldo médio subindo mais de 20 % por semana numa faixa (falta sumidouro); Gastou/Ganhou < 0,8 antes do Espaço (preço alto demais); ocupação dos extratores < 60 % (dano barato demais); offline > 50 % de 1 h ativa (offline forte demais).
- **Configs** (ajuste sem atualizar o jogo): todas as tabelas deste documento. **Experiments** (14–60 dias): preço da Picareta 3 (350 × 500), velocidade da broca offline (25 % × 35 %), custo do 1º rebirth ($100 mi × $60 mi), preço do passe Dinheiro ×2 (299 × 399).

---

## 14. Os 10 pilares neste documento

| Pilar | Como o ECONOMY atende |
|---|---|
| 1. CTR | Números grandes e legíveis ("$1,6 mi num bloco só") e o Lendário do Espaço viram thumbnail; a promessa "um bloco vira uma fábrica" aparece nos números do HUD. |
| 2. Primeiros 180 s | Extrator 1 em 22 s, Picareta 2 em ~1 min, Extrator 2 em 1 min 40; sem moeda de graça, sem oferta paga. |
| 3. Retenção | Curva por bioma ×2,5 de duração; perfis D1/D7/D30 (§12.4); rebirth com voltas mais rápidas no começo; offline que faz voltar sem substituir o jogo. |
| 4. Game feel | Contador de dinheiro que nunca para (extração por segundo); "+$X" na hora; números abreviados para não poluir o celular. |
| 5. Economia | Fontes × sumidouros ≈ 0 por faixa (§12.2); 6 escadas de sumidouro + rebirth; Fichas de evento separadas. |
| 6. Social | Bônus de amigo +10 %; caverna rende parecido com a ilha (vale ir junto); placares sem métrica paga (pergunta 9). |
| 7. Telemetria | §13: função única, `LogEconomyEvent` no servidor, sinais de alerta, Configs e Experiments. |
| 8. Mobile | Valores curtos (máx. 4 dígitos), uma moeda só na tela, compras pelo HUD. |
| 9. Segurança | Nenhum valor vem do cliente; offline pelo relógio do servidor; compras Robux com `ProcessReceipt` idempotente; teto de multiplicador conhecido (×11). Detalhe no ARCHITECTURE. |
| 10. Ética | Sem item aleatório pago, sem pacote de dinheiro, sem rebirth pago, sem dark pattern; loja escondida no tutorial; nenhuma oferta no meio de um Arriscado. |

---

## 15. Perguntas — **todas respondidas "sim" em 05/12 (v0.2)**

1. **Broca offline: 50 % (aprovado no S05) ou 25 %?** Com 50 %, o casual ganha ~4× mais fora do que jogando e passa do alvo de 20–40 % que o próprio S05 definiu. **Proposta: 25 %**, mantendo o teto de 8 h e o estoque sem teto. É só uma constante: o `OfflineSim` do ARCHITECTURE §7 já lê o valor da tabela `Balance`.
2. **Degraus de dano** +$1 / +$4 / +$20 / +$140 / +$1.000 por bioma, em vez do exemplo ×8 do S05. **Proposta: sim**, para os extratores ficarem ocupados 60–95 % e o tremor e o Turbo terem efeito.
3. **Preço das picaretas a ×2,4–2,8 por degrau** depois do Doce (o S02 chutava ×4–6). **Proposta: sim**, é o que fecha as metas de ritmo aprovadas.
4. **Tabela de preços completa** (§6). **Proposta: aprovar como ponto de partida** do playtest; tudo fica em Configs.
5. **Picareta 2 em ~1 min** em vez de ≤ 45 s. **Proposta: aceitar**, porque baixar o preço quase não muda o tempo e o Extrator 1 (22 s) já é a primeira vitória.
6. **Rebirth:** libera na Picareta 13, custa $100 mi × 2^r, dá +0,5× por rebirth, zera o dinheiro. **Proposta: sim** (vai para o S06 como base).
7. **Sem moeda de rebirth na v1** (só multiplicador). **Proposta: sim.** Uma loja de rebirth (ex.: "Pontos de estrela" para melhorias permanentes) pode entrar no S06 se o D30 pedir.
8. **Fichas de evento** separadas, que expiram e nunca compram progresso. **Proposta: sim.**
9. **Passe Dinheiro ×2 (299 R$)** e os placares. Ele acelera o pagante. **Proposta: manter o passe** e **não** ter placar de dinheiro: placares de coleção, maior peso, caverna/torneio e curtidas (isso também resolve o limite de número do `OrderedDataStore` anotado no ARCHITECTURE §8). O placar de rebirths fica, mostrando também quem tem o passe? Minha proposta: placar de rebirths **sem** marcação (o passe só adianta).
10. **Pacotes de Dinheiro por Robux:** comuns no gênero. **Proposta: não ter na v1** (é "pagar para pular"; o Turbo e o ×2 já cobrem quem quer pagar por velocidade).
11. **Missões pagam 3 min da renda atual; presente diário paga itens + 2 min de renda.** **Proposta: sim**, detalhado no S09 e S12.
12. **Minério da caverna vale como um Raro da etapa** e entra na esteira, rendendo por minuto parecido com a ilha. **Proposta: sim**, detalhado no S28.

---

## 16. Auditoria de Riscos

1. **Retenção — parede no meio do jogo (Lava → Espaço leva ~8 h).** Se o casual não vê progresso por vários dias, desiste. *Mitigação:* dentro de cada bioma sempre há uma compra pequena por perto (estrelas, dano, broca: a simulação mostra ~58 compras por bioma no Cristal e na Lava, uma a cada ~4 min no Cristal e ~8 min na Lava); missões pagam em proporção à renda; caverna e torneio dão outra meta; telemetria de tempo entre compras com alerta se passar de 10 min ativo.
2. **Economia — itens que a simulação mostra fracos.** Extratores são só 3 % do gasto e a capacidade da ilha raramente segura o jogador; estrelas da broca levam 21 % do dinheiro para melhorar uma máquina que só quebra Comuns. *Mitigação:* degraus de dano menores (§6.5) já deixam a ilha no limite em parte do tempo; acompanhar `extractor_idle_pct` e a compra de estrelas da broca no playtest; se as estrelas da broca não mudarem nada, cortar para 3 estrelas ou ligá-las ao offline. O passe "Extrator extra" fica barato (149 R$) porque vale pouco.
3. **Economia — offline forte demais ou fraco demais.** *Mitigação:* broca a 25 % (pergunta 1), teto de 8 h por ausência, sinal de alerta "offline > 50 % de 1 h ativa", Experiment 25 % × 35 %. O offline cai muito logo depois de virar de bioma (5–14 %): a tela do Cofre sugere "melhore a broca" nesse momento.
4. **Monetização — percepção de pay-to-win.** Dinheiro ×2 + Quebra automática levam ao Espaço em ~5 h 36 em vez de ~13 h. *Mitigação:* nenhum conteúdo exclusivo pago; sem placar de dinheiro (pergunta 9); sem pacotes de dinheiro, sem rebirth pago, sem item aleatório pago; Bloco salvo também ganho jogando; preços na faixa do gênero.
5. **Técnico — números enormes e precisão.** Com multiplicadores até ×11, valores chegam a ~10^11 na v1. *Mitigação:* `number` do Luau guarda inteiros exatos até ~9 × 10^15 (folga de mais de 10.000×); dinheiro guardado arredondado para inteiro no servidor; teto de multiplicador conhecido; um formatador único para "mil / mi / bi / tri"; teste em Lune com o pior caso. Se um dia passar de 10^15, a migração versionada do perfil troca a unidade.
6. **Segurança — dinheiro falso por remoto ou relógio.** *Mitigação:* o cliente nunca informa valor; offline pelo relógio do servidor com teto; Cofre idempotente; `ProcessReceipt` idempotente (perfil carregado → checar `PurchaseId` → conceder → salvar); toda transação na função única com `LogEconomyEvent`. Detalhe no ARCHITECTURE.

---

## Fontes

- Roblox — Balance virtual economies (fontes, sumidouros, valor esperado, moeda de evento, Experiments e Configs): https://create.roblox.com/docs/production/game-design/balance-virtual-economies
- Roblox — Economy events (`LogEconomyEvent`, tipos de transação, até 5 moedas, fontes − sumidouros ≈ 0): https://create.roblox.com/docs/production/analytics/economy-events
- Steal a Brainrot — preços dos passes (2× Dinheiro 299 R$, VIP 375 R$): https://buffget.com/news/steal-a-brainrot-game-pass-prices-robux-2026
- Race for Eggs — rebirth zera o dinheiro e dá multiplicador permanente (2×, 4×, 8×...): https://allthings.how/race-for-eggs-rebirth-guide-how-the-cash-multiplier-works/
- Chicken Farm — custos de rebirth, o que reinicia e o que fica, rebirth por Robux: https://allthings.how/chicken-farm-rebirth-in-roblox-requirements-rewards-and-what-resets/
- DevForum — fórmulas de custo de rebirth em simuladores: https://devforum.roblox.com/t/rebirths-math-problem/768366
- Base (aprovados): `docs/GDD.md` v0.7, `docs/systems/S01-S02-bloco-e-ferramentas.md` v0.7, `docs/systems/S05-extratores.md` v0.5, `docs/systems/S04-ilha-e-expansao.md` v0.4. Proposta: `docs/systems/S08-tutorial.md` v0.1. Demais referências de gênero: Fontes do GDD e do S01-S02.
