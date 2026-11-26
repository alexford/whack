# frozen_string_literal: true

require 'spec_helper'

describe Whack::Frame do
  # 2x2 frame: red, green / blue, transparent
  let(:rgba) { [255, 0, 0, 255, 0, 255, 0, 255, 0, 0, 255, 255, 0, 0, 0, 0].pack('C*') }
  let(:frame) { described_class.new(2, 2, rgba) }

  describe '#pixel' do
    it 'reads packed RGBA in row-major order' do
      expect(frame.pixel(0, 0)).to eq [255, 0, 0, 255]
      expect(frame.pixel(1, 0)).to eq [0, 255, 0, 255]
      expect(frame.pixel(0, 1)).to eq [0, 0, 255, 255]
    end

    it 'raises outside the frame' do
      expect { frame.pixel(2, 0) }.to raise_error(IndexError)
    end
  end

  it 'rejects data of the wrong size' do
    expect { described_class.new(3, 3, rgba) }.to raise_error(ArgumentError)
  end

  describe '#save' do
    it 'delegates to the backend-provided saver' do
      saved = []
      frame = described_class.new(2, 2, rgba, saver: ->(path) { saved << path })

      expect(frame.save('out.png')).to eq 'out.png'
      expect(saved).to eq ['out.png']
    end

    it 'raises without a saver' do
      expect { frame.save('out.png') }.to raise_error(NotImplementedError)
    end
  end
end
