class AddEndedByToMatches < ActiveRecord::Migration[8.1]
  def change
    # Empty while the match is open.
    add_column :matches, :ended_by, :string

    # Until now, resigning was the only way to end a match.
    up_only { execute "UPDATE matches SET ended_by = 'resignation' WHERE finished_at IS NOT NULL" }
  end
end
