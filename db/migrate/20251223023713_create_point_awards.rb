class CreatePointAwards < ActiveRecord::Migration[8.0]
  def change
    create_table :point_awards do |t|
      t.references :league_member, null: false, foreign_key: true
      t.references :round, null: false, foreign_key: true
      t.integer :points, null: false
      t.integer :placement, null: false

      t.timestamps
    end

    add_index :point_awards, [:league_member_id, :round_id], unique: true
  end
end
