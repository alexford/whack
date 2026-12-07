# frozen_string_literal: true

# A GL-free backend that records draw calls instead of drawing. Implements the
# drawing side of the backend contract, so objects and layers can be unit tested
# (and it shows the contract is enough to draw them).
class RecordingBackend
  attr_reader :calls

  def initialize
    @calls = []
    @offset = [0, 0]
  end

  def translate(x, y)
    previous = @offset
    @offset = [previous[0] + x, previous[1] + y]
    yield
  ensure
    @offset = previous
  end

  def flush
    @calls << [:flush]
  end

  def fps
    0
  end

  def capture(_width, _height)
    raise NotImplementedError, 'RecordingBackend does not render pixels'
  end

  def draw_rect(x, y, w, h, color)
    @calls << [:rect, x + @offset[0], y + @offset[1], w, h, color]
  end

  def draw_text(text, x, y, size:, color:)
    @calls << [:text, text, x + @offset[0], y + @offset[1], size, color]
  end
end
