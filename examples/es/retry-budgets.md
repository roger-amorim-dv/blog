---
title: "Cuando los reintentos agravan una caída"
date: "2026-12-22"
topic: "SRE"
summary: "Cómo limitar los reintentos para que la lentitud de un servicio no provoque la caída de otros."
art: wave
---

Imagina que, al finalizar una compra, el sistema pide al servicio de reservas que guarde el último asiento de un vuelo. Se agota el tiempo de espera. ¿Sigue disponible el asiento?

Sabemos cuándo dejó de esperar el sistema. Es posible que la reserva se haya completado de todos modos. Antes de volver a intentarlo, necesitamos una forma de reconocer la misma reserva en cada intento.

## Cuenta los intentos

Supongamos que la puerta de enlace, el servicio de compras y el cliente del servicio de reservas hacen hasta tres intentos cada uno, incluido el inicial. Si todos fallan y las tres capas agotan sus intentos, una sola compra puede llegar al servicio de reservas **27 veces**.

Ahora deja que una sola capa se encargue de los reintentos. Con el mismo límite, el máximo baja a tres. El equipo también dispone de un único lugar donde comprobar cuánto tiempo queda.

## Limita el trabajo adicional

Por cada cien llamadas iniciales, permite un máximo de diez reintentos en total. Cuando una dependencia se ralentiza, ese margen compartido se agota enseguida. Las solicitudes normales tienen más posibilidades de completarse.

Observa la proporción de reintentos respecto a las llamadas iniciales junto con el número de compras recuperadas gracias a un reintento. Si la primera curva sube y la segunda se mantiene estable, vale la pena cortar el tráfico adicional.
