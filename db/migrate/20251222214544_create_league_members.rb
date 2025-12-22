class CreateLeagueMembers < ActiveRecord::Migration[8.0]
  def change
    create_table :league_members do |t|
      t.references :league, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :joined_at, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :league_members, [:league_id, :user_id], unique: true
  end
end
