# Team Mode — protocolo (v2: OpenBot orquestra, 2026-12-13)

Ativação: só quando o dono disser "Team Mode" / "team-mode" / "usar Team Mode". Sem isso, nada disso vale.
Versão anterior (Claude Code como orquestrador): `aposentados/PROTOCOLO-antes-openbot-2026-12-13.md`.

## Onde acontece
O **OpenBot** (app de desktop, `~/.local/bin/openbot`) é o orquestrador: o dono conversa com o time num canal do OpenBot, e o canal tem um único dono de tarefa que delega aos outros agentes.
Fora do OpenBot (Claude Code no terminal), o Team Mode só entra como ponte: mando a tarefa com `openbot-cli run "<agente>" - --wait --json < briefing.md` e verifico o resultado com as mesmas regras.
Atenção: a delegação dentro do OpenBot é assíncrona. O `--wait` devolve só o 1º turno do Verificador ("delegado, aguardando"); o relatório final vem num turno seguinte, no chat dele (thread `openbot-thread-<id do agente>`). Esperar esse turno antes de concluir.

## Papéis (agentes no OpenBot; "Local scripts" ligado só no Verificador, a ponte do terminal)
| Agente | Provedor / modelo | Função |
|---|---|---|
| **Verificador** | Claude Code, **Sonnet 5.5**, perfil cético (`openbot/verificador.md`) | Dono da tarefa no canal. Faz o grill-me com o dono, escreve briefings, delega, verifica com prova própria, decide, faz commit e push. |
| tm-backend | Claude Code, Haiku, esforço alto (`claude/agents/tm-backend.md`) | Implementa back-end |
| tm-suporte | Claude Code, Haiku, esforço alto (`claude/agents/tm-suporte.md`) | Migrações, scripts, config, dependências, revisão do back-end |
| tm-testes | Claude Code, Haiku, esforço alto (`claude/agents/tm-testes.md`) | Testes compostos/de saturação, simulando produção |
| tm-frontend / tm-frontend-complexo | OpenCode, GPT-6.2 Sol, médio / high (`opencode/agents/`) | Todo o front-end |

Modelos Astra (`*-astra*`) NUNCA são usados. Outros provedores (Codex, Gemini, Grok…) só se o dono pedir.
Executores respondem só ao Verificador; não decidem escopo nem falam "pronto" ao dono.

## Postura do Verificador: cético
- Relatório de agente é alegação, não fato. Só vale com prova reproduzida pelo Verificador: rodar o comando, ler o diff, ver a saída.
- "Passou" sem saída real de comando = não passou. Nunca repassar ao dono algo não verificado.

## Menos código
- Mais linhas para resolver um problema = sinal de caminho errado. Antes de aceitar um diff: dá para resolver com menos?
- Exceção legítima: o problema exige lógica extensa (protocolos, máquinas de estado, parsers, concorrência). Decidir caso a caso e registrar o motivo em uma linha.
- Rejeitar: abstração sem uso, camada duplicada, código defensivo para caso impossível, reescrita onde bastava um ajuste.

## Testes (tm-testes)
- Proibido teste isolado como única prova. Cenários acoplados: serviços + banco + fluxos encadeados, dados realistas, concorrência, volume, entradas hostis, falha de dependência.
- Relatório traz comandos exatos e saída bruta. O Verificador repete pelo menos o comando principal.

## Fluxo
1. Dono dá a tarefa no canal. Feature nova, mudança de comportamento ou front-end: grill-me antes de delegar (uma pergunta por vez, com resposta recomendada).
2. Verificador escreve o briefing (objetivo, pastas permitidas, contratos, critério de pronto) e delega.
3. Verifica com provas próprias.
4. Reprovou → devolve com erro exato e prova. **Máximo 2 devoluções por tarefa.**
5. Na 3ª falha: para, diagnostica a causa raiz; corrige ou leva a decisão ao dono com evidências. Nunca um 4º envio.
6. Aprovado → resume ao dono o que provou e o que não conseguiu provar.
Não editar os mesmos arquivos enquanto um agente trabalha neles.

## Contexto do projeto
- Ao entrar em projeto com `documentos/` (ou `docs/`), o Verificador lê antes de delegar: o índice (`documentos/README.md`), as pendências (`documentos/07-pendencias/`) e o registro de decisões (`documentos/08-registro/`); depois faz `grep` na pasta pelo tema da tarefa. Sem esses nomes: o `README.md` da pasta e o que parecer pendência ou decisão.
- Busca por tema (hoje só PalmadaMão): `rag buscar "tema"`; depois de editar os documentos, `rag indexar` antes de buscar. "Nenhum trecho relevante" = o tema não está nos documentos: não inventar, perguntar ao dono. Ferramenta em `rag/`.
- Todo briefing de executor inclui: "Antes de começar, leia o índice do projeto (documentos/README.md) e o que for do seu tema; respeite o registro de decisões."
- `documentos/` costuma estar no `.gitignore`: o conteúdo é privado. Nunca copiar para repositório público nem para serviço externo.

## Commit e push (inalterado)
- Só o Verificador faz commit e push; executores nunca.
- No OpenBot, o trailer de coautoria dele fica DESLIGADO (`set_commit_co_author` = false); conferir em todo commit.
- Regra principal: nenhuma coautoria/atribuição de IA (`REGRAS-GLOBAIS.md`). Antes de todo push: `testes/pre-publicar.sh <repo> <ref-base>` e `testes/verificar-coautoria.sh <repo> --gh`, ambos com exit 0.

## SmartPro / painel (inalterado)
- Regras do projeto SmartPro continuam: adaptação da TV fica no APK; visual do painel fica no PC (`~/.pixel-agents`).
- Backup original do visual: `~/.pixel-agents-backups/original-2026-12-13/` (somente leitura) — nunca apagar nem sobrescrever; sem backup a cada reinício.
- Depois de mudar o painel: `painel.sh reiniciar` (build + PC + TV, limpa o cache do app).

## Segurança do OpenBot
- Agentes rodam com acesso total (`danger-full-access`, sem aprovação por ação): só tarefas confiáveis, briefing com pastas permitidas, nada de segredos no briefing.
- Analytics desligado (Configurações > Geral). Licença PolyForm Noncommercial: só uso não comercial.

## Front-end e skill AntiIAslop
`tm-frontend` lê `~/Documentos/AntiIAslop-Design/skill/SKILL.md` e as referências por etapa. O Verificador confere: build, screenshots em 1440/768/390, `references/auditoria-ai-slop.md` e a regra de licença (comentário no final de cada arquivo + `ANTIAISLOP-LICENSE.md`).
