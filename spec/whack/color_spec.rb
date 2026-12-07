# frozen_string_literal: true

require 'spec_helper'

describe Whack::Color do
  it 'defaults alpha to opaque' do
    expect(described_class.rgba(1, 2, 3).to_a).to eq [1, 2, 3, 255]
  end

  it 'builds from hex' do
    expect(described_class.hex(0xff8800, alpha: 128).to_a).to eq [255, 136, 0, 128]
  end

  it 'compares by value' do
    expect(described_class.rgba(0, 255, 0)).to eq described_class::GREEN
  end
end
