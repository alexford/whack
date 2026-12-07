# frozen_string_literal: true

# Window runner on Gosu.
# Simple, single threaded: game is called once per update (60hz)

module Whack
  module Backends
    module Gosu
      class Runner < Whack::Runners::Base
        def run
          super
          window.show
        end

        def down_keys
          @window&.down_keys || []
        end

        private

        def window
          @window ||= Window.new(self)
        end

        class Window < ::Gosu::Window
          attr_reader :down_keys

          def initialize(runner)
            @runner = runner
            @down_keys = []
            super(runner.env[:window][:width], runner.env[:window][:height])
            self.caption = 'Whack Gosu' # TODO: config game name
          end

          def update
            runner.call_game!
          end

          def draw
            update_start = runner.mono_time

            Whack::Renderer.draw(runner.layers, backend: Whack::Backends::Gosu)

            # TODO: rename to draw time
            runner.record_update_time(runner.mono_time - update_start)

            runner.frame += 1
          end

          def button_down(id)
            @down_keys |= [Gosu.key_name(id)]
          end

          def button_up(id)
            @down_keys -= [Gosu.key_name(id)]
          end

          private

          attr_reader :runner
        end
      end
    end
  end
end
