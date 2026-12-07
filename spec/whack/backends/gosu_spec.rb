# frozen_string_literal: true

require 'spec_helper'

# GL-free parts of the Gosu adapter
describe Whack::Backends::Gosu do
  describe '.key_name' do
    {
      Gosu::KB_LEFT => :left, Gosu::KB_A => :a, Gosu::KB_SPACE => :space,
      Gosu::KB_NUMPAD_1 => :numpad_1, Gosu::MS_LEFT => :mouse_left, Gosu::GP_BUTTON_0 => :gp_button_0
    }.each do |id, name|
      it "names Gosu button #{id} #{name.inspect}" do
        expect(described_class.key_name(id)).to eq name
      end
    end

    it 'names unknown ids' do
      expect(described_class.key_name(99_999).to_s).to eq 'unknown_99999'
    end
  end

  describe '.gosu_color' do
    it 'converts a Whack::Color to the same Gosu color' do
      color = described_class.gosu_color(Whack::Color.rgba(10, 20, 30, 40))
      expect([color.red, color.green, color.blue, color.alpha]).to eq [10, 20, 30, 40]
      expect(described_class.gosu_color(Whack::Color::GREEN)).to eq Gosu::Color::GREEN
    end

    it 'rejects colors that are not Whack::Colors' do
      expect { described_class.gosu_color(Gosu::Color::RED) }.to raise_error(Whack::ContractError, /Whack::Color/)
    end
  end
end
