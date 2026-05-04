class CreateResponseTemplates < ActiveRecord::Migration[8.1]
  def change
    create_table :response_templates do |t|
      t.string :name, null: false
      t.text :body, null: false
      t.string :trigger_keywords, array: true, default: []
      t.boolean :active, default: true
      t.boolean :ai_enhanced, default: false
      t.integer :use_count, default: 0
      t.references :user, null: false, foreign_key: true
      t.timestamps
    end
    add_index :response_templates, :active
    add_index :response_templates, :trigger_keywords, using: :gin
  end
end
