# frozen_string_literal: true

module Whack
  # A captured, backend-agnostic image of one rendered frame.
  #
  # Backends produce Frames from Backend.capture. Pixel data is packed RGBA,
  # 8 bits per channel, row-major from the top-left corner.
  class Frame
    BYTES_PER_PIXEL = 4

    attr_reader :width, :height, :rgba

    # +saver+ is a callable taking a path, provided by the backend so that
    # file encoding (PNG etc.) stays the backend's problem.
    def initialize(width, height, rgba, saver: nil)
      expected = width * height * BYTES_PER_PIXEL
      raise ArgumentError, "expected #{expected} bytes of RGBA, got #{rgba.bytesize}" if rgba.bytesize != expected

      @width = width
      @height = height
      @rgba = rgba.b
      @saver = saver
    end

    # Returns [r, g, b, a] for the pixel at (x, y)
    def pixel(x, y)
      raise IndexError, "(#{x}, #{y}) is outside #{width}x#{height} frame" unless in_bounds?(x, y)

      @rgba.byteslice(((y * width) + x) * BYTES_PER_PIXEL, BYTES_PER_PIXEL).bytes
    end

    def in_bounds?(x, y)
      x.between?(0, width - 1) && y.between?(0, height - 1)
    end

    def save(path)
      raise NotImplementedError, 'this Frame has no saver' unless @saver

      @saver.call(path)
      path
    end
  end
end
