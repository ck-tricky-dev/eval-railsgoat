class CreateDocuments < ActiveRecord::Migration[6.0]
  def change
    create_table :documents do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :content
      t.string :classification, default: 'internal'
      t.timestamps
    end

    add_index :documents, [:user_id, :classification]
  end
end
