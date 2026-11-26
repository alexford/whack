# frozen_string_literal: true

require_relative 'base'

module Whack
  module Runners
    # Runs a game without a window: call it for a given clock/input, then
    # capture the rendered frame via the backend.
    class Headless < Whack::Runners::Base
      DEFAULT_WINDOW = { width: 640, height: 480 }.freeze

      attr_reader :backend

      def initialize(game, base_env = {}, backend: Whack::Backend)
        super(game, { window: DEFAULT_WINDOW }.merge(base_env))
        @backend = backend
        @keys = []
      end

      def width = @base_env[:window][:width]
      def height = @base_env[:window][:height]

      def down_keys
        @keys
      end

      # Call the game once as if +clock+ seconds had elapsed with +keys+ held
      def step(clock: 0, keys: [])
        @keys = keys
        call_game!(clock:)
        self
      end

      # Render the layers from the most recent step to a Whack::Frame
      def capture
        backend.capture(width, height) { Whack::Renderer.draw(layers, backend:) }
      end

      def render_frame(clock: 0, keys: [])
        step(clock:, keys:).capture
      end
    end
  end
end
