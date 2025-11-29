class GameRoom
  def initialize(player1_socket, player2_socket)
    @players = [
      Player.new(player1_socket, 1),
      Player.new(player2_socket, 2)
    ]
    @running = true
    @game_over = false
  end

  def start
    @players.each { |player| init_client(player) }

    countdown

    last_update = Time.now

    while @running && !@game_over
      current_time = Time.now
      dt = current_time - last_update

      @players.each do |player|
        next unless player.alive?

        handle_input(player)
        player.update(dt)
      end

      @players.each do |player|
        draw_game(player) if player.socket
      end

      check_game_over

      last_update = current_time
      sleep 0.016
    end

    show_result
    cleanup
  rescue StandardError => e
    puts "Game error: #{e.message}"
    puts e.backtrace.first(5)
    cleanup
  end

  private

  def init_client(player)
    socket = player.socket

    socket.print "\e[2J\e[H"
    socket.print "\e[?25l"
    socket.flush
  end

  def countdown
    3.downto(1) do |i|
      @players.each do |player|
        socket = player.socket
        socket.print "\e[2J\e[H"
        socket.print "\r\n\r\n"
        socket.print "  Game starts in #{i}...\r\n"
        socket.flush
      end
      sleep 1
    end

    @players.each do |player|
      player.socket.print "\e[2J"
      player.socket.flush
    end
  end

  def handle_input(player)
    socket = player.socket
    return unless IO.select([socket], nil, nil, 0)

    begin
      input = socket.read_nonblock(3, exception: false)
      return if input == :wait_readable || input.nil?

      case input
      when "\e[A"
        player.rotate
      when "\e[B"
        player.soft_drop
      when "\e[C"
        player.move_right
      when "\e[D"
        player.move_left
      when ' '
        player.hard_drop
      when 'q', 'Q'
        @running = false
      end
    rescue StandardError
    end
  end

  def draw_game(player)
    socket = player.socket
    opponent = @players.find { |p| p != player }

    out = ''

    out << "\e[H"

    out << '=' * 60 + "\r\n"
    out << "  TELNETRIS - You: P#{player.id}  VS  Opponent: P#{opponent.id}\r\n"
    out << '=' * 60 + "\r\n"
    out << "\r\n"

    out << "     Opponent                You\r\n"
    out << '  +' + '-' * 20 + '+  +' + '-' * 20 + "+\r\n"

    ghost = player.ghost_piece
    ghost_blocks = ghost.blocks

    Board::HEIGHT.times do |y|
      out << '  |'
      Board::WIDTH.times do |x|
        cell = opponent.board.grid[y][x]
        if cell
          color_code = TerminalController::COLORS[cell] || 37
          out << "\e[1;#{color_code}m##\e[0m"
        elsif opponent.current_piece.blocks.include?([x, y])
          color_code = TerminalController::COLORS[opponent.current_piece.color] || 37
          out << "\e[1;#{color_code}m##\e[0m"
        else
          out << '  '
        end
      end
      out << '|'

      out << '  '

      out << '|'
      Board::WIDTH.times do |x|
        cell = player.board.grid[y][x]
        if cell
          color_code = TerminalController::COLORS[cell] || 37
          out << "\e[1;#{color_code}m##\e[0m"
        elsif player.current_piece.blocks.include?([x, y])
          color_code = TerminalController::COLORS[player.current_piece.color] || 37
          out << "\e[1;#{color_code}m##\e[0m"
        elsif ghost_blocks.include?([x, y])
          out << '░░'
        else
          out << '  '
        end
      end
      out << "|\r\n"
    end

    out << '  +' + '-' * 20 + '+  +' + '-' * 20 + "+\r\n"
    out << "\r\n"

    out << "  Your Score: #{player.score}  Lines: #{player.lines}  Level: #{player.level}\r\n"
    out << "\r\n"

    out << "  [↑]Rotate [↓]SoftDrop [←→]Move [Space]HardDrop [Q]Quit\r\n"

    socket.write(out)
    socket.flush
  rescue StandardError => e
    puts "[ERROR] draw_game: #{e.message}"
  end

  def check_game_over
    alive_players = @players.select(&:alive?)

    return unless alive_players.size <= 1

    @game_over = true
    @running = false
  end

  def show_result
    winner = @players.find(&:alive?)

    @players.each do |player|
      socket = player.socket
      next unless socket

      out = ''
      out << "\e[2J\e[H"
      out << "\r\n\r\n"

      if winner == player
        out << "  ╔═══════════════════════════╗\r\n"
        out << "  ║        YOU WIN!           ║\r\n"
        out << "  ╚═══════════════════════════╝\r\n"
      elsif winner
        out << "  ╔═══════════════════════════╗\r\n"
        out << "  ║        YOU LOSE...        ║\r\n"
        out << "  ╚═══════════════════════════╝\r\n"
      else
        out << "  ╔═══════════════════════════╗\r\n"
        out << "  ║          DRAW             ║\r\n"
        out << "  ╚═══════════════════════════╝\r\n"
      end

      out << "\r\n"
      out << "  Final Score: #{player.score}\r\n"
      out << "  Lines Cleared: #{player.lines}\r\n"
      out << "  Level Reached: #{player.level}\r\n"
      out << "\r\n"
      out << "  Thanks for playing TELNETRIS!\r\n"
      out << "\r\n"

      socket.write(out)
      socket.flush
    end

    sleep 3
  end

  def cleanup
    @players.each do |player|
      next unless player.socket

      player.socket.print "\e[?25h"
      begin
        player.socket.close
      rescue StandardError
        nil
      end
    end
  end
end
