module TerminalController
  CLEAR_SCREEN = "\e[2J"
  CLEAR_LINE = "\e[2K"
  MOVE_TO_HOME = "\e[H"
  HIDE_CURSOR = "\e[?25l"
  SHOW_CURSOR = "\e[?25h"
  SAVE_CURSOR = "\e[s"
  RESTORE_CURSOR = "\e[u"

  COLORS = {
    black: 30,
    red: 31,
    green: 32,
    yellow: 33,
    blue: 34,
    magenta: 35,
    cyan: 36,
    white: 37
  }.freeze

  BACKGROUNDS = {
    black: 40,
    red: 41,
    green: 42,
    yellow: 43,
    blue: 44,
    magenta: 45,
    cyan: 46,
    white: 47
  }.freeze

  def self.move_cursor(x, y)
    "\e[#{y};#{x}H"
  end

  def self.move_up(n = 1)
    "\e[#{n}A"
  end

  def self.move_down(n = 1)
    "\e[#{n}B"
  end

  def self.move_right(n = 1)
    "\e[#{n}C"
  end

  def self.move_left(n = 1)
    "\e[#{n}D"
  end

  def self.colorize(text, fg: :white, bg: nil, bold: false)
    codes = []
    codes << 1 if bold
    codes << COLORS[fg] if fg && COLORS[fg]
    codes << BACKGROUNDS[bg] if bg && BACKGROUNDS[bg]

    return text if codes.empty?

    "\e[#{codes.join(';')}m#{text}\e[0m"
  end

  def self.color_256(text, fg: nil, bg: nil)
    codes = []
    codes << "38;5;#{fg}" if fg
    codes << "48;5;#{bg}" if bg

    return text if codes.empty?

    "\e[#{codes.join(';')}m#{text}\e[0m"
  end
end
