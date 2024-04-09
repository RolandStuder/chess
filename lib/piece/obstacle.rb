# frozen_string_literal: true

# An obstacle that just blocks
class Obstacle < Piece
  def initialize(color = :gray)
    super
  end

  def move_types
    []
  end

  def to_s
    "x"
  end

  def neutral?
    true
  end
end
