# Parser recursivo descendente — constrói a estrutura sintática (AST)
#
# Gramática (mesma do Earley, reescrita para recursão descendente):
#   E  → T (('+' | '-') T)*
#   T  → F (('*' | '/') F)*
#   F  → P ('^' F)?          ← associatividade à direita
#   P  → '-' P | A
#   A  → '(' E ')' | número
#
# Saída: arrays aninhados, ex.: ["soma", ["multiplicacao", 5, 2], 4]

class ASTParser
  def initialize(entrada)
    @tokens = tokenizar(entrada.gsub(/\s+/, ''))
    @pos    = 0
  end

  def parse
    result = parse_e
    raise "Token inesperado: #{current.inspect}" unless current.nil?
    result
  end

  private

  # Converte a string em lista de tokens (inteiros para números, strings para operadores)
  def tokenizar(s)
    tokens = []
    i = 0
    while i < s.length
      if s[i] =~ /\d/
        j = i
        j += 1 while j < s.length && s[j] =~ /\d/
        tokens << s[i...j].to_i
        i = j
      else
        tokens << s[i]
        i += 1
      end
    end
    tokens
  end

  def current = @tokens[@pos]

  def consume
    tok = @tokens[@pos]
    @pos += 1
    tok
  end

  # E → T (('+' | '-') T)*   — associatividade à esquerda
  def parse_e
    left = parse_t
    while current == '+' || current == '-'
      op    = consume
      right = parse_t
      left  = [op == '+' ? 'soma' : 'diferenca', left, right]
    end
    left
  end

  # T → F (('*' | '/') F)*   — associatividade à esquerda
  def parse_t
    left = parse_f
    while current == '*' || current == '/'
      op    = consume
      right = parse_f
      left  = [op == '*' ? 'multiplicacao' : 'divisao', left, right]
    end
    left
  end

  # F → P ('^' F)?            — associatividade à direita (recursão à direita)
  def parse_f
    base = parse_p
    if current == '^'
      consume
      exp = parse_f
      ['potencia', base, exp]
    else
      base
    end
  end

  # P → '-' P | A
  def parse_p
    if current == '-'
      consume
      ['negacao', parse_p]
    else
      parse_a
    end
  end

  # A → '(' E ')' | número
  def parse_a
    if current == '('
      consume
      inner = parse_e
      consume  # ')'
      ['parenteses', inner]
    else
      tok = consume
      raise "Esperado número, encontrado #{tok.inspect}" unless tok.is_a?(Integer)
      tok
    end
  end
end
