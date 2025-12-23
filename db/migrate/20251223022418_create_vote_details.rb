class CreateVoteDetails < ActiveRecord::Migration[8.0]
  def change
    create_table :vote_details do |t|
      t.references :vote, null: false, foreign_key: true
      t.references :submission, null: false, foreign_key: true
      t.integer :points
      t.integer :rank

      t.timestamps
    end

    add_index :vote_details, [:vote_id, :submission_id], unique: true
  end
end
