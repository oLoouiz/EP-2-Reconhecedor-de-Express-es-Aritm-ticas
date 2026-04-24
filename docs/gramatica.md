# Gramática Livre de Contexto — Reconhecedor de Expressões Aritméticas

---

## 1. Gramática Sem Forma Normal (Parser de Earley)

### 1.1 Não-terminais

| Símbolo | Representa |
|---------|-----------|
| `E` | Expressão completa (soma e subtração) |
| `T` | Termo (multiplicação e divisão) |
| `F` | Fator (potência) |
| `P` | Primário (negação unária) |
| `A` | Átomo (número ou expressão entre parênteses) |
| `N` | Número multi-dígito |
| `D` | Dígito único |

### 1.2 Terminais

```
+ - * / ^ ( ) 0 1 2 3 4 5 6 7 8 9
```

### 1.3 Símbolo Inicial

```
E
```

### 1.4 Regras de Produção

```
E → E + T
E → E - T
E → T

T → T * F
T → T / F
T → F

F → P ^ F
F → P

P → - P
P → A

A → ( E )
A → N

N → N D
N → D

D → 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9
```

---

### 1.5 Precedência de Operadores

A precedência é codificada pela **hierarquia dos não-terminais**. Operadores de menor precedência ficam mais próximos do símbolo inicial `E`; operadores de maior precedência ficam mais afastados (mais perto das folhas da árvore).

| Nível | Não-terminal | Operações | Precedência |
|-------|-------------|-----------|-------------|
| 1 (mais baixa) | `E` | `+` e `-` binários | Menor |
| 2 | `T` | `*` e `/` | Média |
| 3 | `F` | `^` | Alta |
| 4 | `P` | `-` unário | Alta |
| 5 (mais alta) | `A`, `N`, `D` | Átomos, parênteses, números | Maior |

**Exemplo:** em `2 + 3 * 4`, a derivação exige que `3 * 4` seja reduzido a `T` antes de participar da soma, garantindo que `*` tenha precedência sobre `+`.

---

### 1.6 Associatividade

**Associatividade à esquerda** (`+`, `-`, `*`, `/`):
As regras são **recursivas à esquerda**:
```
E → E + T    (o E da esquerda acumula as operações anteriores)
T → T * F
```
Isso garante que `5 - 3 - 1` seja parseado como `(5 - 3) - 1` e não `5 - (3 - 1)`.

**Associatividade à direita** (`^`):
A regra é **recursiva à direita**:
```
F → P ^ F    (o F da direita agrupa as operações seguintes)
```
Isso garante que `2 ^ 3 ^ 2` seja parseado como `2 ^ (3 ^ 2)` e não `(2 ^ 3) ^ 2`, conforme a convenção matemática.

**Negação unária** (`-P`):
A negação é **recursiva à direita**, permitindo `--5` = `-(-5)`.

---

### 1.7 Números sem limite de tamanho

A regra `N → N D | D` permite construir números com qualquer quantidade de dígitos:

```
56  →  N → N D → D D → 5 6
999 →  N → N D → N D D → D D D → 9 9 9
```

---

## 2. Gramática na Forma Normal de Chomsky — CNF (Parser CYK)

A Forma Normal de Chomsky exige que toda regra seja da forma:
- `A → B C` (dois não-terminais), ou
- `A → a` (um único terminal)

### 2.1 Processo de Conversão

**Passo 1 — Eliminar produções unitárias**

Cadeias de produções unitárias na gramática original:
```
E ⇒* T ⇒* F ⇒* P ⇒* A ⇒* N ⇒* D
```

Cada não-terminal herda todas as produções não-unitárias dos não-terminais que pode gerar por unidade. Após a eliminação:

```
E → E+T | E-T | T*F | T/F | P^F | -P | (E) | ND | 0..9
T → T*F | T/F | P^F | -P | (E) | ND | 0..9
F → P^F | -P | (E) | ND | 0..9
P → -P | (E) | ND | 0..9
N → ND | 0..9
D → 0..9
```

