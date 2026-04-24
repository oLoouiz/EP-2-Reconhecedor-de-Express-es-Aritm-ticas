# Gramática na Forma Normal de Chomsky (CNF) — para o parser CYK
#
# Regras da forma A→BC ou A→a apenas.
# Produções unitárias foram eliminadas: cada não-terminal herda as produções
# não-unitárias de todos os não-terminais que pode gerar por cadeia unitária.
#
# Depende de: Regra e Gramatica (API de CYK) definidos antes de chamar criar_gramatica_cyk.

def criar_gramatica_cyk
  digitos = %w[0 1 2 3 4 5 6 7 8 9]
  g = Gramatica.new('E')

  # ── Não-terminais de terminais (operadores e parênteses) ───────────────────
  g.adiciona_regra(Regra.new('MAIS',     ['+'  ]))
  g.adiciona_regra(Regra.new('MENOS',    ['-'  ]))
  g.adiciona_regra(Regra.new('VEZES',    ['*'  ]))
  g.adiciona_regra(Regra.new('SOBRE',    ['/'  ]))
  g.adiciona_regra(Regra.new('POTENCIA', ['^'  ]))
  g.adiciona_regra(Regra.new('ABRE',     ['('  ]))
  g.adiciona_regra(Regra.new('FECHA',    [')'  ]))

  # ── Dígitos — com eliminação de produções unitárias ────────────────────────
  # D→d original; N, P, F, T, E herdam via cadeia D→N→P→F→T→E
  digitos.each do |d|
    g.adiciona_regra(Regra.new('D', [d]))
    g.adiciona_regra(Regra.new('N', [d]))
    g.adiciona_regra(Regra.new('P', [d]))
    g.adiciona_regra(Regra.new('F', [d]))
    g.adiciona_regra(Regra.new('T', [d]))
    g.adiciona_regra(Regra.new('E', [d]))
  end

  # ── Números multi-dígito: N→ND e propagação ────────────────────────────────
  %w[N E T F P].each { |nt| g.adiciona_regra(Regra.new(nt, ['N', 'D'])) }

  # ── Não-terminais auxiliares de binarização ────────────────────────────────
  g.adiciona_regra(Regra.new('MAIS_T',     ['MAIS',     'T']))
  g.adiciona_regra(Regra.new('MENOS_T',    ['MENOS',    'T']))
  g.adiciona_regra(Regra.new('VEZES_F',    ['VEZES',    'F']))
  g.adiciona_regra(Regra.new('SOBRE_F',    ['SOBRE',    'F']))
  g.adiciona_regra(Regra.new('POTENCIA_F', ['POTENCIA', 'F']))
  g.adiciona_regra(Regra.new('E_FECHA',    ['E',        'FECHA']))

  # ── E ─────────────────────────────────────────────────────────────────────
  g.adiciona_regra(Regra.new('E', ['E', 'MAIS_T'    ]))  # E+T
  g.adiciona_regra(Regra.new('E', ['E', 'MENOS_T'   ]))  # E-T
  g.adiciona_regra(Regra.new('E', ['T', 'VEZES_F'   ]))  # T*F
  g.adiciona_regra(Regra.new('E', ['T', 'SOBRE_F'   ]))  # T/F
  g.adiciona_regra(Regra.new('E', ['P', 'POTENCIA_F']))  # P^F
  g.adiciona_regra(Regra.new('E', ['MENOS', 'P'     ]))  # -P
  g.adiciona_regra(Regra.new('E', ['ABRE',  'E_FECHA']))  # (E)

  # ── T ─────────────────────────────────────────────────────────────────────
  g.adiciona_regra(Regra.new('T', ['T', 'VEZES_F'   ]))
  g.adiciona_regra(Regra.new('T', ['T', 'SOBRE_F'   ]))
  g.adiciona_regra(Regra.new('T', ['P', 'POTENCIA_F']))
  g.adiciona_regra(Regra.new('T', ['MENOS', 'P'     ]))
  g.adiciona_regra(Regra.new('T', ['ABRE',  'E_FECHA']))

  # ── F ─────────────────────────────────────────────────────────────────────
  g.adiciona_regra(Regra.new('F', ['P', 'POTENCIA_F']))
  g.adiciona_regra(Regra.new('F', ['MENOS', 'P'     ]))
  g.adiciona_regra(Regra.new('F', ['ABRE',  'E_FECHA']))

  # ── P ─────────────────────────────────────────────────────────────────────
  g.adiciona_regra(Regra.new('P', ['MENOS', 'P'     ]))
  g.adiciona_regra(Regra.new('P', ['ABRE',  'E_FECHA']))

  g
end
