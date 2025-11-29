RSpec.describe Tetromino do
  describe '.random' do
    it 'creates a random tetromino' do
      tetromino = Tetromino.random
      expect(tetromino).to be_a(Tetromino)
      expect(Tetromino::SHAPES.keys).to include(tetromino.instance_variable_get(:@type))
    end
  end

  describe '#initialize' do
    it 'creates an I-piece' do
      tetromino = Tetromino.new(:I)
      expect(tetromino.color).to eq(:cyan)
      expect(tetromino.x).to eq(3)
      expect(tetromino.y).to eq(0)
    end

    it 'creates an O-piece' do
      tetromino = Tetromino.new(:O)
      expect(tetromino.color).to eq(:yellow)
    end

    it 'creates a T-piece' do
      tetromino = Tetromino.new(:T)
      expect(tetromino.color).to eq(:magenta)
    end
  end

  describe '#move' do
    let(:tetromino) { Tetromino.new(:I) }

    it 'moves the piece right' do
      original_x = tetromino.x
      tetromino.move(1, 0)
      expect(tetromino.x).to eq(original_x + 1)
    end

    it 'moves the piece down' do
      original_y = tetromino.y
      tetromino.move(0, 1)
      expect(tetromino.y).to eq(original_y + 1)
    end

    it 'moves the piece diagonally' do
      original_x = tetromino.x
      original_y = tetromino.y
      tetromino.move(1, 1)
      expect(tetromino.x).to eq(original_x + 1)
      expect(tetromino.y).to eq(original_y + 1)
    end
  end

  describe '#rotate_clockwise' do
    it 'rotates an I-piece' do
      tetromino = Tetromino.new(:I)
      original_shape = tetromino.shape.map(&:dup)
      tetromino.rotate_clockwise
      expect(tetromino.shape).not_to eq(original_shape)
    end

    it 'rotates a T-piece' do
      tetromino = Tetromino.new(:T)
      original_blocks = tetromino.blocks
      tetromino.rotate_clockwise
      expect(tetromino.blocks).not_to eq(original_blocks)
    end
  end

  describe '#rotate_counterclockwise' do
    it 'rotates an I-piece counterclockwise' do
      tetromino = Tetromino.new(:I)
      original_shape = tetromino.shape.map(&:dup)
      tetromino.rotate_counterclockwise
      expect(tetromino.shape).not_to eq(original_shape)
    end
  end

  describe '#blocks' do
    it 'returns block coordinates for I-piece' do
      tetromino = Tetromino.new(:I)
      blocks = tetromino.blocks
      expect(blocks).to be_an(Array)
      expect(blocks.size).to eq(4)
      blocks.each do |x, y|
        expect(x).to be_a(Integer)
        expect(y).to be_a(Integer)
      end
    end

    it 'returns block coordinates for O-piece' do
      tetromino = Tetromino.new(:O)
      blocks = tetromino.blocks
      expect(blocks.size).to eq(4)
    end

    it 'updates coordinates after move' do
      tetromino = Tetromino.new(:I)
      original_blocks = tetromino.blocks
      tetromino.move(1, 1)
      new_blocks = tetromino.blocks

      expect(new_blocks).not_to eq(original_blocks)
      new_blocks.each_with_index do |(x, y), i|
        orig_x, orig_y = original_blocks[i]
        expect(x).to eq(orig_x + 1)
        expect(y).to eq(orig_y + 1)
      end
    end
  end

  describe '#dup' do
    it 'creates a deep copy of the tetromino' do
      original = Tetromino.new(:T)
      copy = original.dup

      expect(copy).not_to be(original)
      expect(copy.x).to eq(original.x)
      expect(copy.y).to eq(original.y)
      expect(copy.color).to eq(original.color)

      copy.move(1, 1)
      expect(copy.x).not_to eq(original.x)
      expect(copy.y).not_to eq(original.y)
    end

    it 'creates independent shape arrays' do
      original = Tetromino.new(:T)
      copy = original.dup

      copy.rotate_clockwise
      expect(copy.shape).not_to eq(original.shape)
    end
  end

  describe 'all tetromino shapes' do
    it 'creates all 7 standard tetromino types' do
      shapes = [:I, :O, :T, :S, :Z, :J, :L]
      shapes.each do |type|
        tetromino = Tetromino.new(type)
        expect(tetromino).to be_a(Tetromino)
        expect(tetromino.blocks.size).to eq(4)
      end
    end
  end
end
