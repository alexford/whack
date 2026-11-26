# frozen_string_literal: true

module Whack
  # Draws a game's returned layers in order. Shared by real windows and
  # headless captures so tests exercise the same path as the game.
  module Renderer
    module_function

    def draw(layers, backend: Whack::Backend)
      Whack::Layer.from_layers(layers).each do |layer|
        layer.draw(backend:)
        backend.flush
      end
    end
  end
end
