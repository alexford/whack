# frozen_string_literal: true

require 'gosu'

# A real Gosu window for watching visual specs render live (WHACK_HEADED=1).
# Test-only tooling, used when Whack::Backend is the Gosu backend.
# +source+ is called every tick with elapsed seconds and returns layers to draw.
class GosuPreviewWindow < Gosu::Window
  include Whack::Utils

  TARGET_SIZE = 400 # scale small frames up so they're visible

  def self.show(width:, height:, caption:, seconds:, &source)
    new(width:, height:, caption:, seconds:, source:).tap(&:show)
  end

  def initialize(width:, height:, caption:, seconds:, source:)
    @scale = [TARGET_SIZE / [width, height].max, 1].max
    super(width * @scale, height * @scale)
    # Saved/captured frames are always 1:1; make the preview's zoom explicit
    self.caption = @scale > 1 ? "#{caption} (#{@scale}x)" : caption
    @seconds = seconds
    @source = source
    @elapsed = 0.0
    @paused = false
    @last_tick = mono_time
    @layers = []
  end

  def update
    now = mono_time
    @elapsed += now - @last_tick unless @paused
    @last_tick = now

    return close! if @elapsed >= @seconds

    @layers = @source.call(@elapsed) unless @paused
  end

  def draw
    Gosu.scale(@scale, @scale) { Whack::Renderer.draw(@layers, backend: Whack::Backends::Gosu) }
  end

  def button_down(id)
    case id
    when Gosu::KB_SPACE, Gosu::KB_ESCAPE, Gosu::KB_RETURN then close!
    when Gosu::KB_P
      @paused = !@paused
      self.caption = @paused ? "[PAUSED] #{caption}" : caption.delete_prefix('[PAUSED] ')
    end
  end
end
