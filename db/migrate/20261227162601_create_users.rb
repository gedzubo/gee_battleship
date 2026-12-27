class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      # NOCASE makes the unique index and every lookup ignore case.
      t.string :username, null: false, collation: "NOCASE"
      t.string :password_digest, null: false

      t.timestamps
    end
    add_index :users, :username, unique: true
  end
end
