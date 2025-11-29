RSpec.describe Board do
  let(:board) { Board.new }

  describe '#initialize' do
    it 'creates a board with correct dimensions' do
      expect(board.grid.size).to eq(Board::HEIGHT)
      expect(board.grid.first.size).to eq(Board::WIDTH)
    end

    it 'initializes with empty cells' do
      board.grid.each do |row|
        expect(row).to all(be_nil)
      end
    end
  end

  describe '#can_place?' do
    let(:tetromino) { Tetromino.new(:I) }

    it 'allows placement in empty space' do
      expect(board.can_place?(tetromino)).to be true
    end

    it 'rejects placement outside left boundary' do
      tetromino.instance_variable_set(:@x, -1)
      expect(board.can_place?(tetromino)).to be false
    end

    it 'rejects placement outside right boundary' do
      tetromino.instance_variable_set(:@x, Board::WIDTH)
      expect(board.can_place?(tetromino)).to be false
    end

    it 'rejects placement below bottom' do
      tetromino.instance_variable_set(:@y, Board::HEIGHT)
      expect(board.can_place?(tetromino)).to be false
    end

    it 'rejects placement on occupied cells' do
      board.lock_tetromino(tetromino)
      new_tetromino = Tetromino.new(:I)
      new_tetromino.instance_variable_set(:@x, tetromino.x)
      new_tetromino.instance_variable_set(:@y, tetromino.y)
      expect(board.can_place?(new_tetromino)).to be false
    end

    it 'allows placement above the board (during spawn)' do
      tetromino.instance_variable_set(:@y, -1)
      expect(board.can_place?(tetromino)).to be true
    end
  end

  describe '#lock_tetromino' do
    let(:tetromino) { Tetromino.new(:O) }

    it 'locks tetromino blocks to the board' do
      board.lock_tetromino(tetromino)
      tetromino.blocks.each do |x, y|
        expect(board.grid[y][x]).to eq(tetromino.color)
      end
    end

    it 'does not lock blocks outside the board' do
      tetromino.instance_variable_set(:@y, -1)
      expect { board.lock_tetromino(tetromino) }.not_to raise_error
    end
  end

  describe '#clear_lines' do
    it 'returns 0 when no lines are complete' do
      expect(board.clear_lines).to eq(0)
    end

    it 'clears a single complete line' do
      Board::WIDTH.times { |x| board.grid[Board::HEIGHT - 1][x] = :red }
      expect(board.clear_lines).to eq(1)
      expect(board.grid[Board::HEIGHT - 1]).to all(be_nil)
    end

    it 'clears multiple complete lines' do
      2.times do |i|
        Board::WIDTH.times { |x| board.grid[Board::HEIGHT - 1 - i][x] = :blue }
      end
      expect(board.clear_lines).to eq(2)
    end

    it 'adds empty rows at the top after clearing' do
      Board::WIDTH.times { |x| board.grid[Board::HEIGHT - 1][x] = :green }
      board.clear_lines
      expect(board.grid[0]).to all(be_nil)
    end

    it 'does not clear incomplete lines' do
      Board::WIDTH.times { |x| board.grid[Board::HEIGHT - 1][x] = :yellow }
      board.grid[Board::HEIGHT - 1][0] = nil
      expect(board.clear_lines).to eq(0)
    end

    it 'clears all 4 lines (Tetris)' do
      4.times do |i|
        Board::WIDTH.times { |x| board.grid[Board::HEIGHT - 1 - i][x] = :cyan }
      end
      expect(board.clear_lines).to eq(4)
    end
  end

  describe '#game_over?' do
    it 'returns false for an empty board' do
      expect(board.game_over?).to be false
    end

    it 'returns true when top row has blocks' do
      board.grid[0][5] = :red
      expect(board.game_over?).to be true
    end

    it 'returns false when only lower rows have blocks' do
      board.grid[1][5] = :blue
      expect(board.game_over?).to be false
    end
  end

  describe '#dup' do
    it 'creates a deep copy of the board' do
      tetromino = Tetromino.new(:T)
      board.lock_tetromino(tetromino)

      copy = board.dup
      expect(copy).not_to be(board)
      expect(copy.grid).to eq(board.grid)

      copy.grid[0][0] = :magenta
      expect(board.grid[0][0]).to be_nil
    end

    it 'creates independent grid rows' do
      copy = board.dup
      copy.grid[5][3] = :green

      expect(board.grid[5][3]).to be_nil
    end
  end

  describe 'integration scenarios' do
    it 'handles a complete game scenario' do
      tetromino = Tetromino.new(:I)
      tetromino.instance_variable_set(:@y, Board::HEIGHT - 2)

      expect(board.can_place?(tetromino)).to be true
      board.lock_tetromino(tetromino)

      expect(board.grid[Board::HEIGHT - 1].any? { |cell| !cell.nil? }).to be true
      expect(board.game_over?).to be false
    end

    it 'handles line clearing after locking' do
      tetromino = Tetromino.new(:O)
      tetromino.instance_variable_set(:@x, Board::WIDTH - 2)
      tetromino.instance_variable_set(:@y, Board::HEIGHT - 2)

      (Board::WIDTH - 2).times { |i| board.grid[Board::HEIGHT - 1][i] = :red }
      (Board::WIDTH - 2).times { |i| board.grid[Board::HEIGHT - 2][i] = :red }

      board.lock_tetromino(tetromino)
      lines_cleared = board.clear_lines

      expect(lines_cleared).to eq(2)
      expect(board.grid[Board::HEIGHT - 1]).to all(be_nil)
      expect(board.grid[Board::HEIGHT - 2]).to all(be_nil)
    end
  end
end
