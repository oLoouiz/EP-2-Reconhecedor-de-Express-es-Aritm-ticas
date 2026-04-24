# EP 2 — Reconhecedor de Expressões Aritméticas

**Disciplina:** Linguagens Formais e Autômatos

Este projeto implementa um reconhecedor sintático de expressões matemáticas, desenvolvido como EP 2 da disciplina. A ideia central é: dada uma expressão como `4 + 5 * 2`, o programa decide se ela é sintaticamente válida e, se for, devolve a estrutura de operações que a representa — algo como `["soma", 4, ["multiplicacao", 5, 2]]`.

Para isso, usamos dois parsers distintos fornecidos pelo professor (**Earley** e **CYK**), cada um trabalhando com sua própria versão da gramática. Se os dois aceitam, a expressão é válida. A estrutura sintática é gerada por um terceiro parser, escrito por nós usando recursão descendente.

---

## Demonstração — Parser CYK em ação

O GIF abaixo mostra o CYK construindo a tabela passo a passo para `4+5*2`. Cada célula `(i, j)` acumula os não-terminais capazes de derivar a substring da posição `i` até `j`. A animação foi feita sobrescrevendo o método `imprime_tabela` do parser do professor com uma versão que usa **ANSI escape codes** diretamente — limpa a tela entre cada passo, redesenha a tabela com box drawing e destaca a célula recém-preenchida em amarelo. Nada de biblioteca externa para isso: só sequências de escape (`\e[2J`, `\e[32m`, etc.) e caracteres Unicode de borda de tabela (`┌ ─ ┬ ┐ │ └ ┴ ┘`).

Em **amarelo**: célula recém-preenchida neste passo.  
Em **verde**: já estava preenchida de um passo anterior.  
**`░░░`**: região inválida (triângulo inferior — `j < i` nunca faz sentido).  
A aceitação é confirmada quando `E` aparece na célula `(0, n-1)`.

![Animação do parser CYK construindo a tabela para 4+5*2](docs/demo.gif)

---

## Operações suportadas

| Operação | Tipo | Exemplo | Estrutura gerada |
|---|---|---|---|
| Número | Átomo | `56` | `56` |
| Negação unária | Unária | `-3` | `["negacao", 3]` |
| Parênteses | Unária | `(3 + 1)` | `["parenteses", ["soma", 3, 1]]` |
| Potência | Binária | `2^8` | `["potencia", 2, 8]` |
| Soma | Binária | `4 + 5` | `["soma", 4, 5]` |
| Diferença | Binária | `7 - 2` | `["diferenca", 7, 2]` |
| Multiplicação | Binária | `3 * 4` | `["multiplicacao", 3, 4]` |
| Divisão | Binária | `8 / 2` | `["divisao", 8, 2]` |

Também suporta números com múltiplos dígitos (`123`), negação encadeada (`--5`) e respeita precedência + associatividade corretas sem nenhuma regra especial fora da gramática.

---

## Como funciona

O reconhecedor opera em três etapas que rodam em sequência:

```
Expressão de entrada
        │
        ├──▶ [1] Parser de Earley ──────────────▶ aceito / rejeitado
        │         GLC sem forma normal
        │         (reconhece a estrutura top-down)
        │
        ├──▶ [2] Parser CYK ─────────────────────▶ aceito / rejeitado
        │         GLC na Forma Normal de Chomsky
        │         (preenche tabela triangular bottom-up)
        │
        └──▶ [3] AST ────────────────────────────▶ ["soma", 4, ["multiplicacao", 5, 2]]
                  Parser recursivo descendente
                  (gera a estrutura sintática aninhada)
```

Os dois primeiros parsers são os fornecidos pelo professor — nós escrevemos as **gramáticas** que cada um consome e conectamos tudo no `reconhecedor.rb`. O terceiro (AST) foi escrito do zero, usando a mesma lógica da gramática do Earley, mas de forma recursiva: cada função cuida de um nível de precedência e chama a do nível abaixo.

