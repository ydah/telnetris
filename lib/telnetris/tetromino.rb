class Tetromino
  SHAPES = {
    I: {
      shape: [
        [0, 0, 0, 0],
        [1, 1, 1, 1],
        [0, 0, 0, 0],
        [0, 0, 0, 0]
      ],
      color: :cyan
    },
    O: {
      shape: [
        [1, 1],
        [1, 1]
      ],
      color: :yellow
    },
    T: {
      shape: [
        [0, 1, 0],
        [1, 1, 1],
        [0, 0, 0]
      ],
      color: :magenta
    },
    S: {
      shape: [
        [0, 1, 1],
        [1, 1, 0],
        [0, 0, 0]
      ],
      color: :green
    },
    Z: {
      shape: [
        [1, 1, 0],
        [0, 1, 1],
        [0, 0, 0]
      ],
      color: :red
    },
    J: {
      shape: [
        [1, 0, 0],
        [1, 1, 1],
        [0, 0, 0]
      ],
      color: :blue
    },
    L: {
      shape: [
        [0, 0, 1],
        [1, 1, 1],
        [0, 0, 0]
      ],
      color: :white
    }
  }.freeze

  attr_accessor :shape, :color, :x, :y

  def initialize(type)
    @type = type
    @shape = SHAPES[type][:shape].map(&:dup)
    @color = SHAPES[type][:color]
    @x = 3
    @y = 0
  end

  def move(dx, dy)
    @x += dx
    @y += dy
  end

  def rotate_clockwise
    @shape = @shape.transpose.map(&:reverse)
  end

  def rotate_counterclockwise
    @shape = @shape.reverse.transpose
  end

  def blocks
    result = []
    @shape.each_with_index do |row, y|
      row.each_with_index do |cell, x|
        result << [@x + x, @y + y] if cell == 1
      end
    end
    result
  end

  def dup
    new_piece = super
    new_piece.shape = @shape.map(&:dup)
    new_piece
  end

  def self.random
    new(SHAPES.keys.sample)
  end
end
