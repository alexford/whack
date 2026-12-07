# frozen_string_literal: true

require 'spec_helper'

describe Whack::Objects do
  let(:backend) { RecordingBackend.new }

  describe Whack::Objects::Rectangle do
    it 'draws a rect in its color through the backend' do
      described_class.new(1, 2, 30, 40, Whack::Color::RED).draw(backend)
      expect(backend.calls).to eq [[:rect, 1, 2, 30, 40, Whack::Color::RED]]
    end

    it 'defaults to white' do
      expect(described_class.new(0, 0, 1, 1).color).to eq Whack::Color::WHITE
    end
  end

  describe Whack::Objects::Text do
    it 'draws text with its size and color through the backend' do
      described_class.new(5, 6, 'hi', 32, Whack::Color::YELLOW).draw(backend)
      expect(backend.calls).to eq [[:text, 'hi', 5, 6, 32, Whack::Color::YELLOW]]
    end
  end

  describe Whack::Objects::RectangleVectors do
    it 'draws a blue trail at the last position, then itself' do
      rect = described_class.new(0, 0, 10, 10, Whack::Color::RED)
      rect.position = [5, 5]
      rect.draw(backend)

      expect(backend.calls).to eq [[:rect, 0, 0, 10, 10, Whack::Color::BLUE], [:rect, 5, 5, 10, 10, Whack::Color::RED]]
    end
  end

  it 'draws inside a layer at the layer offset' do
    layer = Whack::Layer.new([Whack::Objects::Rectangle.new(1, 1, 2, 2)], offset: [10, 20])
    Whack::Renderer.draw([layer], backend:)

    expect(backend.calls).to eq [[:rect, 11, 21, 2, 2, Whack::Color::WHITE], [:flush]]
  end
end
