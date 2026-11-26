# frozen_string_literal: true

require 'spec_helper'

describe 'Layer ordering and offsets' do
  let(:red) { Whack::Backend::Color::RED }
  let(:blue) { Whack::Backend::Color::BLUE }
  let(:green) { Whack::Backend::Color::GREEN }
  let(:transparent) { [0, 0, 0, 0] }

  # Overlapping 40x40 squares: (10..50) and (30..70); overlap is (30..50)
  def back_square(color) = Whack::Objects::Rectangle.new(10, 10, 40, 40, color)
  def front_square(color) = Whack::Objects::Rectangle.new(30, 30, 40, 40, color)

  context 'with plain arrays' do
    it 'draws later layers over earlier ones' do
      frame = render_layers([[back_square(red)], [front_square(blue)]])

      expect(frame).to have_color_at(20, 20, red)   # red only
      expect(frame).to have_color_at(40, 40, blue)  # overlap: later wins
      expect(frame).to have_color_at(60, 60, blue)  # blue only
    end
  end

  context 'with explicit Whack::Layer orders' do
    it 'draws a high-order layer on top even when listed first' do
      overlay = Whack::Layer.new([front_square(green)], order: Whack::LAYER_ORDER_SYSTEM_OVERLAY)
      frame = render_layers([overlay, [back_square(red)], [back_square(blue)]])

      expect(frame).to have_color_at(40, 40, green)
      expect(frame).to have_color_at(20, 20, blue)
    end

    it 'draws a low-order layer underneath even when listed last' do
      background = Whack::Layer.new([front_square(green)], order: Whack::LAYER_ORDER_SUB_BACKGROUND)
      frame = render_layers([[back_square(red)], background])

      expect(frame).to have_color_at(40, 40, red)
      expect(frame).to have_color_at(60, 60, green)
    end
  end

  it 'skips empty layers' do
    frame = render_layers([[], [back_square(red)], Whack::Layer.new])

    expect(frame).to have_color_at(20, 20, red)
    expect(frame).to have_color_at(80, 80, transparent)
  end

  it 'translates a layer by its offset' do
    rect = Whack::Objects::Rectangle.new(0, 0, 10, 10, red)
    frame = render_layers([Whack::Layer.new([rect], offset: [20, 20])])

    expect(frame).to have_color_at(25, 25, red)
    expect(frame).to have_color_at(5, 5, transparent)
  end

  context 'with a whole game through Whack::Builder' do
    let(:app) do
      Whack::Builder.app do
        use Whack::Stats
        run(lambda do |env|
          # moves right 100px per second of game clock
          x = 100 + (env[:clock] * 100).round
          [{}, [[Whack::Objects::Rectangle.new(x, 150, 40, 40, Whack::Backend::Color::BLUE)]]]
        end)
      end
    end

    it 'renders the game layer under middleware at the given clock' do
      frame = render_game(app, clock: 0.5)

      expect(frame).to have_color_at(170, 170, blue)
      expect(frame).not_to have_color_at(120, 170, blue)
    end
  end
end
