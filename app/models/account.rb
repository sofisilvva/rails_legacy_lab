class Account < ActiveRecord::Base
  has_many :transactions, dependent: :destroy

  validates :name, presence: true
  validates :balance, numericality: true

  # Recalculate balance from the sum of all associated transactions.
  # Deposits add to balance, withdrawals subtract.
  def recalculate_balance!
    new_balance = transactions.reload.inject(0.0) do |sum, txn|
      case txn.kind
      when 'deposit'
        sum + txn.amount.to_f
      when 'withdrawal'
        sum - txn.amount.to_f
      else
        sum
      end
    end
    update!(balance: new_balance)
  end
end
