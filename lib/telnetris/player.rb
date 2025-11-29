class Player
  attr_reader :socket, :id, :board, :score, :lines, :level, :current_piece, :next_piece
  attr_accessor :alive

  def initialize(socket, id)
    @socket = socket
    @id = id
    @board = Board.new
    @score = 0
    @lines = 0
    @level = 1
    @alive = true

    @current_piece = Tetromino.random
    @next_piece = Tetromino.random

    @drop_timer = 0
    @drop_interval = 1.0
  end

  def alive?
    @alive
  end

  def update(dt)
    @drop_timer += dt

    return unless @drop_timer >= drop_interval

    if can_move?(0, 1)
      @current_piece.move(0, 1)
    else
      lock_and_spawn
    end
    @drop_timer = 0
  end

  def drop_interval
    [0.1, 1.0 - (@level - 1) * 0.1].max
  end

  def can_move?(dx, dy)
    test_piece = @current_piece.dup
    test_piece.move(dx, dy)
    @board.can_place?(test_piece)
  end

  def rotate
    rotated = @current_piece.dup
    rotated.rotate_clockwise
    @current_piece = rotated if @board.can_place?(rotated)
  end

  def move_left
    @current_piece.move(-1, 0) if can_move?(-1, 0)
  end

  def move_right
    @current_piece.move(1, 0) if can_move?(1, 0)
  end

  def soft_drop
    return unless can_move?(0, 1)

    @current_piece.move(0, 1)
    @score += 1
  end

  def hard_drop
    distance = 0
    while can_move?(0, 1)
      @current_piece.move(0, 1)
      distance += 1
    end
    @score += distance * 2
    lock_and_spawn
  end

  def lock_and_spawn
    @board.lock_tetromino(@current_piece)

    lines_cleared = @board.clear_lines
    if lines_cleared > 0
      @lines += lines_cleared
      @score += [100, 300, 500, 800][lines_cleared - 1] * @level
      @level = (@lines / 10) + 1
    end

    @current_piece = @next_piece
    @next_piece = Tetromino.random

    return unless @board.game_over?

    @alive = false
  end

  def ghost_piece
    ghost = @current_piece.dup
    ghost.move(0, 1) while @board.can_place?(ghost)
    ghost.move(0, -1)
    ghost
  end
end
