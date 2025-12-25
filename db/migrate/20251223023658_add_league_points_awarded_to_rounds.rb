class AddLeaguePointsAwardedToRounds < ActiveRecord::Migration[8.0]
  def change
    add_column :rounds, :league_points_awarded, :boolean, default: false, null: false
  end
end
