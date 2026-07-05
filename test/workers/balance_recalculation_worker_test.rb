require 'test_helper'

class BalanceRecalculationWorkerTest < ActiveSupport::TestCase
  setup do
    @account = Account.create!(name: "Worker Test Account")
  end

  test "creating a transaction enqueues a BalanceRecalculationWorker job" do
    assert_equal 0, BalanceRecalculationWorker.jobs.size

    Transaction.create!(account: @account, amount: 100.0, kind: :deposit)

    assert_equal 1, BalanceRecalculationWorker.jobs.size
    assert_equal @account.id, BalanceRecalculationWorker.jobs.last['args'].first
  end

  test "worker recalculates account balance correctly" do
    Transaction.create!(account: @account, amount: 500.0,  kind: :deposit, description: "Paycheck")
    Transaction.create!(account: @account, amount: 150.0,  kind: :withdrawal, description: "Bills")
    BalanceRecalculationWorker.clear

    # Execute the worker directly
    worker = BalanceRecalculationWorker.new
    worker.perform(@account.id)

    @account.reload
    # 500 - 150 = 350
    assert_equal 350.0, @account.balance.to_f
  end

  test "draining the queue processes all pending jobs" do
    Transaction.create!(account: @account, amount: 1000.0, kind: :deposit)
    Transaction.create!(account: @account, amount: 250.0,  kind: :withdrawal)

    # Two transactions created → two jobs enqueued
    assert_equal 2, BalanceRecalculationWorker.jobs.size

    # Drain processes all jobs
    BalanceRecalculationWorker.drain

    @account.reload
    # 1000 - 250 = 750
    assert_equal 750.0, @account.balance.to_f
  end

  test "worker handles multiple sequential recalculations" do
    Transaction.create!(account: @account, amount: 100.0, kind: :deposit)
    BalanceRecalculationWorker.drain
    @account.reload
    assert_equal 100.0, @account.balance.to_f

    Transaction.create!(account: @account, amount: 30.0, kind: :withdrawal)
    BalanceRecalculationWorker.drain
    @account.reload
    assert_equal 70.0, @account.balance.to_f
  end
end
