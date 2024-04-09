# frozen_string_literal: true

require "minitest/autorun"

class Piece
  class ObstacleTest < Minitest::Test
    def test_obstacle_blocks_horizontal_movement
      board = Board.new
      board.place(Rook.new(:black), "A8")
      board.place(Obstacle.new, "A6")

      assert board.legal_target_positions_for("A8").include?(Position.parse("A7"))
      assert !board.legal_target_positions_for("A8").include?(Position.parse("A6"))
      assert !board.legal_target_positions_for("A8").include?(Position.parse("A5"))
    end

    def test_cannot_diagonal_capture_a_piece
      board = Board.new
      board.place(Pawn.new(:black), "A7")
      board.place(Obstacle.new, "B6")

      assert !board.legal_target_positions_for("A7").include?(Position.parse("B6"))
    end

    def test_cannot_diagonal_capture_a_obstacle
      board = Board.new
      board.place(Knight.new(:black), "B8")
      board.place(Obstacle.new, "C6")

      assert !board.legal_target_positions_for("B8").include?(Position.parse("C6"))
    end

    def test_cannot_one_down_on_an_obstacle
      board = Board.new
      board.place(Pawn.new(:black), "A7")
      board.place(Obstacle.new, "A6")

      assert !board.legal_target_positions_for("A7").include?(Position.parse("A6"))
    end

    def test_black_king_can_castles
      board = Board.from_fen("r3kbnr/8/8/8/8/8/8/K7 w KQkq - 0 1")
      board.place(Obstacle.new, "C8")
      assert_kind_of King, board.get("E8").piece
      assert !board.legal_target_positions_for("E8").include?(Position.parse("C8"))
    end
  end
end
