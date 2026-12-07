# frozen_string_literal: true

require 'gosu'

module Whack
  module Backends
    # Adapter implementing Whack's backend contract on top of Gosu. This file and
    # backends/gosu/ are the only places allowed to reference the Gosu gem.
    #
    # The contract (what the engine, runners, objects and specs may call):
    #   translate(x, y) { ... }                    - offset all drawing inside the block
    #   flush                                      - finish the current layer before the next
    #   fps                                        - current frames per second
    #   capture(w, h) { ... }                      - draw offscreen, returning a Whack::Frame
    #   draw_rect(x, y, w, h, color)               - filled rectangle (color is a Whack::Color)
    #   draw_text(text, x, y, size:, color:)       - text with its top-left at x, y
    #   Runner                                     - window runner class (a Whack::Runners::Base)
    #
    # Input: runners report held keys as Symbols (:left, :a, :space, :mouse_left, ...).
    module Gosu
      # Button constants (KB_*, MS_*, GP_*) as Whack key names. Axes aren't buttons
      # and share ids with keys, so they're left out.
      KEY_NAMES = ::Gosu.constants.grep(/\A(KB|MS|GP)_/).grep_v(/AXIS/).to_h do |const|
        name = const.to_s.downcase.sub(/\Akb_/, '').sub(/\Ams_/, 'mouse_')
        [::Gosu.const_get(const), name.to_sym]
      end.freeze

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

      def draw_rect(x, y, w, h, color)
        ::Gosu.draw_rect(x, y, w, h, gosu_color(color))
      end

      def draw_text(text, x, y, size:, color:)
        font(size).draw_text(text, x, y, 0, 1, 1, gosu_color(color))
      end

      def key_name(id)
        KEY_NAMES.fetch(id) { :"unknown_#{id}" }
      end

      def gosu_color(color)
        raise Whack::ContractError, "expected a Whack::Color, got #{color.inspect}" unless color.is_a?(Whack::Color)

        ::Gosu::Color.rgba(*color.to_a)
      end

      def font(size)
        (@fonts ||= {})[size] ||= ::Gosu::Font.new(size)
      end
    end
  end
end
