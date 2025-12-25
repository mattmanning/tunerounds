class AddLeaguePointsToLeagueMembers < ActiveRecord::Migration[8.0]
  def change
    add_column :league_members, :league_points, :integer, default: 0, null: false
  end
end
