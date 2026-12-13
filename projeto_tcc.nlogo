breed [torcedores torcedor]

globals [
  cor-campo
  cor-contato
  cor-torcida-a
  cor-torcida-b
  cor-circulacao

  ocorreu-gol?
  torcida-que-marcou
]

torcedores-own [
  ;; Identidade e características individuais
  torcida
  identificacao
  valoracao-endo
  valoracao-exo
  propensao-endo
  propensao-exo

  ;; Posicionamento
  posicao-base-x
  posicao-base-y

  ;; Estado de participação
  ativo?
  manifestacao
  motivacao
  estava-ativo?

  ;; Percepção social
  proporcao-endo-percebida
  proporcao-exo-percebida
  proporcao-inativos-percebida

  ;; Comparação e avaliação intergrupal
  comparacao-social
  favoritismo
  diferenciacao
]


; ==================================================
; CONFIGURACAO INICIAL
; ==================================================

to setup
  clear-all
  resize-world -48 48 -28 28

  set cor-campo green + 2
  set cor-contato yellow + 2
  set cor-torcida-a blue + 2
  set cor-torcida-b orange + 2
  set cor-circulacao gray + 1

  ;; Parâmetros comportamentais iniciais

  set ocorreu-gol? false
  set torcida-que-marcou "nenhuma"

  desenhar-estadio
  criar-torcidas
  atualizar-avaliacoes-sociais

  reset-ticks

end


; ==================================================
; DESENHO DO ESTADIO
; ==================================================

to desenhar-estadio
  ask patches [
    set pcolor gray + 2
  ]

  ;; Formato oval do estadio
  ask patches with [
    (pxcor ^ 2 / 47 ^ 2) +
    (pycor ^ 2 / 27 ^ 2) <= 1
  ] [
    if pxcor < 0 [ set pcolor cor-torcida-a ]
    if pxcor > 0 [ set pcolor cor-torcida-b ]
  ]

  ;; Area de circulacao
  ask patches with [
    (abs pxcor <= 20 and abs pycor <= 14)
    or
    (abs pxcor <= 24 and abs pycor <= 10)
    or
    (
      (abs pxcor - 20) ^ 2 +
      (abs pycor - 10) ^ 2 <= 16
    )
  ] [
    set pcolor cor-circulacao
  ]

  ;; Campo central
  ask patches with [
    pxcor >= -22 and pxcor <= 22
    and pycor >= -11 and pycor <= 11
  ] [
    set pcolor cor-campo
  ]

  ;; Passagem superior
  ask patches with [
    pxcor >= -4 and pxcor <= 4
    and pycor >= 15 and pycor <= 27
  ] [
    set pcolor cor-contato
  ]

  ;; Passagem inferior
  ask patches with [
    pxcor >= -4 and pxcor <= 4
    and pycor >= -27 and pycor <= -15
  ] [
    set pcolor cor-contato
  ]
end


; ==================================================
; CRIACAO DAS TORCIDAS
; ==================================================

to criar-torcidas
  ;; Torcida A
  create-torcedores (quantidade-agentes / 2) [
    set torcida "A"
    set color cyan
    set shape "circle"
    set size 0.8

    inicializar-caracteristicas
    posicionar-torcedor
  ]

  ;; Torcida B
  create-torcedores (quantidade-agentes / 2) [
    set torcida "B"
    set color orange
    set shape "circle"
    set size 0.8

    inicializar-caracteristicas
    posicionar-torcedor
  ]
end


; ==================================================
; CARACTERISTICAS INDIVIDUAIS
; ==================================================

to inicializar-caracteristicas

  ;; Identificacao social
  set identificacao limitar-valor (
    random-normal media-identificacao desvio-identificacao
  ) 0.01 1

  ;; Valorizacao das manifestacoes
  set valoracao-endo limitar-valor (
    random-normal media-valoracao-endo desvio-valoracao-endo
  ) 0.01 1

  set valoracao-exo limitar-valor (
    random-normal media-valoracao-exo desvio-valoracao-exo
  ) 0.01 1

  ;; Propensao individual
  set propensao-endo limitar-valor (
    random-normal media-propensao-endo desvio-propensao-endo
  ) 0.01 1

  set propensao-exo limitar-valor (
    random-normal media-propensao-exo desvio-propensao-exo
  ) 0.01 1

  ;; Estado inicial
  set ativo? false
  set manifestacao "nenhuma"
  set motivacao 0
  set estava-ativo? false

  ;; Percepcao social inicial
  set proporcao-endo-percebida 0
  set proporcao-exo-percebida 0
  set proporcao-inativos-percebida 0

  ;; Variaveis de comparacao e avaliacao social
  set comparacao-social 0
  set favoritismo 0
  set diferenciacao 0