### Por que usar dois parsers?

O escopo exige os dois. Mas além disso, faz sentido: o Earley é mais geral e aceita gramáticas ambíguas e recursivas à esquerda sem problema. O CYK exige CNF, o que obriga a converter a gramática (eliminando produções unitárias e binarizando as regras) — processo que ajuda a entender a estrutura formal da linguagem de outro ângulo. Um valida o outro.

### A gramática — e como a precedência entra sem precisar de regras especiais

A hierarquia dos não-terminais é o mecanismo que codifica precedência. Operadores de menor precedência ficam perto do símbolo inicial `E`; os de maior ficam nas folhas. Assim, o parser naturalmente agrupa `*` antes de `+` porque precisa "descer mais" na gramática para encontrar `*`:

```
E → E + T | E - T | T        ← menor precedência (+, -)
T → T * F | T / F | F        ← média precedência (*, /)
F → P ^ F | P                ← alta precedência (^) — associativa à DIREITA
P → - P   | A                ← negação unária
A → ( E ) | N                ← parênteses e números
N → N D   | D                ← número multi-dígito (sem limite de dígitos)
D → 0 | 1 | 2 | ... | 9
```

A associatividade também vem da gramática, não de regras externas. Regras recursivas à **esquerda** (`E → E + T`) garantem que `5 - 3 - 1` seja `(5-3)-1`. A recursão à **direita** em `F → P ^ F` garante que `2^3^2` seja `2^(3^2)`, que é a convenção matemática para potência.

> A gramática na **Forma Normal de Chomsky** (CNF) usada pelo CYK e a árvore de derivação completa da expressão `9^(1 * -2 + 3) - 3 / (6 + 3)` estão documentadas em [`docs/gramatica.pdf`](docs/gramatica.pdf).

---

## Dependências e bibliotecas

O parser de Earley do professor usa duas gems Ruby para formatar e colorir o output no terminal:

