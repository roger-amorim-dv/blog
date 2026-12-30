---
title: "Quando as novas tentativas agravam uma falha"
date: "2026-12-22"
topic: "SRE"
summary: "Como um limite de tentativas extras evita que a lentidão de um serviço derrube os demais."
art: wave
---

Imagine que, na hora de fechar uma compra, o sistema pede ao serviço de reservas que guarde o último assento de um voo. O prazo da requisição expira. Será que o assento ainda está disponível?

Sabemos quando o sistema parou de esperar pela resposta. A reserva pode ter sido feita mesmo assim. Antes de tentar de novo, precisamos de uma forma de identificar a mesma reserva em todas as tentativas.

## Conte as tentativas

Suponha que o gateway, o serviço de compras e o cliente do serviço de reservas façam até três tentativas cada, contando a primeira. Se todas falharem e as três camadas usarem todas as tentativas, uma única compra pode chegar ao serviço de reservas **27 vezes**.

Agora deixe apenas uma camada responsável pelas novas tentativas. Com o mesmo limite, o máximo cai para três. A equipe também ganha um ponto único para verificar quanto tempo ainda resta.

## Limite o trabalho extra

A cada cem chamadas iniciais, permita no máximo dez tentativas extras no total. Se uma dependência ficar lenta, esse saldo compartilhado acaba rápido. As requisições normais têm mais chance de terminar.

Acompanhe a proporção de tentativas extras em relação às chamadas iniciais e o número de compras recuperadas com essas tentativas. Se a primeira curva subir e a segunda ficar estável, vale a pena cortar o tráfego extra.
