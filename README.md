# Instrumentação

Exercícios de Instrumentação implementados em MATLAB.

## Exercício 2 — Sintonia PID de um modelo FOPDT

Compara as respostas em malha fechada de controladores PID sintonizados pelos
métodos de Ziegler–Nichols da curva de reação e das oscilações contínuas.

![Resposta em malha fechada ao degrau de 10%](resposta_malha_fechada.png)

Script: [`exercicio2.m`](exercicio2.m).

## Exercício 3 — Comparação de sintonias PID

Compara as respostas ao degrau de 10 °C para os métodos de Ziegler–Nichols,
ITAE e síntese direta. O último gráfico usa uma janela de tempo maior para
mostrar a resposta da síntese direta com `tau_c = 1000 s`.

### Ziegler–Nichols e ITAE

![Respostas em malha fechada pelos métodos Ziegler–Nichols e ITAE](exercicio3_zn_itae.png)

### Síntese direta

![Resposta em malha fechada pelo método de síntese direta](exercicio3_sintese_direta.png)

Script: [`exercicio3.m`](exercicio3.m).

## Como executar

Abra `exercicio2.m` ou `exercicio3.m` no MATLAB e execute o script desejado.
Ambos usam funções do Control System Toolbox, como `tf`, `pid`, `feedback` e
`lsim`, e salvam os gráficos na pasta do próprio script.
É necessário ter o MATLAB e o Control System Toolbox instalados.
