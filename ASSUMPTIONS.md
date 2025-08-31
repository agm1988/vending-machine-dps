# Vending Machine Implementation - Assumptions & Improvements

## Assumptions Made

### 1. Currency and Coin System
-  Using a decimal-based currency system (dollars/cents)
-  Coin values are limited to the provided set (5.00, 3.00, 2.00, 1.00, 0.50, 0.25)
-  All monetary values are handled as floats with 2 decimal precision
-  Coin denominations are fixed and cannot be dynamically added

### 2. Product Management
-  Product names are case-insensitive for selection
-  Products have unique names (no duplicate product names)
-  Price precision is limited to 2 decimal places
-  Product quantities are integers (no partial products)

### 3. Inventory Management
-  Initial inventory quantities are provided and finite
-  No automatic restocking mechanism
-  Coin inventory is maintained separately from product inventory
-  Inventory is stored in memory (no persistence between sessions)

### 4. User Interaction
-  Users will insert coins before selecting products
-  Users understand the coin denominations available
-  CLI interface is sufficient for demonstration purposes
-  Users can read and understand English messages

### 5. Error Handling
-  Invalid coins are rejected entirely rather than returned
-  Transaction failures return all inserted coins
-  Error messages are user-friendly but technical details are logged
-  System will never be in an inconsistent state due to transaction rollbacks

### 6. Performance & Scalability
-  Inventory sizes are manageable for in-memory storage (up to few hundred items)
-  Change calculation algorithm is efficient for typical use cases
-  Single-machine operation (no distributed system considerations)

## Technical Decisions

### 1. Architecture
-  Used pure Ruby without frameworks for simplicity and clarity
-  Separated configuration from business logic using YAML files
-  Implemented manual Singleton pattern instead of using external gem
-  Used OOP principles with clear separation of concerns

### 2. Data Storage
-  Used YAML files for configuration for human readability and ease of editing
-  In-memory storage instead of database for simplicity and performance
-  Separate files for products and coins configuration for modularity

### 3. Design Patterns
-  Singleton pattern for logging (thread-safe implementation)
-  Factory pattern via ConfigLoader for object creation
-  Transaction pattern for atomic operations with rollback capability
-  Strategy pattern for different transaction outcomes

### 4. Testing Approach
-  RSpec for testing framework with comprehensive test suite
-  Separate unit and integration tests for better test organization
-  Test coverage includes all requirements and edge cases
-  Use of test helpers for configuration management

## Limitations

### 1. Scalability
-  In-memory storage limits inventory size and doesn't persist between restarts
-  Linear search for products/coins (O(n)) may become slow with very large inventories
-  No clustering or distributed system support

### 2. Currency Handling
-  Floating-point arithmetic for currency may cause precision issues in edge cases
-  Limited to predefined coin denominations (not easily configurable)
-  No support for different currencies or exchange rates

### 3. User Experience
-  CLI interface may not be intuitive for non-technical users
-  No visual feedback for coin insertion or product selection
-  Limited error recovery mechanisms for user mistakes

### 4. Security
-  No authentication or authorization mechanisms
-  Limited input validation beyond basic checks
-  Configuration files are not encrypted or secured
-  No audit trail for sensitive operations

### 5. Maintenance
-  Manual configuration file management required
-  No automated backup or recovery procedures
-  Limited monitoring and alerting capabilities

## Potential Improvements

### 1. Immediate Improvements (Quick Wins)
-  Use BigDecimal for currency calculations to avoid floating-point precision errors
-  Add comprehensive input validation and sanitization
-  Implement file-based persistence (JSON, SQLite) for inventory
-  Add more user-friendly error messages and help text

### 2. Medium-term Enhancements
-  Web interface or GUI using Rails/Sinatra + React/Vue
-  User authentication and role-based access control
-  Advanced inventory management features (restocking alerts, reporting)
-  Transaction history and audit logging
-  Multiple currency support and exchange rate integration

### 3. Advanced Features
-  Real-time inventory synchronization across multiple machines
-  Integration with external payment systems (credit cards, mobile wallets)
-  Machine learning for demand prediction and optimal stocking
-  Remote monitoring and management dashboard
-  Multi-language support for international deployment

### 4. Performance Optimizations
-  Database indexing for faster product/coin lookup
-  Caching frequently accessed data (product catalog, coin inventory)
-  Background jobs for report generation and analytics
-  Optimized change calculation algorithms for large transactions

### 5. Testing Enhancements
-  Performance/load testing with large inventory datasets
-  Security testing and vulnerability assessments
-  User acceptance testing with real users
-  Continuous integration and deployment pipeline
-  Test coverage reporting and monitoring

### 6. Deployment Improvements
-  Docker containerization for easy deployment
-  Configuration management for different environments
-  Environment-specific configurations (development, staging, production)
-  Monitoring and logging infrastructure (Prometheus, Grafana)
-  Health checks and automatic recovery mechanisms

### 7. Production
- **Security**: Add input validation, authentication, and encryption
- **Persistence**: Implement database storage with backups
- **Scalability**: Optimize for larger inventories and concurrent users
- **Reliability**: Add retry mechanisms and fault tolerance
- **Monitoring**: Implement health checks, metrics, and alerting

### Trade-offs
- **Simplicity vs Features**: Chose simplicity for demonstration purposes
- **Memory vs Performance**: Used in-memory storage for development ease
- **Flexibility vs Specificity**: Designed for specific coin denominations
- **Development Speed vs Production Ready**: Focused on demonstrating concepts rather than production deployment