end

to atualizar-avaliacoes-sociais

  ask torcedores [

    ;; Identifica o status da propria torcida e da rival
    let status-proprio status-percebido-a
    let status-rival status-percebido-b

    if torcida = "B" [
      set status-proprio status-percebido-b
      set status-rival status-percebido-a
    ]

    ;; COMPARACAO SOCIAL
    let diferenca-status (
      (status-proprio - status-rival) * coef-comparacao
    )

    set comparacao-social max (list -1
      (min (list 1 diferenca-status))
    )

    ;; Componentes positivos da comparacao
    let comparacao-favoravel max (list 0 comparacao-social)
    let comparacao-desfavoravel max (list 0 (0 - comparacao-social))

    ;; FAVORITISMO ENDOGRUPAL
    let componente-identidade-f (
      peso-identidade-favoritismo * identificacao
    )

    let componente-comparacao-f (
      peso-comparacao-favoritismo * comparacao-favoravel
    )

    let resultado-f (
      coef-favoritismo *
      (componente-identidade-f + componente-comparacao-f)
    )

    set favoritismo max (list 0
      (min (list 1 resultado-f))
    )

    ;; DIFERENCIACAO DO EXOGRUPO
    let componente-identidade-d (
      peso-identidade-diferenciacao * identificacao
    )

    let componente-comparacao-d (
      peso-comparacao-diferenciacao * comparacao-desfavoravel
    )

    let resultado-d (
      coef-diferenciacao *
      (componente-identidade-d + componente-comparacao-d)
    )

    set diferenciacao max (list 0
      (min (list 1 resultado-d))
    )

  ]

end


; ==================================================
; POSICIONAMENTO DOS AGENTES
; ==================================================

to posicionar-torcedor
  let px 0
  let py 0

  ifelse torcida = "A"
  [
    set px (random-float 47) - 47.5
  ]
  [
    set px (random-float 47) + 0.5
  ]

  set py (random-float 55) - 27.5

  while [not (posicao-valida? torcida px py)] [
    ifelse torcida = "A"
    [
      set px (random-float 47) - 47.5
    ]
    [
      set px (random-float 47) + 0.5
    ]

    set py (random-float 55) - 27.5
  ]

  setxy px py

  set posicao-base-x px
  set posicao-base-y py

  set heading random 360
end


; ==================================================
; VALIDACAO DE POSICAO
; ==================================================

to-report posicao-valida? [lado x y]
  if abs x > 47.5 or abs y > 27.5 [
    report false
  ]

  ;; Limite oval do estadio
  if (
    (x ^ 2 / 47 ^ 2) +
    (y ^ 2 / 27 ^ 2)
  ) > 1 [
    report false
  ]

  ;; Cada torcida permanece em seu proprio setor
  if lado = "A" and x >= 0 [ report false ]
  if lado = "B" and x <= 0 [ report false ]

  ;; Area central sem agentes
  if abs x <= 24 and abs y <= 14 [ report false ]

  report true
end


; ==================================================
; EXECUCAO DA SIMULACAO
; ==================================================

to go
  if ticks >= duracao-partida [ stop ]

  gerar-gol

  atualizar-avaliacoes-sociais

  ;; Registra quem estava ativo no inicio do tick
  ask torcedores [
    set estava-ativo? ativo?
  ]

  movimentar-torcedores
  perceber-ambiente

  ;; Somente quem ja estava ativo atualiza a motivacao
  ask torcedores with [estava-ativo?] [
    atualizar-motivacao
  ]

  ;; Somente quem estava inativo avalia participacao
  ask torcedores with [not estava-ativo?] [
    avaliar-adesao
  ]

  tick
end


; ==================================================
; MOVIMENTACAO DOS AGENTES
; ==================================================

to movimentar-torcedores
  ask torcedores [
    ;; Calcula a distancia da posicao-base
    let distancia distancexy posicao-base-x posicao-base-y

    ;; Se estiver muito longe, retorna para a posicao-base
    ifelse distancia > distancia-retorno [
      facexy posicao-base-x posicao-base-y
      fd deslocamento-retorno
    ]
    [
      ;; Pequenos deslocamentos locais
      rt (random-float 30 - 15)
      fd deslocamento-local
    ]

    ;; Impede que saia do setor
    if not (posicao-valida? torcida xcor ycor) [
      setxy posicao-base-x posicao-base-y
    ]
  ]
