class CreateRounds < ActiveRecord::Migration[8.0]
  def change
    create_table :rounds do |t|
      t.references :league, null: false, foreign_key: true
      t.integer :round_number, null: false
      t.string :theme, null: false
      t.text :theme_description
      t.datetime :submission_start, null: false
      t.datetime :submission_end, null: false
      t.datetime :voting_start, null: false
      t.datetime :voting_end, null: false
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :rounds, [:league_id, :round_number], unique: true
    add_index :rounds, :status
  end
end
