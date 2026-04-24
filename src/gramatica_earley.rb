# Gramática Livre de Contexto — sem forma normal (para o parser de Earley)
#
# E → E+T | E-T | T
# T → T*F | T/F | F
# F → P^F | P
# P → -P  | A
# A → (E) | N
# N → ND  | D
# D → 0..9
#
# Depende de: Regra e Gramatica definidos antes de chamar criar_gramatica_earley.

def criar_gramatica_earley
  digitos = %w[0 1 2 3 4 5 6 7 8 9]

  regras = [
    Regra.new('E', ['E', '+', 'T']),
    Regra.new('E', ['E', '-', 'T']),
    Regra.new('E', ['T']),
    Regra.new('T', ['T', '*', 'F']),
    Regra.new('T', ['T', '/', 'F']),
    Regra.new('T', ['F']),
    Regra.new('F', ['P', '^', 'F']),
    Regra.new('F', ['P']),
    Regra.new('P', ['-', 'P']),
    Regra.new('P', ['A']),
    Regra.new('A', ['(', 'E', ')']),
    Regra.new('A', ['N']),
    Regra.new('N', ['N', 'D']),
    Regra.new('N', ['D']),
  ] + digitos.map { |d| Regra.new('D', [d]) }

  Gramatica.new(regras, 'E')
end
