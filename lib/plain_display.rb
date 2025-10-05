# frozen_string_literal: true

# PlainDisplay renders chess boards as clean ASCII suitable for code comments.
#
# This class provides a clean alternative to the main Display class, which uses
# ANSI color codes that look messy in code editors. PlainDisplay generates
# visual board representations using Unicode chess pieces and centered dots,
# perfect for adding as comments above Board.from_fen() calls in tests.
#
# Example usage:
#   board = Board.from_fen("rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1")
#   puts PlainDisplay.new(board).board
#
# Output:
#     A B C D E F G H
#   8 ♖ ♘ ♗ ♕ ♔ ♗ ♘ ♖
#   7 ♙ ♙ ♙ ♙ ♙ ♙ ♙ ♙
#   6 · · · · · · · ·
#   5 · · · · · · · ·
#   4 · · · · · · · ·
#   3 · · · · · · · ·
#   2 ♟ ♟ ♟ ♟ ♟ ♟ ♟ ♟
#   1 ♜ ♞ ♝ ♛ ♚ ♝ ♞ ♜
#
# Visual legend:
# - Black pieces: ♛ ♜ ♝ ♞ ♚ ♟ (Queen, Rook, Bishop, Knight, King, Pawn)
# - White pieces: ♕ ♖ ♗ ♘ ♔ ♙ (Queen, Rook, Bishop, Knight, King, Pawn)
# - Empty squares: · (centered dot)
class PlainDisplay
  def initialize(board)
    @board = board
  end

  # Returns an array of strings representing the chess board visually.
  # Each string is a row of the board, with the first element being
  # column headers (A-H) and subsequent elements being ranks 8-1.
  def board
    # Convert board squares into visual representation
    # Board.squares returns 64 squares in row-major order (A1, B1, ..., H8)
    # We slice into ranks of 8 and map each square to its visual symbol
    ranks = @board.squares.each_slice(8).to_a.map do |rank|
      rank.map { |square| piece_symbol(square) }.join(" ")
    end

    # Add rank numbers (8, 7, 6, ..., 1) to the left of each rank
    # Note: squares are stored A1-H8 but we display from rank 8 down to 1
    ranks.map!.with_index(0) do |rank, index|
      "#{8 - index} #{rank}"
    end

    # Add column headers (A B C D E F G H) at the top
    ranks.unshift("  #{('A'..'H').to_a.join(' ')}")
    ranks
  end

  private

  # Returns the visual symbol for a square (either a piece or empty square marker)
  def piece_symbol(square)
    if square.empty?
      "·"  # Unicode centered dot (U+00B7) for empty squares
    else
      ascii_piece(square.piece)
    end
  end

  # Returns the Unicode chess symbol for a piece
  # The piece's to_s method already provides the correct Unicode symbols:
  # - Black pieces: ♛ ♜ ♝ ♞ ♚ ♟
  # - White pieces: ♕ ♖ ♗ ♘ ♔ ♙
  def ascii_piece(piece)
    piece.to_s
  end
end