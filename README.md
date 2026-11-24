# Instrumentação — Sintonia PID de um modelo FOPDT

Script MATLAB para comparar a resposta em malha fechada com controladores PID
sintonizados pelos métodos de Ziegler–Nichols da curva de reação e das
oscilações contínuas.

## Resultado

![Resposta em malha fechada ao degrau de 10%](resposta_malha_fechada.png)

## Como executar

Abra `sintonia_pid_fopdt.m` no VS Code e execute-o no MATLAB. O script utiliza
funções do Control System Toolbox, como `tf`, `pid`, `feedback` e `lsim`.

A extensão MATLAB da MathWorks fornece suporte de linguagem no VS Code. Para
executar o script, é necessário ter o MATLAB instalado.