- **[pastel](https://github.com/piotrmurach/pastel)** — colorização de strings no terminal (os `[Predict]` em verde, `[Scan]` em amarelo, etc.)
- **[tty-table](https://github.com/piotrmurach/tty-table)** — renderização das tabelas `S(i)` no formato ASCII

A animação do CYK foi feita **sem bibliotecas adicionais** — só ANSI puro, o que mantém a dependência zero e funciona em qualquer terminal moderno.

### Instalação

**Pré-requisito:** Ruby 3.x — no Windows, a forma mais fácil é via Chocolatey:

```bash
choco install ruby -y

# Depois instalar as gems
gem install pastel tty-table
```

---

## Parser de Earley — saída detalhada

O Earley é inerentemente **verboso**: para cada posição da entrada, ele registra todas as operações de **Predict**, **Scan** e **Complete** que expandem o conjunto de itens. Mesmo para uma expressão simples como `1+2`, o log passa de uma centena de linhas — e isso é completamente esperado. É consequência direta de ter uma gramática com muitos não-terminais (o que por outro lado é o que nos dá a precisão na precedência e associatividade).

O output é dividido em duas partes:

| Parte | Conteúdo |
|---|---|
| **Log de execução** | Linha a linha: qual regra foi adicionada e por qual operação (Predict / Scan / Complete) |
| **Tabelas S(i)** | Resumo final: para cada posição `i`, todos os itens de Earley com origem e comentário |

A aceitação é confirmada quando existe em `S(n)` um item `E → ... •` com origem `0` e ponto no final — ou seja, `E` derivou toda a entrada a partir da posição 0.

<details>
<summary>📋 Ver log de execução completo — <code>1+2</code> (Predict / Scan / Complete)</summary>

```text
============================================================
  Expressão: 1+2
============================================================

>>> Parser de Earley

[Predict] Adicionando regra E -> .E de Esquerda: E e próximo símbolo: E
[Predict] Adicionando regra E -> .E+T de Esquerda: E e próximo símbolo: E
[Predict] Adicionando regra E -> .E-T de Esquerda: E e próximo símbolo: E
[Predict] Adicionando regra E -> .T de Esquerda: E e próximo símbolo: E

Lendo os caracteres...

==== Caracter: 1, Posição: 0 ========
[Predict] Adicionando regra E -> .E de Esquerda: E e próximo símbolo: E
[Predict] Adicionando regra E -> .E+T de Esquerda: E e próximo símbolo: E
[Predict] Adicionando regra E -> .E-T de Esquerda: E e próximo símbolo: E
[Predict] Adicionando regra E -> .T de Esquerda: E e próximo símbolo: E
[Predict] Adicionando regra T -> .T*F de Esquerda: T e próximo símbolo: T
[Predict] Adicionando regra T -> .T/F de Esquerda: T e próximo símbolo: T
[Predict] Adicionando regra T -> .F de Esquerda: T e próximo símbolo: T
[Predict] Adicionando regra F -> .P^F de Esquerda: F e próximo símbolo: F
[Predict] Adicionando regra F -> .P de Esquerda: F e próximo símbolo: F
[Predict] Adicionando regra P -> .-P de Esquerda: P e próximo símbolo: P
[Predict] Adicionando regra P -> .A de Esquerda: P e próximo símbolo: P
[Predict] Adicionando regra A -> .(E) de Esquerda: A e próximo símbolo: A
[Predict] Adicionando regra A -> .N de Esquerda: A e próximo símbolo: A
[Predict] Adicionando regra N -> .ND de Esquerda: N e próximo símbolo: N
[Predict] Adicionando regra N -> .D de Esquerda: N e próximo símbolo: N
[Predict] Adicionando regra D -> .0 | .1 | .2 | ... | .9 de Esquerda: D
[Scan] Proximo estado: D -> 1. em S(1)

==== Caracter: +, Posição: 1 ========
[Complete] Estado Candidato: N -> .D
[Complete] Estado Candidato: A -> .N
[Complete] Estado Candidato: N -> .ND
[Complete] Estado Candidato: P -> .A
[Predict] Adicionando regra D -> .0 | .1 | ... | .9 de Esquerda: D
[Complete] Estado Candidato: F -> .P^F
[Complete] Estado Candidato: F -> .P
[Complete] Estado Candidato: T -> .F
[Complete] Estado Candidato: E -> .T
[Complete] Estado Candidato: T -> .T*F
[Complete] Estado Candidato: T -> .T/F
[Complete] Estado Candidato: E -> .E
[Complete] Estado Candidato: E -> .E+T
[Complete] Estado Candidato: E -> .E-T
[Scan] Proximo estado: E -> E+.T em S(2)

==== Caracter: 2, Posição: 2 ========
[Predict] Adicionando regra T -> .T*F | .T/F | .F de Esquerda: T
[Predict] Adicionando regra F -> .P^F | .P de Esquerda: F
[Predict] Adicionando regra P -> .-P | .A de Esquerda: P
[Predict] Adicionando regra A -> .(E) | .N de Esquerda: A
[Predict] Adicionando regra N -> .ND | .D de Esquerda: N
[Predict] Adicionando regra D -> .0 | .1 | ... | .9 de Esquerda: D
[Scan] Proximo estado: D -> 2. em S(3)

================ Posição: 3 ================
[Complete] Estado Candidato: N -> .D
[Complete] Estado Candidato: A -> .N
[Complete] Estado Candidato: N -> .ND
[Complete] Estado Candidato: P -> .A
[Complete] Estado Candidato: F -> .P^F
[Complete] Estado Candidato: F -> .P
[Complete] Estado Candidato: T -> .F
[Complete] Estado Candidato: E -> E+.T
[Complete] Estado Candidato: T -> .T*F
[Complete] Estado Candidato: T -> .T/F
[Complete] Estado Candidato: E -> .E
[Complete] Estado Candidato: E -> .E+T
[Complete] Estado Candidato: E -> .E-T

================ Fim de predição ================

  Earley: ✓ ACEITO
```

</details>

<details>
<summary>📊 Ver tabelas S(i) finais — conjuntos de itens de Earley para <code>1+2</code></summary>

Cada tabela `S(i)` lista os itens de Earley ativos após processar os `i` primeiros caracteres.  
O **ponto** (`.`) marca até onde a regra foi reconhecida. **Origem** indica em qual posição a regra começou.

```text
==== S(0): .1+2 ====   ← nenhum caractere lido ainda; todas as regras são predições
+---------+------+--------------------+
|Estado   |Origem|Comentário          |
+---------+------+--------------------+
|E -> .E  |  0   |Predito de E -> .E  |
|E -> .E+T|  0   |Predito de E -> .E  |
|E -> .E-T|  0   |Predito de E -> .E  |
|E -> .T  |  0   |Predito de E -> .E  |
|T -> .T*F|  0   |Predito de E -> .T  |
|T -> .T/F|  0   |Predito de E -> .T  |
|T -> .F  |  0   |Predito de E -> .T  |
|F -> .P^F|  0   |Predito de T -> .F  |
|F -> .P  |  0   |Predito de T -> .F  |
|P -> .-P |  0   |Predito de F -> .P^F|
|P -> .A  |  0   |Predito de F -> .P^F|
|A -> .(E)|  0   |Predito de P -> .A  |
|A -> .N  |  0   |Predito de P -> .A  |
|N -> .ND |  0   |Predito de A -> .N  |
|N -> .D  |  0   |Predito de A -> .N  |
|D -> .0  |  0   |Predito de N -> .D  |
|D -> .1  |  0   |Predito de N -> .D  |
| ...     | ...  | D -> .2 até D -> .9|
+---------+------+--------------------+

==== S(1): 1.+2 ====   ← após ler '1'; D->1. completo, cadeia N->D.->A.->P. propagada
+---------+------+-------------------------------------+
|Estado   |Origem|Comentário                           |
+---------+------+-------------------------------------+
|D -> 1.  |  0   |Scan de S(0)(D -> .1)                |
|N -> D.  |  0   |Completo de D -> 1. e S(0)(N -> .D)  |
|A -> N.  |  0   |Completo de N -> D. e S(0)(A -> .N)  |
|N -> N.D |  0   |Completo de N -> D. e S(0)(N -> .ND) |
|P -> A.  |  0   |Completo de A -> N. e S(0)(P -> .A)  |
|F -> P.^F|  0   |Completo de P -> A. e S(0)(F -> .P^F)|
|F -> P.  |  0   |Completo de P -> A. e S(0)(F -> .P)  |
|T -> F.  |  0   |Completo de F -> P. e S(0)(T -> .F)  |
|E -> T.  |  0   |Completo de T -> F. e S(0)(E -> .T)  |
|T -> T.*F|  0   |Completo de T -> F. e S(0)(T -> .T*F)|
|T -> T./F|  0   |Completo de T -> F. e S(0)(T -> .T/F)|
|E -> E.  |  0   |Completo de E -> T. e S(0)(E -> .E)  |
|E -> E.+T|  0   |Completo de E -> T. e S(0)(E -> .E+T)|
|E -> E.-T|  0   |Completo de E -> T. e S(0)(E -> .E-T)|
+---------+------+-------------------------------------+

==== S(2): 1+.2 ====   ← após ler '+'; Scan avançou E->E+.T, novas predições para T
+---------+------+-----------------------+
|Estado   |Origem|Comentário             |
+---------+------+-----------------------+
|E -> E+.T|  0   |Scan de S(1)(E -> E.+T)|
|T -> .T*F|  2   |Predito de E -> E+.T   |
|T -> .T/F|  2   |Predito de E -> E+.T   |
|T -> .F  |  2   |Predito de E -> E+.T   |
|F -> .P^F|  2   |Predito de T -> .F     |
|F -> .P  |  2   |Predito de T -> .F     |
|P -> .-P |  2   |Predito de F -> .P^F   |
|P -> .A  |  2   |Predito de F -> .P^F   |
|A -> .(E)|  2   |Predito de P -> .A     |
|A -> .N  |  2   |Predito de P -> .A     |
|N -> .ND |  2   |Predito de A -> .N     |
|N -> .D  |  2   |Predito de A -> .N     |
|D -> .0  |  2   |Predito de N -> .D     |
| ...     | ...  | D -> .1 até D -> .9   |
+---------+------+-----------------------+

==== S(3): 1+2. ====   ← após ler '2'; E->E+T. com origem 0 confirma aceitação ✓
+---------+------+---------------------------------------+
|Estado   |Origem|Comentário                             |
+---------+------+---------------------------------------+
|D -> 2.  |  2   |Scan de S(2)(D -> .2)                  |
|N -> D.  |  2   |Completo de D -> 2. e S(2)(N -> .D)    |
|A -> N.  |  2   |Completo de N -> D. e S(2)(A -> .N)    |
|N -> N.D |  2   |Completo de N -> D. e S(2)(N -> .ND)   |
|P -> A.  |  2   |Completo de A -> N. e S(2)(P -> .A)    |
|F -> P.^F|  2   |Completo de P -> A. e S(2)(F -> .P^F)  |
|F -> P.  |  2   |Completo de P -> A. e S(2)(F -> .P)    |
|T -> F.  |  2   |Completo de F -> P. e S(2)(T -> .F)    |
|E -> E+T.|  0   |Completo de T -> F. e S(2)(E -> E+.T)  | ← ✓ ACEITO
|T -> T.*F|  2   |Completo de T -> F. e S(2)(T -> .T*F)  |
|T -> T./F|  2   |Completo de T -> F. e S(2)(T -> .T/F)  |
|E -> E.  |  0   |Completo de E -> E+T. e S(2)(E -> .E)  |
|E -> E.+T|  0   |Completo de E -> E+T. e S(2)(E -> .E+T)|
|E -> E.-T|  0   |Completo de E -> E+T. e S(2)(E -> .E-T)|
+---------+------+---------------------------------------+
```

`E → E+T.` com **origem 0** e ponto no final em `S(3)` confirma que `E` derivou toda a entrada `1+2` a partir da posição 0. **Expressão aceita.**

</details>

---

## Uso

```bash
# Windows — o run.bat define chcp 65001 (UTF-8) antes de chamar o Ruby,
# o que é necessário porque o nome da pasta tem acentos
run.bat "expressão"

# Linux / macOS
ruby src/reconhecedor.rb "expressão"
```

Sem argumentos, entra em modo interativo:

```bash
run.bat
# Expressão: 4 + 5 * 2
```

---

## Exemplos

### Exemplo 1 — precedência de operadores

**Expressão:** `4 + 5 * 2`

A multiplicação tem maior precedência que a soma — e isso aparece diretamente na estrutura: `["multiplicacao", 5, 2]` fica aninhado *dentro* de `["soma", ...]`, não o contrário. A ordem de avaliação está codificada no aninhamento.

```bash
run.bat "4+5*2"
```

![Resultado para 4+5*2 mostrando estrutura com multiplicação aninhada na soma](docs/img_valido_simples.png)

---

### Exemplo 2 — parênteses e potência

**Expressão:** `(1 + 4) * 2^4`

Os parênteses forçam `1+4` a ser resolvido primeiro, mesmo ele tendo precedência menor que `*`. A potência `2^4` é associativa à direita por definição da gramática (`F → P ^ F`), o que corresponde à convenção matemática.

```bash
run.bat "(1+4)*2^4"
```

![Resultado para (1+4)*2^4 mostrando parênteses e potência na estrutura](docs/img_valido_complexo.png)

---

### Exemplo 3 — expressão inválida

**Expressão:** `^ 2 + 4`

`^` é um operador binário — precisa de algo à esquerda. Começar a expressão com ele é um erro sintático que ambos os parsers detectam de forma independente.

```bash
run.bat "^2+4"
```

![Resultado para ^2+4 mostrando rejeição pelos dois parsers](docs/img_invalido.png)

---

### Tabela completa de casos de teste

| Expressão | Resultado | Estrutura |
|---|---|---|
| `5` | ✓ válida | `5` |
| `4 + 5 * 2` | ✓ válida | `["soma", 4, ["multiplicacao", 5, 2]]` |
| `(1 + 4) * 2^4` | ✓ válida | `["multiplicacao", ["parenteses", ["soma", 1, 4]], ["potencia", 2, 4]]` |
| `2 + 4 ^ -4 / 4` | ✓ válida | `["soma", 2, ["divisao", ["potencia", 4, ["negacao", 4]], 4]]` |
| `7 / ( 1 - 3 )` | ✓ válida | `["divisao", 7, ["parenteses", ["diferenca", 1, 3]]]` |
| `^ 2 + 4` | ✗ inválida | operador sem operando à esquerda |
| `9 * 2 +` | ✗ inválida | operador sem operando à direita |
| `9 + + 3` | ✗ inválida | dois operadores consecutivos |
| `( ) * 3` | ✗ inválida | parênteses vazios |
| `( 3 + 3` | ✗ inválida | parêntese sem fechar |

---

## Estrutura do projeto

```
EP 2 - Reconhecedor de Expressões Aritméticas/
│
├── src/
│   ├── reconhecedor.rb      # entry point — orquestra Earley → CYK → AST
│   ├── gramatica_earley.rb  # GLC sem forma normal (para o Earley)
│   ├── gramatica_cyk.rb     # GLC em CNF (para o CYK)
│   ├── ast.rb               # parser recursivo descendente — gera a estrutura
│   └── cyk_visual.rb        # animação ANSI da tabela CYK
│
├── docs/
│   ├── gramatica.md         # gramáticas + árvore de derivação (Parte 1)
│   ├── gramatica.pdf        # versão PDF formatada
│   └── demo.gif             # animação do CYK
│
├── Arquivos do Professor/   # parsers fornecidos — usados via require_relative em runtime
│   ├── Earlay/              # earley.rb, estado.rb, gramatica.rb
│   └── Cyk/                 # cyk.rb, gramatica.rb, lexer.rb
│
├── run.bat                  # script de execução no Windows
└── .gitignore
```

A pasta `Arquivos do Professor/` precisa estar no repositório porque o `reconhecedor.rb` carrega os parsers diretamente via `require_relative` em tempo de execução — não é só referência, é dependência real.

---

## Sobre a animação CYK

O CYK (Cocke–Younger–Kasami) preenche uma tabela `n × n` de baixo para cima, onde `n` é o tamanho da entrada:

1. **Diagonal principal** — cada célula `(i, i)` recebe os não-terminais que derivam o caractere na posição `i`
2. **Subdiagonais crescentes** — cada célula `(i, j)` é preenchida testando todos os pontos de corte `k` entre `i` e `j`, combinando o que está em `(i, k)` com o que está em `(k+1, j)`
3. **Aceitação** — a expressão é válida se `E` estiver em `(0, n-1)`

O triângulo inferior (`j < i`) nunca é preenchido — não faz sentido falar em "substring do índice 3 ao índice 1" — e aparece como `░░░` na visualização.

A animação foi implementada sobrescrevendo o método `imprime_tabela` do `CYKParser` do professor (Ruby permite isso sem tocar no arquivo original). O método original usava `sleep 5` + `system "clear"` a cada passo; a versão nova usa ANSI para redesenhar a tabela no lugar com highlight colorido e um delay de ~0.9s por passo.
