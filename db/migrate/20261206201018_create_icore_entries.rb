class CreateIcoreEntries < ActiveRecord::Migration[8.1]
  def change
    create_table :icore_entries do |t|
      t.string :source, null: false
      t.string :title, null: false
      t.string :normalized_title, null: false
      t.string :acronym
      t.string :acronym_key
      t.string :rank, null: false
      t.integer :external_id
      t.string :dblp_url
      t.timestamps
    end
    add_index :icore_entries, %i[source title], unique: true
    add_index :icore_entries, %i[source normalized_title]
    add_index :icore_entries, %i[source acronym_key]

    add_column :conferences, :acronym, :string
    add_reference :conferences, :icore_entry, foreign_key: true
    add_column :conferences, :icore_checked_at, :datetime
  end
end
