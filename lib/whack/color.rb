# frozen_string_literal: true

module Whack
  # Backend-agnostic RGBA color (0-255 channels). Backends convert it to their
  # own color type when drawing.
  Color = Data.define(:red, :green, :blue, :alpha) do
    def initialize(red:, green:, blue:, alpha: 255)
      super
    end

    def self.rgba(red, green, blue, alpha = 255)
      new(red:, green:, blue:, alpha:)
    end

    # Color.hex(0xff8800) or Color.hex(0xff8800, alpha: 128)
    def self.hex(rgb, alpha: 255)
      rgba((rgb >> 16) & 0xff, (rgb >> 8) & 0xff, rgb & 0xff, alpha)
    end

    def to_a
      [red, green, blue, alpha]
    end
  end

  class Color
    NONE = rgba(0, 0, 0, 0)
    BLACK = rgba(0, 0, 0)
    GRAY = rgba(128, 128, 128)
    WHITE = rgba(255, 255, 255)
    RED = rgba(255, 0, 0)
    GREEN = rgba(0, 255, 0)
    BLUE = rgba(0, 0, 255)
    YELLOW = rgba(255, 255, 0)
  end
end
