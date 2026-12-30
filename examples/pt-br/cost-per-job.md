---
title: "Quanto custa uma tarefa concluída?"
date: "2026-12-08"
topic: "Engenharia de nuvem"
summary: "Uma forma de entender a conta da nuvem quando a fila de processamento não para de crescer."
art: orbit
---

Uma fila processa 100 mil tarefas em uma semana a um custo de US$ 500. Depois de uma mudança, a mesma fila custa US$ 600. A conta subiu 20%. Ficou mais caro executar o novo código?

Se na segunda semana foram concluídas 150 mil tarefas, o custo unitário caiu de meio centavo de dólar para quatro décimos de centavo.

## Decida o que entra na conta

Conte cada tarefa concluída uma única vez. No numerador, inclua o custo das falhas, das novas tentativas, dos recursos ociosos e do armazenamento. Dividir pelo número de tentativas pode fazer uma onda de falhas parecer um pico de produtividade.

Acompanhe em outro gráfico quanto tempo cada tarefa espera na fila. Reduzir o número de processos pode melhorar o indicador de custo e deixar alguém esperando por um relatório que precisava receber uma hora atrás.
