class AccountsController < ApplicationController
  def index
    @accounts = Account.all
  end

  def show
    @account = Account.find(params[:id])
    @transactions = @account.transactions.order(created_at: :desc)
  end
end
