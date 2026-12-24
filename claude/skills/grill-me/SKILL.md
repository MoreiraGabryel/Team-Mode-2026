---
name: grill-me
description: Sabatina o usuário, uma pergunta por vez e com resposta recomendada, até haver entendimento compartilhado. Use antes de implementar feature ou mudança de comportamento, antes de delegar front-end no Team Mode, e quando o usuário disser "grill me", "me questione" ou "me sabatine".
---
# Grill me
Entreviste o usuário sobre cada ramo do plano até os dois terem o mesmo entendimento.
1. **Uma pergunta por vez.** Nunca uma lista.
2. **Toda pergunta traz sua resposta recomendada** e o motivo em uma frase; o usuário só precisa dizer "sim".
3. **Se o código responde, não pergunte.** Explore o projeto antes.
4. **Ordem das dependências:** quem usa → para quê → dados → regras → erros → interface.
5. **Intenção, não só pedido:** para quem é, como será usado no ar, o que acontece se falhar.
6. **Segurança:** de onde vem cada dado, quem altera, o que um mal-intencionado faria.
7. **Tamanho:** dá para fazer com menos código? já existe? dá para não construir?
8. **Front-end:** qual etapa/página (header, hero, footer, sidebar, dashboard...), público, dados reais, estados (vazio, erro, carregando), tema claro/escuro, e se o projeto já tem design system.
Pare quando não houver ramo aberto: resuma decisões (decisão → motivo) e o que ficou fora do escopo, e só então implemente ou delegue. Dispensável em correções triviais sem mudança de comportamento.
