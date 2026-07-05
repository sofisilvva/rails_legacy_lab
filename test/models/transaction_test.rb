require 'test_helper'

class TransactionTest < ActiveSupport::TestCase
  setup do
    @account = Account.create!(name: "Test Account")
  end

  test "valid transaction" do
    txn = Transaction.new(account: @account, amount: 100.0, kind: :deposit)
    assert txn.valid?, "Transaction should be valid with account, amount, and kind"
  end

  test "invalid without amount" do
    txn = Transaction.new(account: @account, amount: nil, kind: :deposit)
    refute txn.valid?
    assert_includes txn.errors[:amount], "can't be blank"
  end

  test "invalid with zero amount" do
    txn = Transaction.new(account: @account, amount: 0, kind: :deposit)
    refute txn.valid?
    assert_includes txn.errors[:amount], "must be greater than 0"
  end

  test "invalid with negative amount" do
    txn = Transaction.new(account: @account, amount: -50.0, kind: :deposit)
    refute txn.valid?
    assert_includes txn.errors[:amount], "must be greater than 0"
  end

  test "invalid without account" do
    txn = Transaction.new(account: nil, amount: 100.0, kind: :deposit)
    refute txn.valid?
    assert_includes txn.errors[:account], "can't be blank"
  end

  test "deposit enum" do
    txn = Transaction.create!(account: @account, amount: 100.0, kind: :deposit)
    assert txn.deposit?
    refute txn.withdrawal?
  end

  test "withdrawal enum" do
    txn = Transaction.create!(account: @account, amount: 50.0, kind: :withdrawal)
    assert txn.withdrawal?
    refute txn.deposit?
  end

  test "default kind is deposit" do
    txn = Transaction.new(account: @account, amount: 100.0)
    assert_equal "deposit", txn.kind
  end

  test "belongs to account" do
    txn = Transaction.create!(account: @account, amount: 100.0, kind: :deposit)
    assert_equal @account, txn.account
  end
end
