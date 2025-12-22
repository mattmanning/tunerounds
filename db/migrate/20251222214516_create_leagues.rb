class CreateLeagues < ActiveRecord::Migration[8.0]
  def change
    create_table :leagues do |t|
      t.string :name, null: false
      t.text :description
      t.references :admin, null: false, foreign_key: { to_table: :users }
      t.integer :privacy, null: false, default: 0
      t.integer :max_participants
      t.jsonb :points_config, default: { "1": 10, "2": 7, "3": 5, "4": 3, "5": 1 }
      t.string :invite_code
      t.boolean :allow_late_submissions, default: false

      t.timestamps
    end

    add_index :leagues, :invite_code, unique: true
    add_index :leagues, :privacy
  end
end
