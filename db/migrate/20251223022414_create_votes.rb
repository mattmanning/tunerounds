class CreateVotes < ActiveRecord::Migration[8.0]
  def change
    create_table :votes do |t|
      t.references :round, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :submitted_at, null: false

      t.timestamps
    end

    add_index :votes, [:round_id, :user_id], unique: true
  end
end
