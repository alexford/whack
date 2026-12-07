# frozen_string_literal: true

module Whack
  # Raised when a game or object breaks Whack's contract (e.g. a drawable without
  # draw(backend), or a color that isn't a Whack::Color). Unlike other draw errors,
  # these are never swallowed, so API changes fail loudly.
  class ContractError < StandardError; end
end