**Passo 2 — Criar não-terminais para terminais em regras mistas**

Introduzir um não-terminal para cada símbolo terminal que aparece junto a outros símbolos:

```
MAIS     → +
MENOS    → -
VEZES    → *
SOBRE    → /
POTENCIA → ^
ABRE     → (
FECHA    → )
```

**Passo 3 — Binarizar regras com 3 símbolos**

Regras com 3 símbolos são quebradas em regras binárias com não-terminais auxiliares:

| Regra original | Auxiliar introduzido | Regras CNF resultantes |
|---------------|---------------------|----------------------|
| `E MAIS T` | `MAIS_T → MAIS T` | `E → E MAIS_T` |
| `E MENOS T` | `MENOS_T → MENOS T` | `E → E MENOS_T` |
| `T VEZES F` | `VEZES_F → VEZES F` | `E → T VEZES_F`, `T → T VEZES_F` |
| `T SOBRE F` | `SOBRE_F → SOBRE F` | `E → T SOBRE_F`, `T → T SOBRE_F` |
| `P POTENCIA F` | `POTENCIA_F → POTENCIA F` | `E → P POTENCIA_F`, `T → P POTENCIA_F`, `F → P POTENCIA_F` |
| `ABRE E FECHA` | `E_FECHA → E FECHA` | `E → ABRE E_FECHA`, (T, F, P identicamente) |

---

### 2.2 Regras Completas em CNF

#### Não-terminais de terminais (operadores)

```
MAIS     → '+'
MENOS    → '-'
VEZES    → '*'
SOBRE    → '/'
POTENCIA → '^'
ABRE     → '('
FECHA    → ')'
```

#### Não-terminais auxiliares (binarização)

```
MAIS_T      → MAIS     T
MENOS_T     → MENOS    T
VEZES_F     → VEZES    F
SOBRE_F     → SOBRE    F
POTENCIA_F  → POTENCIA F
E_FECHA     → E        FECHA
```

#### Não-terminal E

```
E → E     MAIS_T     (adição:        E + T)
E → E     MENOS_T    (subtração:     E - T)
E → T     VEZES_F    (multiplicação: T * F)
E → T     SOBRE_F    (divisão:       T / F)
E → P     POTENCIA_F     (potência:      P ^ F)
E → MENOS P          (negação:       - P  )
E → ABRE  E_FECHA    (parênteses:    ( E ))
E → N     D          (número:        N D  )
E → '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
```

#### Não-terminal T

```
T → T     VEZES_F    (multiplicação: T * F)
T → T     SOBRE_F    (divisão:       T / F)
T → P     POTENCIA_F     (potência:      P ^ F)
T → MENOS P          (negação:       - P  )
T → ABRE  E_FECHA    (parênteses:    ( E ))
T → N     D          (número:        N D  )
T → '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
```

#### Não-terminal F

```
F → P     POTENCIA_F     (potência:      P ^ F)
F → MENOS P          (negação:       - P  )
F → ABRE  E_FECHA    (parênteses:    ( E ))
F → N     D          (número:        N D  )
F → '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
```

#### Não-terminal P

```
P → MENOS P          (negação:       - P  )
P → ABRE  E_FECHA    (parênteses:    ( E ))
P → N     D          (número:        N D  )
P → '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
```

#### Não-terminal N

```
N → N  D             (número multi-dígito)
N → '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
```

#### Não-terminal D

```
D → '0' | '1' | '2' | '3' | '4' | '5' | '6' | '7' | '8' | '9'
```

---

## 3. Árvore de Derivação

### Expressão: `9^(1 * -2 + 3) - 3 / ( 6 + 3 )`

A expressão, após remoção dos espaços, é: `9^(1*-2+3)-3/(6+3)`