end


; ==================================================
; ACONTECIMENTOS DA PARTIDA
; ==================================================

to gerar-gol
  set ocorreu-gol? false
  set torcida-que-marcou "nenhuma"

  if random-float 1 < probabilidade-gol [
    set ocorreu-gol? true

    ifelse random 2 = 0
    [
      set torcida-que-marcou "A"
    ]
    [
      set torcida-que-marcou "B"
    ]
  ]
end


; ==================================================
; PERCEPCAO SOCIAL
; ==================================================

to perceber-ambiente

  ask torcedores [

    let meu-grupo torcida
    let proximos other torcedores in-radius raio-percepcao
    let total count proximos

    ifelse total > 0 [

      ;; Manifestacoes endogrupais para o agente observador
      let endo-count count proximos with [
        ativo? and (
          (torcida = meu-grupo and manifestacao = "endo")
          or
          (torcida != meu-grupo and manifestacao = "exo")
        )
      ]

      ;; Manifestacoes exogrupais para o agente observador
      let exo-count count proximos with [
        ativo? and (
          (torcida = meu-grupo and manifestacao = "exo")
          or
          (torcida != meu-grupo and manifestacao = "endo")
        )
      ]

      let inativo-count count proximos with [
        not ativo?
      ]

      set proporcao-endo-percebida endo-count / total
      set proporcao-exo-percebida exo-count / total
      set proporcao-inativos-percebida inativo-count / total

    ]
    [
      set proporcao-endo-percebida 0
      set proporcao-exo-percebida 0
      set proporcao-inativos-percebida 0
    ]

  ]

end


; ==================================================
; ADESAO A MANIFESTACOES EXISTENTES
; ==================================================

to avaliar-adesao

  let influencia-endo min (list 1 (
    proporcao-endo-percebida *
    coef-influencia-social *
    peso-estimulo-endo
  ))

  let influencia-exo min (list 1 (
    proporcao-exo-percebida *
    coef-influencia-social *
    peso-estimulo-exo
  ))

  let aceita-endo? false
  let aceita-exo? false

  ;; Probabilidade de adesao a cada categoria
  let p-endo min (list 1 (
    identificacao *
    valoracao-endo *
    propensao-endo *
    influencia-endo *
    (1 + favoritismo)
  ))

  let p-exo min (list 1 (
    identificacao *
    valoracao-exo *
    propensao-exo *
    influencia-exo *
    (1 + diferenciacao)
  ))

  if influencia-endo > 0 [
    set aceita-endo? (random-float 1 < p-endo)
  ]

  if influencia-exo > 0 [
    set aceita-exo? (random-float 1 < p-exo)
  ]

  ;; Se aceitar ambas, escolhe uma delas
  ifelse aceita-endo? and aceita-exo?
  [
    escolher-manifestacao
  ]
  [
    ifelse aceita-endo?
    [
      iniciar-manifestacao "endo"
    ]
    [
      ifelse aceita-exo?
      [
        iniciar-manifestacao "exo"
      ]
      [
        iniciar-espontaneamente
      ]
    ]
  ]

end


; ==================================================
; ESCOLHA ENTRE DUAS MANIFESTACOES
; ==================================================

to escolher-manifestacao

  let q-endo (
    valoracao-endo *
    propensao-endo *
    (1 + favoritismo)
  )

  let q-exo (
    valoracao-exo *
    propensao-exo *
    (1 + diferenciacao)
  )

  let p-endo q-endo / (q-endo + q-exo)

  ifelse random-float 1 < p-endo
  [
    iniciar-manifestacao "endo"
  ]
  [
    iniciar-manifestacao "exo"
  ]

end


; ==================================================
; INICIACAO ESPONTANEA
; ==================================================

to iniciar-espontaneamente

  let g-endo 1
  let g-exo 1

  ;; Gol da propria torcida estimula manifestacao endogrupal
  if ocorreu-gol? and torcida-que-marcou = torcida [
    set g-endo (1 + intensidade-gol)
  ]

  ;; Gol da torcida rival estimula manifestacao exogrupal
  if ocorreu-gol? and torcida-que-marcou != torcida [
    set g-exo (1 + intensidade-gol)
  ]

  let p-endo min (list 1 (
    fator-iniciacao-espontanea *
    identificacao *
    valoracao-endo *
    propensao-endo *
    (1 + favoritismo) *
    g-endo
  ))

  let p-exo min (list 1 (
    fator-iniciacao-espontanea *
    identificacao *
    valoracao-exo *
    propensao-exo *
    (1 + diferenciacao) *
    g-exo
  ))

  let inicia-endo? (random-float 1 < p-endo)
  let inicia-exo? (random-float 1 < p-exo)

  ifelse inicia-endo? and inicia-exo?
  [
    escolher-manifestacao
  ]
  [
    ifelse inicia-endo?
    [
      iniciar-manifestacao "endo"
    ]
    [
      if inicia-exo? [
        iniciar-manifestacao "exo"
      ]
    ]
  ]

