# frozen_string_literal: true

require 'rake/testtask'

Rake::TestTask.new do |t|
  t.libs << "test"
  t.test_files = FileList['test/**/*.rb']
  t.verbose = true
end

desc "Add visual board comments above Board.from_fen calls"
task :add_board_visuals do
  require_relative 'chess'
  require_relative 'lib/plain_display'

  puts "Scanning test files for Board.from_fen() calls..."

  # Find all Ruby test files recursively in the test directory
  test_files = Dir.glob('test/**/*.rb')
  puts "Found #{test_files.length} test files to process"

  test_files.each do |file_path|
    content = File.read(file_path)
    modified = false
    lines = content.lines

    # Process lines in reverse order to maintain correct line numbers
    # when inserting new content (since insertions shift line numbers down)
    (lines.length - 1).downto(0) do |i|
      line = lines[i]

      # Look for Board.from_fen calls using regex
      # Matches: Board.from_fen("...") or Board.from_fen('...')
      # Captures the FEN string in group $1
      if line.match(/Board\.from_fen\(["']([^"']+)["']\)/)
        fen_string = $1

        # Check for and remove any existing visual comments above this FEN call
        # Look up to 20 lines above for existing visual comments
        comment_start = nil
        comment_end = nil

        (i - 1).downto([i - 20, 0].max) do |j|
          line_content = lines[j]&.strip

          # Look for any line that contains "Visual board:" to catch all variations
          if line_content&.include?('Visual board:')
            comment_start = j
          elsif line_content&.include?('A B C D E F G H') || line_content&.include?('A  B  C  D  E  F  G  H')
            comment_start = j if comment_start.nil?
          end

          # If we found a visual comment, find where it starts (go up to find the topmost related comment)
          if comment_start
            # Look backwards from comment_start to find the actual beginning
            (comment_start - 1).downto([i - 20, 0].max) do |k|
              prev_line = lines[k]&.strip
              # If this line is also a visual comment or contains visual board elements, include it
              if prev_line&.include?('Visual board:') ||
                 prev_line&.include?('A B C D E F G H') ||
                 prev_line&.include?('A  B  C  D  E  F  G  H') ||
                 (prev_line&.start_with?('#') && (prev_line.include?('♔') || prev_line.include?('♛') || prev_line.include?('♙') || prev_line.include?('♟') || prev_line.include?('·')))
                comment_start = k
              else
                break
              end
            end

            # Find where the comment block ends
            (comment_start).upto(i - 1) do |k|
              next_line = lines[k]&.strip
              # Stop when we hit a non-comment line or an empty comment that's followed by non-visual content
              if !next_line&.start_with?('#')
                comment_end = k - 1
                break
              elsif next_line == '#' && lines[k + 1] && !lines[k + 1].strip.start_with?('#')
                comment_end = k
                break
              end
            end
            comment_end = i - 1 if comment_end.nil? # Default to line before FEN call
            break
          end
        end

        # Remove existing visual comments if found
        if comment_start && comment_end
          # Remove the old comment block
          lines.slice!(comment_start..comment_end)
          # Adjust our current index since we removed lines
          i -= (comment_end - comment_start + 1)
          modified = true
          puts "Removed outdated visual comment from #{file_path}:#{comment_start + 1}-#{comment_end + 1}"
        end

        begin
          # Generate the visual board representation
          # 1. Parse the FEN string into a Board object
          board = Board.from_fen(fen_string)

          # 2. Use PlainDisplay to create clean ASCII representation
          visual_lines = PlainDisplay.new(board).board

          # 3. Create a comment block with same indentation as the FEN call
          # Extract the indentation from the current line
          line_indentation = line.match(/^(\s*)/)[1]

          comment_block = []
          comment_block << "#{line_indentation}# Visual board:\n"
          visual_lines.each do |visual_line|
            comment_block << "#{line_indentation}# #{visual_line}\n"
          end
          comment_block << "#{line_indentation}#\n"  # Empty comment line for spacing

          # 4. Insert the comment block before the Board.from_fen line
          lines.insert(i, *comment_block)
          modified = true

          puts "Added visual to #{file_path}:#{i + 1}"
        rescue => e
          # Handle any errors in FEN parsing or board creation
          puts "Error processing FEN '#{fen_string}' in #{file_path}:#{i + 1}: #{e.message}"
        end
      end
    end

    # Write the modified content back to the file if changes were made
    if modified
      File.write(file_path, lines.join)
      puts "Updated #{file_path}"
    end
  end

  puts "Finished adding board visuals"
  puts ""
  puts "Visual board comments have been added above Board.from_fen() calls."
  puts "The comments show:"
  puts "- Unicode chess pieces: ♛♜♝♞♚♟ (black) and ♕♖♗♘♔♙ (white)"
  puts "- Centered dots (·) for empty squares"
  puts "- Column headers (A-H) and rank numbers (1-8)"
  puts ""
  puts "This task is safe to run multiple times - it won't add duplicate comments."
end
