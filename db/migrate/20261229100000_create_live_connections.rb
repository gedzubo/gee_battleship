class CreateLiveConnections < ActiveRecord::Migration[8.1]
  def change
    create_table :live_connections, id: :string do |t|
      t.references :session, null: false, foreign_key: true
      t.datetime :expires_at, null: false, index: true
    end
  end
end