end


; ==================================================
; INICIO DA PARTICIPACAO
; ==================================================

to iniciar-manifestacao [tipo]
  set ativo? true
  set manifestacao tipo

  ifelse tipo = "endo"
  [
    set motivacao (
      identificacao +
      valoracao-endo +
      propensao-endo
    ) / 3
  ]
  [
    set motivacao (
      identificacao +
      valoracao-exo +
      propensao-exo
    ) / 3
  ]
end

to-report limitar-valor [valor minimo maximo]
  report max (list minimo (min (list maximo valor)))
end


; ==================================================
; MANUTENCAO DA PARTICIPACAO
; ==================================================

to atualizar-motivacao

  ifelse manifestacao = "endo"
  [
    let influencia min (list 1 (
      proporcao-endo-percebida *
      coef-influencia-social *
      peso-estimulo-endo
    ))

    set motivacao max (list 0 (
      min (list 1 (
        motivacao - taxa-perda-motivacao + taxa-reforco-social * influencia
      ))
    ))
  ]
  [
    let influencia min (list 1 (
      proporcao-exo-percebida *
      coef-influencia-social *
      peso-estimulo-exo
    ))

    set motivacao max (list 0 (
      min (list 1 (
        motivacao - taxa-perda-motivacao + taxa-reforco-social * influencia
      ))
    ))
  ]

  if motivacao <= 0 [
    set ativo? false
    set manifestacao "nenhuma"
    set motivacao 0
  ]

end
@#$#@#$#@
GRAPHICS-WINDOW
250
10
1422
703
-1
-1
12.0
1
10
1
1
1
0
1
1
1
-48
48
-28
28
0
0
1
ticks
30.0

BUTTON
8
8
108
41
Configurar
setup
NIL
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

BUTTON
120
8
220
41
Iniciar
go
T
1
T
OBSERVER
NIL
NIL
NIL
NIL
1

SLIDER
8
72
232
105
status-percebido-a
status-percebido-a
0
1
0.2
0.01
1
NIL
HORIZONTAL

SLIDER
8
106
232
139
status-percebido-b
status-percebido-b
0
1
0.47
0.01
1
NIL
HORIZONTAL

SLIDER
8
140
232
173
coef-comparacao
coef-comparacao
0
2
1.0
0.01
1
NIL
HORIZONTAL

SLIDER
8
174
232
207
coef-favoritismo
coef-favoritismo
0
2
1.07
0.01
1
NIL
HORIZONTAL

SLIDER
8
208
232
241
coef-diferenciacao
coef-diferenciacao
0
2
1.0
0.01
1
NIL
HORIZONTAL

SLIDER
8
242
232
275
peso-identidade-favoritismo
peso-identidade-favoritismo
0
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
8
276
232
309
peso-comparacao-favoritismo
peso-comparacao-favoritismo
0
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
8
310
232
343
peso-identidade-diferenciacao
peso-identidade-diferenciacao
0
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
8
344
232
377
peso-comparacao-diferenciacao
peso-comparacao-diferenciacao
0
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
8
407
232
440
raio-percepcao
raio-percepcao
1
15
8.0
1
1
NIL
HORIZONTAL

SLIDER
8
441
232
474
coef-influencia-social
coef-influencia-social
0
2
1.0
0.01
1
NIL
HORIZONTAL

SLIDER
8
475
232
508
peso-estimulo-endo
peso-estimulo-endo
0
2
1.0
0.01
1
NIL
HORIZONTAL

SLIDER
8
509
232
542
peso-estimulo-exo
peso-estimulo-exo
0
2
1.0
0.01
1
NIL
HORIZONTAL

SLIDER
8
572
232
605
fator-iniciacao-espontanea
fator-iniciacao-espontanea
0
2
1.0
0.01
1
NIL
HORIZONTAL

SLIDER
8
606
232
639
taxa-perda-motivacao
taxa-perda-motivacao
0
0.1
0.01
0.001
1
NIL
HORIZONTAL

SLIDER
8
640
232
673
taxa-reforco-social
taxa-reforco-social
0
0.1
0.03
0.001
1
NIL
HORIZONTAL

