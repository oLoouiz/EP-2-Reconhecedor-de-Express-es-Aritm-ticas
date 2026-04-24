require 'set'

# ── Fase 1: Earley ─────────────────────────────────────────────────────────────
# earley.rb faz require_relative 'gramatica' e 'estado' relativos a ele mesmo.
require_relative '../Arquivos do Professor/Earlay/earley'
require_relative 'gramatica_earley'

# Gramática e parser criados AGORA, enquanto Gramatica v1 (Earley) está ativa.
gramatica_earley = criar_gramatica_earley
parser_earley    = EarleyParser.new(gramatica_earley)

# ── Fase 2: CYK ────────────────────────────────────────────────────────────────
# cyk.rb faz require_relative 'gramatica' relativo a ele mesmo (API diferente).
# Isso REDEFINE a classe Gramatica — por isso Earley já foi instanciado acima.
require_relative '../Arquivos do Professor/Cyk/cyk'
require_relative 'gramatica_cyk'
require_relative 'cyk_visual'   # animação ANSI para o CYK

gramatica_cyk = criar_gramatica_cyk
parser_cyk    = CYKParser.new(gramatica_cyk)

# ── Fase 3: AST ────────────────────────────────────────────────────────────────
require_relative 'ast'

# ── Entrada ────────────────────────────────────────────────────────────────────
expressao = if ARGV[0]
  ARGV[0]
else
  print "Expressão: "
  gets.chomp
end

limpa = expressao.gsub(/\s+/, '')

if limpa.empty?
  puts "Erro: expressão vazia."
  exit 1
end

separador = "=" * 60

puts "\n#{separador}"
puts "  Expressão: #{expressao}"
puts separador

# ── Validação Earley ───────────────────────────────────────────────────────────
puts "\n>>> Parser de Earley\n\n"
earley_valido = parser_earley.parse(limpa)
puts "\n  Earley: #{earley_valido ? '✓ ACEITO' : '✗ REJEITADO'}"

# ── Validação CYK ─────────────────────────────────────────────────────────────
puts "\n#{separador}"
puts "\n>>> Parser CYK\n\n"
parser_cyk.parse(limpa)
cyk_valido = parser_cyk.aceito?
puts "\n  CYK: #{cyk_valido ? '✓ ACEITO' : '✗ REJEITADO'}"

# ── Resultado final ────────────────────────────────────────────────────────────
puts "\n#{separador}"
if earley_valido && cyk_valido
  puts "  ✓ Expressão VÁLIDA\n\n"
  ast = ASTParser.new(expressao).parse
  puts "  Estrutura sintática:"
  puts "  #{ast.inspect}"
else
  puts "  ✗ Expressão INVÁLIDA"
end
puts "#{separador}\n"