A operação principal é a **subtração** (`-`) entre `9^(1*-2+3)` e `3/(6+3)`, aplicando `E → E - T`.

```
E                                              [E → E - T]
├── E                                          [E → T]
│   └── T                                      [T → F]
│       └── F                                  [F → P ^ F]
│           ├── P                              [P → A]
│           │   └── A                          [A → N]
│           │       └── N                      [N → D]
│           │           └── D                  [D → '9']
│           │               └── '9'
│           ├── '^'
│           └── F                              [F → P]
│               └── P                          [P → A]
│                   └── A                      [A → '(' E ')']
│                       ├── '('
│                       ├── E                  [E → E + T]
│                       │   ├── E              [E → T]
│                       │   │   └── T          [T → T * F]
│                       │   │       ├── T      [T → F]
│                       │   │       │   └── F  [F → P]
│                       │   │       │       └── P              [P → A]
│                       │   │       │           └── A          [A → N]
│                       │   │       │               └── N      [N → D]
│                       │   │       │                   └── D  [D → '1']
│                       │   │       │                       └── '1'
│                       │   │       ├── '*'
│                       │   │       └── F                      [F → P]
│                       │   │           └── P                  [P → '-' P]
│                       │   │               ├── '-'
│                       │   │               └── P              [P → A]
│                       │   │                   └── A          [A → N]
│                       │   │                       └── N      [N → D]
│                       │   │                           └── D  [D → '2']
│                       │   │                               └── '2'
│                       │   ├── '+'
│                       │   └── T                              [T → F]
│                       │       └── F                          [F → P]
│                       │           └── P                      [P → A]
│                       │               └── A                  [A → N]
│                       │                   └── N              [N → D]
│                       │                       └── D          [D → '3']
│                       │                           └── '3'
│                       └── ')'
├── '-'
└── T                                          [T → T / F]
    ├── T                                      [T → F]
    │   └── F                                  [F → P]
    │       └── P                              [P → A]
    │           └── A                          [A → N]
    │               └── N                      [N → D]
    │                   └── D                  [D → '3']
    │                       └── '3'
    ├── '/'
    └── F                                      [F → P]
        └── P                                  [P → A]
            └── A                              [A → '(' E ')']
                ├── '('
                ├── E                          [E → E + T]
                │   ├── E                      [E → T]
                │   │   └── T                  [T → F]
                │   │       └── F              [F → P]
                │   │           └── P          [P → A]
                │   │               └── A      [A → N]
                │   │                   └── N  [N → D]
                │   │                       └── D  [D → '6']
                │   │                           └── '6'
                │   ├── '+'
                │   └── T                      [T → F]
                │       └── F                  [F → P]
                │           └── P              [P → A]
                │               └── A          [A → N]
                │                   └── N      [N → D]
                │                       └── D  [D → '3']
                │                           └── '3'
                └── ')'
```

---

### 3.1 Resumo das regras aplicadas na derivação

| Subexpressão | Regra principal aplicada |
|---|---|
| `9^(1*-2+3) - 3/(6+3)` | `E → E - T` |
| `9^(1*-2+3)` | `E → T → F → P ^ F` |
| `9` | `P → A → N → D → '9'` |
| `(1*-2+3)` | `F → P → A → '(' E ')'` |
| `1*-2+3` | `E → E + T` |
| `1*-2` | `T → T * F` |
| `1` | `T → F → P → A → N → D → '1'` |
| `-2` | `F → P → '-' P → A → N → D → '2'` |
| `3` (interno) | `T → F → P → A → N → D → '3'` |
| `3/(6+3)` | `T → T / F` |
| `3` (externo) | `T → F → P → A → N → D → '3'` |
| `(6+3)` | `F → P → A → '(' E ')'` |
| `6+3` | `E → E + T` |
| `6` | `E → T → F → P → A → N → D → '6'` |
| `3` (final) | `T → F → P → A → N → D → '3'` |