SLIDER
1495
36
1895
69
media-identificacao
media-identificacao
0.01
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
1495
70
1895
103
desvio-identificacao
desvio-identificacao
0
0.5
0.15
0.01
1
NIL
HORIZONTAL

SLIDER
1495
104
1895
137
media-valoracao-endo
media-valoracao-endo
0.01
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
1495
138
1895
171
desvio-valoracao-endo
desvio-valoracao-endo
0
0.5
0.15
0.01
1
NIL
HORIZONTAL

SLIDER
1495
172
1895
205
media-valoracao-exo
media-valoracao-exo
0.01
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
1495
206
1895
239
desvio-valoracao-exo
desvio-valoracao-exo
0
0.5
0.17
0.01
1
NIL
HORIZONTAL

SLIDER
1495
240
1895
273
media-propensao-endo
media-propensao-endo
0.01
1
0.5
0.01
1
NIL
HORIZONTAL

SLIDER
1495
274
1895
307
desvio-propensao-endo
desvio-propensao-endo
0
0.5
0.15
0.01
1
NIL
HORIZONTAL

SLIDER
1495
308
1895
341
media-propensao-exo
media-propensao-exo
0.01
1
0.1
0.01
1
NIL
HORIZONTAL

SLIDER
1495
342
1895
375
desvio-propensao-exo
desvio-propensao-exo
0
0.5
0.15
0.01
1
NIL
HORIZONTAL

SLIDER
1495
405
1895
438
quantidade-agentes
quantidade-agentes
2
2000
600.0
2
1
NIL
HORIZONTAL

SLIDER
1495
439
1895
472
duracao-partida
duracao-partida
60
5400
5400.0
60
1
NIL
HORIZONTAL

SLIDER
1495
473
1895
506
deslocamento-local
deslocamento-local
0
0.2
0.02
0.01
1
NIL
HORIZONTAL

SLIDER
1495
507
1895
540
deslocamento-retorno
deslocamento-retorno
0
0.2
0.05
0.01
1
NIL
HORIZONTAL

SLIDER
1495
541
1895
574
distancia-retorno
distancia-retorno
0.5
5
2.0
0.1
1
NIL
HORIZONTAL

SLIDER
1495
604
1895
637
probabilidade-gol
probabilidade-gol
0
0.005
5.0E-4
0.0001
1
NIL
HORIZONTAL

SLIDER
1495
638
1895
671
intensidade-gol
intensidade-gol
0
2
0.5
0.1
1
NIL
HORIZONTAL

MONITOR
250
738
488
783
Comparação social média
mean [comparacao-social] of torcedores
12
1
11

MONITOR
496
738
734
783
Favoritismo médio
mean [favoritismo] of torcedores
12
1
11

MONITOR
742
738
980
783
Diferenciação média
mean [diferenciacao] of torcedores
12
1
11

