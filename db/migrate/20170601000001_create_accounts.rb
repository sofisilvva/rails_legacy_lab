class CreateAccounts < ActiveRecord::Migration
  def change
    create_table :accounts do |t|
      t.string  :name, null: false
      t.decimal :balance, precision: 15, scale: 2, default: 0.0, null: false

      t.timestamps null: false
    end
  end
end
