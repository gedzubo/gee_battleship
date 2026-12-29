class CreateInvitations < ActiveRecord::Migration[8.1]
  def change
    create_table :invitations do |t|
      t.references :inviter, null: false, foreign_key: { to_table: :users }, index: false
      t.references :invitee, null: false, foreign_key: { to_table: :users }

      t.timestamps
      t.index [ :inviter_id, :invitee_id ], unique: true
    end
  end
end
