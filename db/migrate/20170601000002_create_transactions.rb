class CreateTransactions < ActiveRecord::Migration
  def change
    create_table :transactions do |t|
      t.references :account, index: true, foreign_key: true, null: false
      t.decimal    :amount, precision: 15, scale: 2, null: false
      t.integer    :kind, default: 0, null: false
      t.string     :description

      t.timestamps null: false
    end
  end
end
