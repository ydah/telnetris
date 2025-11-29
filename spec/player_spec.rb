require 'stringio'

RSpec.describe Player do
  let(:socket) { StringIO.new }
  let(:player) { Player.new(socket, 1) }

  describe '#initialize' do
    it 'creates a player with correct initial state' do
      expect(player.id).to eq(1)
      expect(player.socket).to eq(socket)
      expect(player.score).to eq(0)
      expect(player.lines).to eq(0)
      expect(player.level).to eq(1)
      expect(player.alive?).to be true
    end

    it 'creates a board' do
      expect(player.board).to be_a(Board)
    end

    it 'creates current and next pieces' do
      expect(player.current_piece).to be_a(Tetromino)
      expect(player.next_piece).to be_a(Tetromino)
    end
  end

  describe '#alive?' do
    it 'returns true when player is alive' do
      expect(player.alive?).to be true
    end

    it 'returns false when player is dead' do
      player.alive = false
      expect(player.alive?).to be false
    end
  end

  describe '#can_move?' do
    it 'returns true for valid move' do
      expect(player.can_move?(0, 1)).to be true
    end

    it 'returns false for invalid move' do
      player.current_piece.instance_variable_set(:@x, -1)
      expect(player.can_move?(-1, 0)).to be false
    end
  end

  describe '#move_left' do
    it 'moves piece left when possible' do
      original_x = player.current_piece.x
      player.move_left
      expect(player.current_piece.x).to eq(original_x - 1)
    end

    it 'does not move left at boundary' do
      player.current_piece.instance_variable_set(:@x, 0)
      player.move_left
      expect(player.current_piece.x).to eq(0)
    end
  end

  describe '#move_right' do
    it 'moves piece right when possible' do
      original_x = player.current_piece.x
      player.move_right
      expect(player.current_piece.x).to eq(original_x + 1)
    end
  end

  describe '#rotate' do
    it 'rotates piece when possible' do
      original_shape = player.current_piece.shape.map(&:dup)
      player.rotate
      expect(player.current_piece.shape).not_to eq(original_shape)
    end

    it 'does not rotate if blocked' do
      player.current_piece.instance_variable_set(:@x, Board::WIDTH - 1)
      original_piece = player.current_piece
      player.rotate
      expect(player.current_piece).to be(original_piece)
    end
  end

  describe '#soft_drop' do
    it 'moves piece down when possible' do
      original_y = player.current_piece.y
      player.soft_drop
      expect(player.current_piece.y).to eq(original_y + 1)
    end

    it 'increases score by 1' do
      original_score = player.score
      player.soft_drop
      expect(player.score).to eq(original_score + 1)
    end

    it 'does not move when at bottom' do
      player.current_piece.instance_variable_set(:@y, Board::HEIGHT - 1)
      player.soft_drop
      expect(player.current_piece.y).to eq(Board::HEIGHT - 1)
    end
  end

  describe '#hard_drop' do
    it 'drops piece to bottom' do
      old_next = player.next_piece
      player.hard_drop
      expect(player.current_piece).to eq(old_next)
    end

    it 'increases score based on distance' do
      original_score = player.score
      player.hard_drop
      expect(player.score).to be > original_score
    end

    it 'spawns new piece after drop' do
      original_piece = player.current_piece
      player.hard_drop
      expect(player.current_piece).not_to eq(original_piece)
    end
  end

  describe '#lock_and_spawn' do
    before do
      while player.can_move?(0, 1)
        player.current_piece.move(0, 1)
      end
    end

    it 'locks current piece to board' do
      piece_blocks = player.current_piece.blocks
      player.lock_and_spawn
      piece_blocks.each do |x, y|
        next if y < 0
        expect(player.board.grid[y][x]).not_to be_nil
      end
    end

    it 'spawns next piece' do
      old_next = player.next_piece
      player.lock_and_spawn
      expect(player.current_piece).to eq(old_next)
      expect(player.next_piece).not_to eq(old_next)
    end

    it 'clears lines when complete' do
      player.instance_variable_set(:@current_piece, Tetromino.new(:O))

      Board::WIDTH.times do |x|
        player.board.grid[Board::HEIGHT - 1][x] = :red
      end
      player.board.grid[Board::HEIGHT - 1][0] = nil
      player.board.grid[Board::HEIGHT - 1][1] = nil

      player.current_piece.instance_variable_set(:@x, 0)
      player.current_piece.instance_variable_set(:@y, Board::HEIGHT - 2)

      old_lines = player.lines
      player.lock_and_spawn
      expect(player.lines).to be > old_lines
    end

    it 'increases level every 10 lines' do
      player.instance_variable_set(:@lines, 9)
      player.instance_variable_set(:@board, Board.new)

      Board::WIDTH.times { |x| player.board.grid[Board::HEIGHT - 1][x] = :blue }
      player.current_piece.instance_variable_set(:@y, -10)

      player.lock_and_spawn
      expect(player.level).to eq(2)
    end

    it 'sets alive to false on game over' do
      player.board.grid[0][5] = :cyan
      player.lock_and_spawn
      expect(player.alive?).to be false
    end
  end

  describe '#drop_interval' do
    it 'returns initial drop interval' do
      expect(player.drop_interval).to eq(1.0)
    end

    it 'decreases with level' do
      player.instance_variable_set(:@level, 5)
      expect(player.drop_interval).to be < 1.0
    end

    it 'has a minimum drop interval' do
      player.instance_variable_set(:@level, 100)
      expect(player.drop_interval).to eq(0.1)
    end
  end

  describe '#ghost_piece' do
    it 'returns a tetromino at landing position' do
      ghost = player.ghost_piece
      expect(ghost).to be_a(Tetromino)
      expect(ghost.y).to be > player.current_piece.y
    end

    it 'does not modify current piece' do
      original_y = player.current_piece.y
      player.ghost_piece
      expect(player.current_piece.y).to eq(original_y)
    end

    it 'places ghost at bottom' do
      ghost = player.ghost_piece
      test_ghost = ghost.dup
      test_ghost.move(0, 1)
      expect(player.board.can_place?(test_ghost)).to be false
    end
  end

  describe '#update' do
    it 'updates drop timer' do
      original_timer = player.instance_variable_get(:@drop_timer)
      player.update(0.1)
      expect(player.instance_variable_get(:@drop_timer)).to be > original_timer
    end

    it 'drops piece when timer exceeds interval' do
      original_y = player.current_piece.y
      player.update(2.0)
      expect(player.current_piece.y).to be > original_y
    end

    it 'resets timer after drop' do
      player.update(2.0)
      expect(player.instance_variable_get(:@drop_timer)).to eq(0)
    end
  end

  describe 'scoring system' do
    it 'awards correct points for 1 line clear' do
      Board::WIDTH.times { |x| player.board.grid[Board::HEIGHT - 1][x] = :red }
      player.board.grid[Board::HEIGHT - 1][0] = nil
      player.current_piece.instance_variable_set(:@x, 0)
      player.current_piece.instance_variable_set(:@y, Board::HEIGHT - 2)

      player.lock_and_spawn
      expect(player.score).to eq(100)
    end

    it 'awards correct points for 2 line clear' do
      player.instance_variable_set(:@current_piece, Tetromino.new(:O))

      2.times do |i|
        Board::WIDTH.times { |x| player.board.grid[Board::HEIGHT - 1 - i][x] = :blue }
      end
      player.board.grid[Board::HEIGHT - 1][0] = nil
      player.board.grid[Board::HEIGHT - 1][1] = nil
      player.board.grid[Board::HEIGHT - 2][0] = nil
      player.board.grid[Board::HEIGHT - 2][1] = nil

      player.current_piece.instance_variable_set(:@x, 0)
      player.current_piece.instance_variable_set(:@y, Board::HEIGHT - 2)

      player.lock_and_spawn
      expect(player.score).to eq(300)
    end
  end
end
