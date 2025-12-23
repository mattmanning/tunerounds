class CreateSubmissions < ActiveRecord::Migration[8.0]
  def change
    create_table :submissions do |t|
      t.references :round, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :song_url
      t.integer :source_type, null: false
      t.string :title, null: false
      t.string :artist, null: false
      t.string :album
      t.string :album_art_url
      t.text :personal_note
      t.datetime :submitted_at, null: false
      t.jsonb :metadata, default: {}

      t.timestamps
    end

    add_index :submissions, [:round_id, :user_id], unique: true
    add_index :submissions, :source_type
  end
end
