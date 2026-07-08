# frozen_string_literal: true
class CreateWebhooksAndApiTokens < ActiveRecord::Migration[7.0]
  def change
    create_table :webhooks do |t|
      t.references :user, null: false, foreign_key: true
      t.string :callback_url, null: false
      t.string :event_type, null: false
      t.boolean :active, default: true
      t.timestamps
    end

    create_table :api_tokens do |t|
      t.references :user, null: false, foreign_key: true
      t.string :token, null: false
      t.boolean :active, default: true
      t.timestamps
    end

    add_index :api_tokens, :token, unique: true
  end
end
