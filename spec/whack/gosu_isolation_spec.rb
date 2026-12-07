# frozen_string_literal: true

require 'spec_helper'

# Only the Gosu adapter may know about Gosu, so backends stay swappable.
describe 'Gosu isolation' do # rubocop:disable RSpec/DescribeClass
  root = File.expand_path('../..', __dir__)
  # The adapter itself, and whack.rb where Whack::Backend is chosen
  allowed = %r{\Alib/whack/backends/gosu(\.rb\z|/)|\Alib/whack\.rb\z}

  it 'keeps Gosu references inside lib/whack/backends/gosu*' do
    files = Dir.chdir(root) { Dir['lib/**/*.rb'] + ['config.wu'] }
    offenders = files.grep_v(allowed).select { |f| File.read(File.join(root, f)).match?(/gosu/i) }

    expect(offenders).to be_empty
  end
end
