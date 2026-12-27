class BankAccount {
  final String _accountNumber;
  String _accountHolder;
  double _balance;

  BankAccount(this._accountNumber, this._accountHolder, this._balance);

  String get accountNumber => _accountNumber;
  String get accountHolder => _accountHolder;
  double get balance => _balance;

  set accountHolder(String newName) {
    if (newName.trim().isEmpty) {
      print('Error: Account holder name cannot be empty.');
      return;
    }
    _accountHolder = newName;
  }

  bool deposit(double amount) {
    if (amount <= 0) {
      print('Error: Deposit amount must be greater than zero.');
      return false;
    }
    _balance += amount;
    print('Deposited $amount into $_accountNumber. New balance: $_balance');
    return true;
  }

  bool withdraw(double amount) {
    if (amount <= 0) {
      print('Error: Withdrawal amount must be greater than zero.');
      return false;
    }
    if (amount > _balance) {
      print(
        'Error: Insufficient balance in $_accountNumber. Current balance: $_balance',
      );
      return false;
    }
    _balance -= amount;
    print(
      'Withdrew $amount from $_accountNumber. Remaining balance: $_balance',
    );
    return true;
  }

  void displayInfo() {
    print(
      'Account: $_accountNumber | Holder: $_accountHolder | Balance: $_balance',
    );
  }
}

class Bank {
  final String name;
  final Map<String, BankAccount> _accounts = {};

  Bank(this.name);

  void createAccount(
    String accountNumber,
    String accountHolder,
    double initialBalance,
  ) {
    if (_accounts.containsKey(accountNumber)) {
      print('Error: Account number $accountNumber already exists.');
      return;
    }
    if (initialBalance < 0) {
      print('Error: Initial balance cannot be negative.');
      return;
    }
    _accounts[accountNumber] = BankAccount(
      accountNumber,
      accountHolder,
      initialBalance,
    );
    print('Account $accountNumber created for $accountHolder.');
  }

  BankAccount? findAccount(String accountNumber) {
    return _accounts[accountNumber];
  }

  void deposit(String accountNumber, double amount) {
    final account = findAccount(accountNumber);
    if (account == null) {
      print('Error: Account $accountNumber not found.');
      return;
    }
    account.deposit(amount);
  }

  void withdraw(String accountNumber, double amount) {
    final account = findAccount(accountNumber);
    if (account == null) {
      print('Error: Account $accountNumber not found.');
      return;
    }
    account.withdraw(amount);
  }

  void transfer(
    String fromAccountNumber,
    String toAccountNumber,
    double amount,
  ) {
    if (fromAccountNumber == toAccountNumber) {
      print('Error: Cannot transfer to the same account.');
      return;
    }
    final fromAccount = findAccount(fromAccountNumber);
    final toAccount = findAccount(toAccountNumber);

    if (fromAccount == null || toAccount == null) {
      print('Error: One or both accounts not found.');
      return;
    }
    if (amount <= 0) {
      print('Error: Transfer amount must be greater than zero.');
      return;
    }
    if (fromAccount.withdraw(amount)) {
      toAccount.deposit(amount);
      print('Transferred $amount from $fromAccountNumber to $toAccountNumber.');
    }
  }

  void displayAllAccounts() {
    print('--- $name Accounts ---');
    if (_accounts.isEmpty) {
      print('No accounts found.');
      return;
    }
    for (final account in _accounts.values) {
      account.displayInfo();
    }
  }
}

void main() {
  Bank bank = Bank('Egypt Digital Bank');

  bank.createAccount('ACC-101', 'Abdelrahman', 5000.0);
  bank.createAccount('ACC-102', 'Ziad', 2000.0);
  bank.createAccount('ACC-101', 'Duplicate', 1000.0);

  bank.deposit('ACC-101', 1500.0);
  bank.withdraw('ACC-102', 500.0);
  bank.withdraw('ACC-102', 10000.0);

  bank.transfer('ACC-101', 'ACC-102', 2000.0);
  bank.transfer('ACC-101', 'ACC-999', 500.0);
  bank.transfer('ACC-101', 'ACC-101', 100.0);

  bank.displayAllAccounts();
}
