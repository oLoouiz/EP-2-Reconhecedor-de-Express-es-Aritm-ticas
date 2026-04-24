# Sobrescreve CYKParser#imprime_tabela e #adiciona_nao_terminais
# com versão animada usando ANSI: box drawing, cores e highlight da célula nova.

class CYKParser
  # Abreviações para caber na tabela
  ABREV_NT = {
    'MAIS'        => 'M+',  'MENOS'      => 'M-',
    'VEZES'       => 'M*',  'SOBRE'      => 'M/',
    'POTENCIA'    => 'M^',  'ABRE'       => 'M(',
    'FECHA'       => 'M)',  'MAIS_T'     => '+T',
    'MENOS_T'     => '-T',  'VEZES_F'    => '*F',
    'SOBRE_F'     => '/F',  'POTENCIA_F' => '^F',
    'E_FECHA'     => 'E)',
  }.freeze

  private

  # Remove o puts de regras_aceitas do original
  def adiciona_nao_terminais(entrada)
    n = entrada.length
    for largura in 1...n
      for inicio in 0...(n - largura)
        fim = inicio + largura
        (inicio...fim).each do |meio|
          @gramatica.regras.each do |regra|
            if match_de_nao_terminais?(inicio, meio, fim, regra)
              tabela[inicio][fim] << regra.esquerda
              imprime_tabela(tabela)
            end
          end
        end
      end
    end
  end

  def imprime_tabela(tabela)
    n = tabela.length

    # ── Detectar o que mudou ──────────────────────────────────────────────────
    changed = []
    if @anim_prev
      tabela.each_with_index do |row, i|
        row.each_with_index do |cell, j|
          next if j < i
          changed << [i, j] if cell != @anim_prev[i][j]
        end
      end
    else
      tabela.each_with_index do |row, i|
        row.each_with_index do |cell, j|
          changed << [i, j] if j >= i && !cell.empty? && cell != ['⚫️']
        end
      end
    end
    @anim_prev = tabela.map { |row| row.map { |c| c.dup } }

    # ── Largura dinâmica das células ──────────────────────────────────────────
    max_cw = 4
    tabela.each do |row|
      row.each do |cell|
        next if cell.empty? || cell == ['⚫️']
        s = cell.reject { |x| x == '⚫️' }.map { |x| ABREV_NT[x] || x }.join(',')
        max_cw = s.length if s.length > max_cw
      end
    end
    cw = max_cw  # largura interna (sem padding)
    tw = n * (cw + 3) + 1  # largura total da tabela

    # ── Limpar tela ───────────────────────────────────────────────────────────
    print "\e[2J\e[H"

    # ── Banner ────────────────────────────────────────────────────────────────
    banner = ' CYK — Reconhecedor de Expressões Aritméticas '
    bw = [tw + 4, banner.length + 2].max
    puts "\e[1;36m╔#{'═' * (bw - 2)}╗\e[0m"
    puts "\e[1;36m║\e[1;37m#{banner.center(bw - 2)}\e[1;36m║\e[0m"
    puts "\e[1;36m╚#{'═' * (bw - 2)}╝\e[0m"
    puts

    # ── Índices das colunas ───────────────────────────────────────────────────
    print '      '
    n.times { |j| print "\e[90m#{j.to_s.center(cw + 3)}\e[0m" }
    puts

    # ── Linhas da tabela ──────────────────────────────────────────────────────
    tabela.each_with_index do |row, i|
      # Borda horizontal
      lc = i == 0 ? '┌' : '├'
      mc = i == 0 ? '┬' : '┼'
      rc = i == 0 ? '┐' : '┤'
      print '      '
      n.times { |j| print(j == 0 ? "\e[90m#{lc}\e[0m" : "\e[90m#{mc}\e[0m"); print "\e[90m#{'─' * (cw + 2)}\e[0m" }
      puts "\e[90m#{rc}\e[0m"

      # Células
      print " \e[90m#{i.to_s.rjust(3)}\e[0m  "
      row.each_with_index do |cell, j|
        print "\e[90m│\e[0m"
        if j < i
          print "\e[90m#{('░' * (cw + 2))[0, cw + 2]}\e[0m"
        elsif cell.empty? || cell == ['⚫️']
          print ' ' * (cw + 2)
        else
          syms = cell.reject { |x| x == '⚫️' }.map { |x| ABREV_NT[x] || x }.join(',')
          txt  = syms.center(cw)
          if changed.include?([i, j])
            print "\e[1;33;40m #{txt} \e[0m"   # amarelo brilhante = novo
          else
            print "\e[32m #{txt} \e[0m"         # verde = existente
          end
        end
      end
      puts "\e[90m│\e[0m"
    end

    # Borda inferior
    print '      '
    n.times { |j| print(j == 0 ? "\e[90m└\e[0m" : "\e[90m┴\e[0m"); print "\e[90m#{'─' * (cw + 2)}\e[0m" }
    puts "\e[90m┘\e[0m"
    puts
    puts "  \e[1;33m█ nova\e[0m  \e[32m█ existente\e[0m  \e[90m░ inválido\e[0m"
    puts

    sleep changed.empty? ? 0.3 : 0.9
  end
end
