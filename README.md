# Telnetris - Multiplayer Tetris Over Telnet

A multiplayer Tetris game written in Ruby that runs over Telnet. Play classic Tetris against another player in real-time through your terminal.

## Features

- Real-time Multiplayer: Compete against another player in real-time
- Telnet-based: No browser required, connect directly from your terminal
- ANSI Colors: Colorful tetrominoes and UI
- Ghost Piece: See where your piece will land
- Scoring System: Line clearing and progressive leveling

## Requirements

- Ruby 3.0 or higher
- Telnet client (pre-installed on macOS/Linux, available for Windows)

## Installation

```bash
git clone https://github.com/yourusername/telnetris.git
cd telnetris
```

## Usage

### Starting the Server

```bash
./bin/server
# or specify a custom port
./bin/server 3000
```

Default port: 2323

### Connecting as a Player

From another terminal or machine on the network:

```bash
telnet localhost 2323
```

The game starts automatically when two players connect.

## Controls

- `↑` : Rotate piece
- `↓` : Soft drop (faster falling)
- `←` : Move left
- `→` : Move right
- `Space` : Hard drop (instant drop)
- `Q` : Quit game

## Scoring

- Soft Drop: 1 point per cell
- Hard Drop: 2 points per cell
- Line Clear:
  - 1 line: 100 × level
  - 2 lines: 300 × level
  - 3 lines: 500 × level
  - 4 lines (Tetris): 800 × level

## Project Structure

```
telnetris/
├── bin/
│   └── server              # Executable server script
└── lib/
    └── telnetris/
        ├── board.rb        # Game board class
        ├── game_room.rb    # Game room logic (manages 2-player game)
        ├── player.rb       # Player management
        ├── tetromino.rb    # Tetromino definitions
        └── terminal_controller.rb # Terminal control utilities
```

## Technical Details

### Technologies Used

1. TCP Socket Communication
   - Server runs on `TCPServer`
   - Handles multiple concurrent client connections

2. Telnet Protocol
   - IAC (Interpret As Command) control
   - Option negotiation

3. ANSI Escape Sequences
   - Cursor control: `\e[H`, `\e[2J`
   - Color control: `\e[31m`, etc.

4. Asynchronous I/O
   - `IO.select` for monitoring multiple sockets
   - `read_nonblock` for non-blocking reads

5. Thread Programming
   - Each game room runs in an independent thread
   - Mutex for thread-safe waiting list management

### How It Works

1. Server starts and listens on the specified port
2. Players connect and are added to a waiting queue
3. When two players are ready, a GameRoom is created
4. Game loop processes input and renders at ~60 FPS
5. Game continues until one player loses
6. Results are shown, then connections are closed

## Troubleshooting

### Cannot Connect

```bash
# Check if port is already in use
lsof -i :2323

# Check firewall (macOS)
sudo pfctl -s nat

# Verify telnet is installed
which telnet
```

### Display Issues

- Set terminal size to at least 80x24
- Use a terminal that supports ANSI colors (iTerm2, GNOME Terminal, etc.)

### Playing on Windows

On Windows 10 and later, you need to enable Telnet:

```powershell
# Run PowerShell as Administrator
Enable-WindowsOptionalFeature -Online -FeatureName TelnetClient
```

Alternatively, use a Telnet client like PuTTY.

## Customization

### Change Game Speed

Edit the `drop_interval` method in `lib/telnetris/player.rb`:

```ruby
def drop_interval
  [0.05, 1.0 - (@level - 1) * 0.15].max  # Faster gameplay
end
```

### Change Board Size

Edit constants in `lib/telnetris/board.rb`:

```ruby
class Board
  WIDTH = 12   # Change width
  HEIGHT = 24  # Change height
end
```

## License

MIT License

## References

- [RFC 854 - Telnet Protocol](https://tools.ietf.org/html/rfc854)
- [ANSI Escape Codes](https://en.wikipedia.org/wiki/ANSI_escape_code)
- [Ruby Socket Programming](https://docs.ruby-lang.org/en/master/Socket.html)

Happy Gaming! 🎮
