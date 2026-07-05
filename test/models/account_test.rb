require 'test_helper'

class AccountTest < ActiveSupport::TestCase
  test "valid account with name" do
    account = Account.new(name: "Test Account")
    assert account.valid?, "Account should be valid with a name"
  end

  test "invalid without name" do
    account = Account.new(name: nil)
    refute account.valid?, "Account should be invalid without a name"
    assert_includes account.errors[:name], "can't be blank"
  end

  test "invalid with non-numeric balance" do
    account = Account.new(name: "Test", balance: "not_a_number")
    refute account.valid?, "Account should be invalid with non-numeric balance"
    assert_includes account.errors[:balance], "is not a number"
  end

  test "default balance is zero" do
    account = Account.create!(name: "Fresh Account")
    assert_equal 0.0, account.balance.to_f
  end

  test "recalculate_balance! sums deposits and subtracts withdrawals" do
    account = Account.create!(name: "Recalc Test")

    # Create transactions directly (bypassing after_commit to avoid Sidekiq noise)
    Transaction.create!(account: account, amount: 1000.00, kind: :deposit,    description: "Deposit 1")
    Transaction.create!(account: account, amount: 500.00,  kind: :deposit,    description: "Deposit 2")
    Transaction.create!(account: account, amount: 200.00,  kind: :withdrawal, description: "Withdrawal 1")

    account.recalculate_balance!
    account.reload

    # 1000 + 500 - 200 = 1300
    assert_equal 1300.00, account.balance.to_f
  end

  test "recalculate_balance! with no transactions sets balance to zero" do
    account = Account.create!(name: "Empty Account", balance: 999.00)
    account.recalculate_balance!
    account.reload

    assert_equal 0.0, account.balance.to_f
  end

  test "has many transactions" do
    account = Account.create!(name: "Assoc Test")
    Transaction.create!(account: account, amount: 100.0, kind: :deposit)
    Transaction.create!(account: account, amount: 50.0,  kind: :withdrawal)

    assert_equal 2, account.transactions.count
  end
end
