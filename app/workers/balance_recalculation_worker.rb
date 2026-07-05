class BalanceRecalculationWorker
  include Sidekiq::Worker
  sidekiq_options queue: :default, retry: 3

  def perform(account_id)
    account = Account.find(account_id)
    account.recalculate_balance!
  end
end
