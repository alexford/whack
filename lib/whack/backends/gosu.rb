# frozen_string_literal: true

require 'gosu'

module Whack
  module Backends
    # Adapter implementing Whack's backend contract on top of Gosu.
    #
    # The contract (what the engine, runners and specs may call):
    #   translate(x, y) { ... }  - offset all drawing inside the block
    #   flush                    - finish drawing the current layer before the next
    #   fps                      - current frames per second
    #   capture(w, h) { ... }    - draw offscreen, returning a Whack::Frame
    #
    # NOTE: drawable objects still include ::Gosu directly for draw_rect/Font/Color.
    # Moving them onto this contract is follow-up work.
    module Gosu
      # Transitional: the backend's color type, until Whack has its own
      Color = ::Gosu::Color

      module_function

      def translate(x, y, &)
        ::Gosu.translate(x, y, &)
      end

      def flush
        ::Gosu.flush
      end

      def fps
        ::Gosu.fps
      end

      def capture(width, height, &)
        image = ::Gosu.render(width, height, &)
        Whack::Frame.new(image.width, image.height, image.to_blob, saver: ->(path) { image.save(path) })
      end
    end
  end
end