MONITOR
988
738
1226
783
Comparação social — torcida A
mean [comparacao-social] of torcedores with [torcida = \"A\"]
12
1
11

MONITOR
1234
738
1472
783
Comparação social — torcida B
mean [comparacao-social] of torcedores with [torcida = \"B\"]
12
1
11

MONITOR
250
786
488
831
Agentes ativos (%)
ifelse-value (count torcedores > 0) [100 * count torcedores with [ativo?] / count torcedores] [0]
12
1
11

MONITOR
496
786
734
831
Torcida A ativa (%)
ifelse-value (count torcedores with [torcida = \"A\"] > 0) [100 * count torcedores with [torcida = \"A\" and ativo?] / count torcedores with [torcida = \"A\"]] [0]
12
1
11

MONITOR
742
786
980
831
Torcida B ativa (%)
ifelse-value (count torcedores with [torcida = \"B\"] > 0) [100 * count torcedores with [torcida = \"B\" and ativo?] / count torcedores with [torcida = \"B\"]] [0]
12
1
11

MONITOR
988
786
1226
831
Manifestações endogrupais (%)
ifelse-value (count torcedores > 0) [100 * count torcedores with [ativo? and manifestacao = \"endo\"] / count torcedores] [0]
12
1
11

MONITOR
1234
786
1472
831
Manifestações exogrupais (%)
ifelse-value (count torcedores > 0) [100 * count torcedores with [ativo? and manifestacao = \"exo\"] / count torcedores] [0]
12
1
11

MONITOR
250
834
488
879
Motivação média dos ativos
ifelse-value any? torcedores with [ativo?] [mean [motivacao] of torcedores with [ativo?]] [0]
12
1
11

MONITOR
496
834
734
879
Favoritismo médio — A
mean [favoritismo] of torcedores with [torcida = \"A\"]
12
1
11

MONITOR
742
834
980
879
Favoritismo médio — B
mean [favoritismo] of torcedores with [torcida = \"B\"]
12
1
11

MONITOR
988
834
1226
879
Diferenciação média — A
mean [diferenciacao] of torcedores with [torcida = \"A\"]
12
1
11

MONITOR
1234
834
1472
879
Diferenciação média — B
mean [diferenciacao] of torcedores with [torcida = \"B\"]
12
1
11

MONITOR
250
882
488
927
Percepção endogrupal média
mean [proporcao-endo-percebida] of torcedores
12
1
11

MONITOR
496
882
734
927
Percepção exogrupal média
mean [proporcao-exo-percebida] of torcedores
12
1
11

MONITOR
742
882
980
927
Percepção de inativos média
mean [proporcao-inativos-percebida] of torcedores
12
1
11

@#$#@#$#@
## WHAT IS IT?

(a general understanding of what the model is trying to show or explain)

## HOW IT WORKS

(what rules the agents use to create the overall behavior of the model)

## HOW TO USE IT

(how to use the model, including a description of each of the items in the Interface tab)

## THINGS TO NOTICE

(suggested things for the user to notice while running the model)

## THINGS TO TRY

(suggested things for the user to try to do (move sliders, switches, etc.) with the model)

## EXTENDING THE MODEL

(suggested things to add or change in the Code tab to make the model more complicated, detailed, accurate, etc.)

## NETLOGO FEATURES

(interesting or unusual features of NetLogo that the model uses, particularly in the Code tab; or where workarounds were needed for missing features)

## RELATED MODELS

(models in the NetLogo Models Library and elsewhere which are of related interest)

## CREDITS AND REFERENCES

(a reference to the model's URL on the web if it has one, as well as any other necessary credits, citations, and links)
@#$#@#$#@
default
true
0
Polygon -7500403 true true 150 5 40 250 150 205 260 250

airplane
true
0
Polygon -7500403 true true 150 0 135 15 120 60 120 105 15 165 15 195 120 180 135 240 105 270 120 285 150 270 180 285 210 270 165 240 180 180 285 195 285 165 180 105 180 60 165 15

arrow
true
0
Polygon -7500403 true true 150 0 0 150 105 150 105 293 195 293 195 150 300 150

box
false
0
Polygon -7500403 true true 150 285 285 225 285 75 150 135
Polygon -7500403 true true 150 135 15 75 150 15 285 75
Polygon -7500403 true true 15 75 15 225 150 285 150 135
Line -16777216 false 150 285 150 135
Line -16777216 false 150 135 15 75
Line -16777216 false 150 135 285 75

bug
true
0
Circle -7500403 true true 96 182 108
Circle -7500403 true true 110 127 80
Circle -7500403 true true 110 75 80
Line -7500403 true 150 100 80 30
Line -7500403 true 150 100 220 30

butterfly
true
0
Polygon -7500403 true true 150 165 209 199 225 225 225 255 195 270 165 255 150 240
Polygon -7500403 true true 150 165 89 198 75 225 75 255 105 270 135 255 150 240
Polygon -7500403 true true 139 148 100 105 55 90 25 90 10 105 10 135 25 180 40 195 85 194 139 163
Polygon -7500403 true true 162 150 200 105 245 90 275 90 290 105 290 135 275 180 260 195 215 195 162 165
Polygon -16777216 true false 150 255 135 225 120 150 135 120 150 105 165 120 180 150 165 225
Circle -16777216 true false 135 90 30
Line -16777216 false 150 105 195 60
Line -16777216 false 150 105 105 60

car
false
0
Polygon -7500403 true true 300 180 279 164 261 144 240 135 226 132 213 106 203 84 185 63 159 50 135 50 75 60 0 150 0 165 0 225 300 225 300 180
Circle -16777216 true false 180 180 90
Circle -16777216 true false 30 180 90
Polygon -16777216 true false 162 80 132 78 134 135 209 135 194 105 189 96 180 89
Circle -7500403 true true 47 195 58
Circle -7500403 true true 195 195 58

circle
false
0
Circle -7500403 true true 0 0 300

circle 2
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240

cow
false
0
Polygon -7500403 true true 200 193 197 249 179 249 177 196 166 187 140 189 93 191 78 179 72 211 49 209 48 181 37 149 25 120 25 89 45 72 103 84 179 75 198 76 252 64 272 81 293 103 285 121 255 121 242 118 224 167
Polygon -7500403 true true 73 210 86 251 62 249 48 208
Polygon -7500403 true true 25 114 16 195 9 204 23 213 25 200 39 123

cylinder
false
0
Circle -7500403 true true 0 0 300

dot
false
0
Circle -7500403 true true 90 90 120

face happy
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 255 90 239 62 213 47 191 67 179 90 203 109 218 150 225 192 218 210 203 227 181 251 194 236 217 212 240

face neutral
false
0
Circle -7500403 true true 8 7 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Rectangle -16777216 true false 60 195 240 225

face sad
false
0
Circle -7500403 true true 8 8 285
Circle -16777216 true false 60 75 60
Circle -16777216 true false 180 75 60
Polygon -16777216 true false 150 168 90 184 62 210 47 232 67 244 90 220 109 205 150 198 192 205 210 220 227 242 251 229 236 206 212 183

fish
false
0
Polygon -1 true false 44 131 21 87 15 86 0 120 15 150 0 180 13 214 20 212 45 166
Polygon -1 true false 135 195 119 235 95 218 76 210 46 204 60 165
Polygon -1 true false 75 45 83 77 71 103 86 114 166 78 135 60
Polygon -7500403 true true 30 136 151 77 226 81 280 119 292 146 292 160 287 170 270 195 195 210 151 212 30 166
Circle -16777216 true false 215 106 30

flag
false
0
Rectangle -7500403 true true 60 15 75 300
Polygon -7500403 true true 90 150 270 90 90 30
Line -7500403 true 75 135 90 135
Line -7500403 true 75 45 90 45

flower
false
0
Polygon -10899396 true false 135 120 165 165 180 210 180 240 150 300 165 300 195 240 195 195 165 135
Circle -7500403 true true 85 132 38
Circle -7500403 true true 130 147 38
Circle -7500403 true true 192 85 38
Circle -7500403 true true 85 40 38
Circle -7500403 true true 177 40 38
Circle -7500403 true true 177 132 38
Circle -7500403 true true 70 85 38
Circle -7500403 true true 130 25 38
Circle -7500403 true true 96 51 108
Circle -16777216 true false 113 68 74
Polygon -10899396 true false 189 233 219 188 249 173 279 188 234 218
Polygon -10899396 true false 180 255 150 210 105 210 75 240 135 240

house
false
0
Rectangle -7500403 true true 45 120 255 285
Rectangle -16777216 true false 120 210 180 285
Polygon -7500403 true true 15 120 150 15 285 120
Line -16777216 false 30 120 270 120

leaf
false
0
Polygon -7500403 true true 150 210 135 195 120 210 60 210 30 195 60 180 60 165 15 135 30 120 15 105 40 104 45 90 60 90 90 105 105 120 120 120 105 60 120 60 135 30 150 15 165 30 180 60 195 60 180 120 195 120 210 105 240 90 255 90 263 104 285 105 270 120 285 135 240 165 240 180 270 195 240 210 180 210 165 195
Polygon -7500403 true true 135 195 135 240 120 255 105 255 105 285 135 285 165 240 165 195

line
true
0
Line -7500403 true 150 0 150 300

line half
true
0
Line -7500403 true 150 0 150 150

pentagon
false
0
Polygon -7500403 true true 150 15 15 120 60 285 240 285 285 120

person
false
0
Circle -7500403 true true 110 5 80
Polygon -7500403 true true 105 90 120 195 90 285 105 300 135 300 150 225 165 300 195 300 210 285 180 195 195 90
Rectangle -7500403 true true 127 79 172 94
Polygon -7500403 true true 195 90 240 150 225 180 165 105
Polygon -7500403 true true 105 90 60 150 75 180 135 105

plant
false
0
Rectangle -7500403 true true 135 90 165 300
Polygon -7500403 true true 135 255 90 210 45 195 75 255 135 285
Polygon -7500403 true true 165 255 210 210 255 195 225 255 165 285
Polygon -7500403 true true 135 180 90 135 45 120 75 180 135 210
Polygon -7500403 true true 165 180 165 210 225 180 255 120 210 135
Polygon -7500403 true true 135 105 90 60 45 45 75 105 135 135
Polygon -7500403 true true 165 105 165 135 225 105 255 45 210 60
Polygon -7500403 true true 135 90 120 45 150 15 180 45 165 90

sheep
false
15
Circle -1 true true 203 65 88
Circle -1 true true 70 65 162
Circle -1 true true 150 105 120
Polygon -7500403 true false 218 120 240 165 255 165 278 120
Circle -7500403 true false 214 72 67
Rectangle -1 true true 164 223 179 298
Polygon -1 true true 45 285 30 285 30 240 15 195 45 210
Circle -1 true true 3 83 150
Rectangle -1 true true 65 221 80 296
Polygon -1 true true 195 285 210 285 210 240 240 210 195 210
Polygon -7500403 true false 276 85 285 105 302 99 294 83
Polygon -7500403 true false 219 85 210 105 193 99 201 83

square
false
0
Rectangle -7500403 true true 30 30 270 270

square 2
false
0
Rectangle -7500403 true true 30 30 270 270
Rectangle -16777216 true false 60 60 240 240

star
false
0
Polygon -7500403 true true 151 1 185 108 298 108 207 175 242 282 151 216 59 282 94 175 3 108 116 108

target
false
0
Circle -7500403 true true 0 0 300
Circle -16777216 true false 30 30 240
Circle -7500403 true true 60 60 180
Circle -16777216 true false 90 90 120
Circle -7500403 true true 120 120 60

tree
false
0
Circle -7500403 true true 118 3 94
Rectangle -6459832 true false 120 195 180 300
Circle -7500403 true true 65 21 108
Circle -7500403 true true 116 41 127
Circle -7500403 true true 45 90 120
Circle -7500403 true true 104 74 152

triangle
false
0
Polygon -7500403 true true 150 30 15 255 285 255

triangle 2
false
0
Polygon -7500403 true true 150 30 15 255 285 255
Polygon -16777216 true false 151 99 225 223 75 224

truck
false
0
Rectangle -7500403 true true 4 45 195 187
Polygon -7500403 true true 296 193 296 150 259 134 244 104 208 104 207 194
Rectangle -1 true false 195 60 195 105
Polygon -16777216 true false 238 112 252 141 219 141 218 112
Circle -16777216 true false 234 174 42
Rectangle -7500403 true true 181 185 214 194
Circle -16777216 true false 144 174 42
Circle -16777216 true false 24 174 42
Circle -7500403 false true 24 174 42
Circle -7500403 false true 144 174 42
Circle -7500403 false true 234 174 42

turtle
true
0
Polygon -10899396 true false 215 204 240 233 246 254 228 266 215 252 193 210
Polygon -10899396 true false 195 90 225 75 245 75 260 89 269 108 261 124 240 105 225 105 210 105
Polygon -10899396 true false 105 90 75 75 55 75 40 89 31 108 39 124 60 105 75 105 90 105
Polygon -10899396 true false 132 85 134 64 107 51 108 17 150 2 192 18 192 52 169 65 172 87
Polygon -10899396 true false 85 204 60 233 54 254 72 266 85 252 107 210
Polygon -7500403 true true 119 75 179 75 209 101 224 135 220 225 175 261 128 261 81 224 74 135 88 99

wheel
false
0
Circle -7500403 true true 3 3 294
Circle -16777216 true false 30 30 240
Line -7500403 true 150 285 150 15
Line -7500403 true 15 150 285 150
Circle -7500403 true true 120 120 60
Line -7500403 true 216 40 79 269
Line -7500403 true 40 84 269 221
Line -7500403 true 40 216 269 79
Line -7500403 true 84 40 221 269

wolf
false
0
Polygon -16777216 true false 253 133 245 131 245 133
Polygon -7500403 true true 2 194 13 197 30 191 38 193 38 205 20 226 20 257 27 265 38 266 40 260 31 253 31 230 60 206 68 198 75 209 66 228 65 243 82 261 84 268 100 267 103 261 77 239 79 231 100 207 98 196 119 201 143 202 160 195 166 210 172 213 173 238 167 251 160 248 154 265 169 264 178 247 186 240 198 260 200 271 217 271 219 262 207 258 195 230 192 198 210 184 227 164 242 144 259 145 284 151 277 141 293 140 299 134 297 127 273 119 270 105
Polygon -7500403 true true -1 195 14 180 36 166 40 153 53 140 82 131 134 133 159 126 188 115 227 108 236 102 238 98 268 86 269 92 281 87 269 103 269 113

x
false
0
Polygon -7500403 true true 270 75 225 30 30 225 75 270
Polygon -7500403 true true 30 75 75 30 270 225 225 270
@#$#@#$#@
NetLogo 6.4.0
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
@#$#@#$#@
default
0.0
-0.2 0 0.0 1.0
0.0 1 1.0 0.0
0.2 0 0.0 1.0
link direction
true
0
Line -7500403 true 150 150 90 180
Line -7500403 true 150 150 210 180
@#$#@#$#@
0
@#$#@#$#@
