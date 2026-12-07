# frozen_string_literal: true

module Whack
  module Objects
    class Text < Whack::Objects::Base
      attr_accessor :text, :size

      # TODO: more style options
      def initialize(x, y, text, size = 20, color = Whack::Color::WHITE)
        super(x, y, nil, nil, color)
        @text = text
        @size = size
      end

      def draw(backend)
        backend.draw_text(@text, @x, @y, size: @size, color: @color)
      end
    end
  end
end
