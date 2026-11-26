# frozen_string_literal: true

require 'gosu'

module Whack
  module Objects
    class Base
      # TODO: draw through the Whack::Backend contract instead of Gosu directly
      include ::Gosu

      attr_accessor :x, :y, :w, :h, :color

      def initialize(x, y, w, h, color = Color::WHITE)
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

      def draw
        # Should be overriden
        draw_rect(@x, @y, @w, @h, @color)
      end
    end
  end
end
