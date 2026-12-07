# frozen_string_literal: true

module Whack
  module Objects
    # Drawables implement #draw(backend), drawing only through the backend contract
    # (see Whack::Backend) so they work with any backend.
    class Base
      attr_accessor :x, :y, :w, :h, :color

      def initialize(x, y, w, h, color = Whack::Color::WHITE)
        @x = x
        @y = y
        @w = w
        @h = h
        @color = color
      end

      def position=(args)
        @x, @y = args
      end

      def position
        [@x, @y]
      end

      def size=(size)
        @w = @h = size
      end

      def dimensions=(args)
        @w, @h = args
      end

      def dimensions
        [@w, @h]
      end

      def draw(backend)
        # Should be overriden
        backend.draw_rect(@x, @y, @w, @h, @color)
      end
    end
  end
end
