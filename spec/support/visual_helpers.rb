# frozen_string_literal: true

require 'fileutils'

# Helpers for :visual specs, which render real frames offscreen and probe pixels.
#
# Assertions always run against an offscreen Whack::Frame. With WHACK_HEADED=1,
# each render is also shown live in a preview window first (for watching only;
# currently only the Gosu backend has one).
#   WHACK_HEADED_SECONDS - how long each preview stays open (default 0.5)
#   Space/Esc/Enter skips to the next example, P pauses.
module VisualHelpers
  FAILURE_DIR = File.expand_path('../../tmp/visual_failures', __dir__)

  def self.headed?
    %w[1 true yes].include?(ENV.fetch('WHACK_HEADED', '').downcase)
  end

  def self.headed_seconds
    Float(ENV.fetch('WHACK_HEADED_SECONDS', '0.5'))
  end

  def self.warn_no_preview(backend)
    @warn_no_preview ||= warn("WHACK_HEADED: no preview window for #{backend}, skipping") || true
  end

  # Normalize an expected color (Array, Whack::Color, ...) into [r, g, b, a]
  def self.rgba(color)
    return color.to_a if color.is_a?(Array)
    return [color.red, color.green, color.blue, color.alpha] if color.respond_to?(:red)

    raise ArgumentError, "don't know how to compare color #{color.inspect}"
  end

  # Render a list of layers (as a game would return them) to a Whack::Frame
  def render_layers(layers, width: 100, height: 100, backend: Whack::Backend)
    preview(width, height, backend) { layers } if VisualHelpers.headed?

    backend.capture(width, height) { Whack::Renderer.draw(layers, backend:) }
  end

  # Run a whole game (e.g. from Whack::Builder.app) headlessly and render the
  # frame at +clock+ with +keys+ held. In headed mode the game first runs live.
  # +frame+ options (clock:, keys:) are passed to Runners::Headless#render_frame.
  def render_game(app, width: 320, height: 240, backend: Whack::Backend, **frame)
    env = { environment: 'test', window: { width:, height: } }

    if VisualHelpers.headed?
      live = Whack::Runners::Headless.new(app, env, backend:)
      preview(width, height, backend) { |elapsed| live.step(clock: elapsed, keys: frame.fetch(:keys, [])).layers }
    end

    Whack::Runners::Headless.new(app, env, backend:).render_frame(**frame)
  end

  private

  def preview(width, height, backend, &)
    return VisualHelpers.warn_no_preview(backend) unless backend == Whack::Backends::Gosu

    GosuPreviewWindow.show(
      width:, height:,
      caption: RSpec.current_example&.full_description || 'Whack visual spec',
      seconds: VisualHelpers.headed_seconds, &
    )
  end
end

# expect(frame).to have_color_at(x, y, Whack::Color::RED)  # or [255, 0, 0, 255]
#
# On failure, the frame is saved as a PNG under tmp/visual_failures/ and the
# path is included in the message.
RSpec::Matchers.define :have_color_at do |x, y, color|
  match do |frame|
    @expected_rgba = VisualHelpers.rgba(color)
    @actual_rgba = frame.pixel(x, y)
    @actual_rgba == @expected_rgba
  end

  failure_message do |frame|
    "expected pixel (#{x}, #{y}) to be #{@expected_rgba.inspect} but was #{@actual_rgba.inspect}" \
      "#{saved_frame_note(frame)}"
  end

  failure_message_when_negated do |frame|
    "expected pixel (#{x}, #{y}) not to be #{@expected_rgba.inspect}#{saved_frame_note(frame)}"
  end

  def saved_frame_note(frame)
    name = (RSpec.current_example&.full_description || 'frame').gsub(/[^\w-]+/, '_')[0, 120]
    FileUtils.mkdir_p(VisualHelpers::FAILURE_DIR)
    path = frame.save(File.join(VisualHelpers::FAILURE_DIR, "#{name}.png"))
    "\n  rendered frame saved to #{path}"
  rescue StandardError => e
    "\n  (could not save rendered frame: #{e.message})"
  end
end
