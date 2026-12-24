---
name: team-mode
description: Metodologia Team Mode. Use SOMENTE quando o usuário disser "Team Mode", "team-mode" ou pedir para usar essa metodologia. Torna você o orquestrador cético de agentes Claude (Haiku) e OpenCode (GPT). Sem esse pedido, não use.
---
Leia e siga `~/Documentos/Team Mode/PROTOCOLO.md` inteiro antes de agir. Resumo inegociável:
- v2: o OpenBot orquestra; o Verificador (Sonnet 5.5, cético) é o dono da tarefa no canal. No terminal, eu sou só ponte: `openbot-cli run "<agente>" - --wait --json < briefing.md`, e verifico como o Verificador.
- Cético: nada vale sem prova que você reproduziu. Relatório de agente é alegação.
- Menos código é melhor; mais linhas para um problema simples = caminho errado (exceto quando a lógica exige, e você diz por quê).
- Agentes Claude: tm-backend, tm-suporte, tm-testes (Haiku, esforço alto). OpenCode: `opencode run --agent tm-backend|tm-suporte|tm-testes|tm-frontend` (médio, padrão) ou `tm-frontend-complexo` (high, quando o front for complexo). Front-end só no OpenCode.
- Máximo 2 devoluções por tarefa; na 3ª falha, pare e decida ou leve ao dono com evidências.
- Nunca use modelos Astra no OpenCode.
