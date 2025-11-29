class Board
  WIDTH = 10
  HEIGHT = 20

  attr_reader :grid

  def initialize
    @grid = Array.new(HEIGHT) { Array.new(WIDTH, nil) }
  end

  def can_place?(tetromino)
    tetromino.blocks.all? do |x, y|
      x >= 0 && x < WIDTH && y < HEIGHT && (y < 0 || @grid[y][x].nil?)
    end
  end

  def lock_tetromino(tetromino)
    tetromino.blocks.each do |x, y|
      @grid[y][x] = tetromino.color if y >= 0 && y < HEIGHT
    end
  end

  def clear_lines
    lines_cleared = 0

    @grid.reject! do |row|
      if row.all? { |cell| !cell.nil? }
        lines_cleared += 1
        true
      else
        false
      end
    end

    lines_cleared.times do
      @grid.unshift(Array.new(WIDTH, nil))
    end

    lines_cleared
  end

  def game_over?
    @grid[0].any? { |cell| !cell.nil? }
  end

  def dup
    new_board = Board.allocate
    new_board.instance_variable_set(:@grid, @grid.map(&:dup))
    new_board
  end
end
