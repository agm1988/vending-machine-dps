# Vending Machine Management System

A comprehensive Ruby-based vending machine simulator with OOP principles, design patterns, and best practices.

## Features

- Product inventory management
- Coin inventory management with optimal change calculation
- Transaction processing with rollback capabilities
- Configuration via separate YAML files
- Comprehensive logging system (Singleton pattern)
- CLI interface with configuration management
- Complete test suite

## Installation

1. Clone the repository
2. Run `bundle install`
3. Run tests with `rspec spec/`

### Usage
1. start application: `ruby vending_machine_cli.rb`
2. Select `1. Operate Vending Machine` press Enter
3. Select `3. Insert coins` press Enter
4. Enter coin type, Ex: `5.00` press Enter
5. Enter quantity (default 1), Ex: `1` press Enter 
6. Select `4. Select product` option 
7. Enter product name, Ex: `Coca Cola` and press Enter
8. see result: 
```shell
Enter product name: 
Coca Cola
Thank you! Enjoy your Coca Cola.
Change returned:
  $3.00 x1
```

### CLI Interface (Recommended)
```bash
# Use default configuration
ruby vending_machine_cli.rb

# Use custom configuration files
ruby vending_machine_cli.rb --products custom_products.yml --coins custom_coins.yml
```
