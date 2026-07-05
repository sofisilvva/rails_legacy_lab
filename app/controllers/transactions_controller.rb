class TransactionsController < ApplicationController
  def create
    @account = Account.find(params[:account_id])
    @transaction = @account.transactions.new(transaction_params)

    if @transaction.save
      flash[:notice] = "Transaction created! Balance recalculation worker has been enqueued."
    else
      flash[:alert] = "Error creating transaction: #{@transaction.errors.full_messages.join(', ')}"
    end
    redirect_to account_path(@account)
  end

  private

  def transaction_params
    params.require(:transaction).permit(:amount, :kind, :description)
  end
end
