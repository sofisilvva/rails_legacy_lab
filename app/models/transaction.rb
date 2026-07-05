class Transaction < ActiveRecord::Base
  belongs_to :account

  enum kind: { deposit: 0, withdrawal: 1 }

  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :account, presence: true

  after_create :enqueue_balance_recalculation

  private

  def enqueue_balance_recalculation
    BalanceRecalculationWorker.perform_async(account_id)
  end
end
