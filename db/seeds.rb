# Seed the database with sample data for development/demo.
#
# Run with: bundle exec rake db:seed

checking = Account.create!(name: 'Checking Account')
savings  = Account.create!(name: 'Savings Account')

checking.transactions.create!(amount: 5000.00, kind: :deposit,    description: 'Initial deposit')
checking.transactions.create!(amount: 1200.00, kind: :withdrawal, description: 'Rent payment')
checking.transactions.create!(amount: 250.00,  kind: :withdrawal, description: 'Groceries')
checking.transactions.create!(amount: 3200.00, kind: :deposit,    description: 'Salary')

savings.transactions.create!(amount: 10000.00, kind: :deposit,    description: 'Opening deposit')
savings.transactions.create!(amount: 500.00,   kind: :deposit,    description: 'Monthly savings')

# Recalculate balances (in seed context, worker won't run)
checking.recalculate_balance!
savings.recalculate_balance!

puts "Seeded #{Account.count} accounts with #{Transaction.count} transactions."
