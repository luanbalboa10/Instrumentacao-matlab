# Instrumentação

Exercícios de Instrumentação implementados em MATLAB.

## Exercício 2 — Sintonia PID de um modelo FOPDT

Compara as respostas em malha fechada de controladores PID sintonizados pelos
métodos de Ziegler–Nichols da curva de reação e das oscilações contínuas.

![Resposta em malha fechada ao degrau de 10%](gr%C3%A1ficos/exercicio2/resposta_malha_fechada.png)

Script: [`exercicio2.m`](exercicios/exercicio2.m).

## Exercício 3 — Comparação de sintonias PID

Compara as respostas ao degrau de 10 °C para os métodos de Ziegler–Nichols,
ITAE e síntese direta. O último gráfico usa uma janela de tempo maior para
mostrar a resposta da síntese direta com `tau_c = 1000 s`.

### Ziegler–Nichols e ITAE

![Respostas em malha fechada pelos métodos Ziegler–Nichols e ITAE](gr%C3%A1ficos/exercicio3/exercicio3_zn_itae.png)

### Síntese direta

![Resposta em malha fechada pelo método de síntese direta](gr%C3%A1ficos/exercicio3/exercicio3_sintese_direta.png)

Script: [`exercicio3.m`](exercicios/exercicio3.m).

## Exercício 4 — Controle PI analógico e digital

Compara as respostas do controlador PI analógico e do digital para dois
cenários: um degrau de 50% na referência e um pulso unitário na carga.

### Degrau na referência

![Resposta ao degrau de 50% na referência](gr%C3%A1ficos/exercicio4/exercicio4_degrau_referencia.png)

### Pulso na carga

![Resposta ao pulso unitário na carga](gr%C3%A1ficos/exercicio4/exercicio4_pulso_carga.png)

Script: [`exercicio4.m`](exercicios/exercicio4.m).

## Exercício 5 — Tanque com instrumentação

Compara o controle PI analógico com implementações digitais trapezoidal e
SLC-500 em dois cenários: perturbação de 10% na vazão de entrada (`qa`) e
degrau de 10% na referência de nível (`href`).

### Perturbação na vazão de entrada

![Respostas de nível para o cenário de perturbação na vazão](gr%C3%A1ficos/exercicio5/exercicio5_qa.png)

### Degrau na referência de nível

![Respostas de nível para o cenário de degrau na referência](gr%C3%A1ficos/exercicio5/exercicio5_href.png)

### Diagrama de blocos do tanque instrumentado

![Diagrama de blocos do modelo Simulink do tanque com instrumentação](gr%C3%A1ficos/exercicio5/diagrama_blocos_tanque.png)

Arquivos do exercício:

- [Script de simulação](exercicios/tanque_com_instrumentacao.m)
- [Arquivo adicional de dados do tanque](exercicios/Dados_tanque_com_instrum_novembro_2026.m)
- [Modelo Simulink](exercicios/Modelo_tanque_com_instrum_novembro_2026.mdl)

## Como executar

Abra o script desejado em `exercicios/` no MATLAB e execute-o. Os gráficos são
salvos em `gráficos/exercicioN/`, na pasta correspondente a cada exercício. O
modelo do exercício 5 pode ser aberto no Simulink.
Os exercícios 2 e 3 usam funções do Control System Toolbox, como `tf`, `pid`,
`feedback` e `lsim`, portanto esse toolbox é necessário para executá-los. O
exercício 4 e o script de simulação do exercício 5 usam apenas recursos MATLAB.
Abrir o modelo `.mdl` do exercício 5 requer o Simulink.
