# Warehouse Management System

> A combined **DSA (Data Structures & Algorithms)** and **DBMS (Database Management Systems)** academic project.
> Built with JavaFX (frontend), MySQL (database), and plain JDBC (no ORM).

---

## Prerequisites

| Tool | Version | Download |
|------|---------|----------|
| Java JDK | 17+ | https://www.oracle.com/java/technologies/downloads/ |
| Maven | 3.9+ | https://maven.apache.org/download.cgi |
| MySQL Server | 8.0+ | https://dev.mysql.com/downloads/mysql/ |

---

## Database Setup

1. Start your MySQL server.
2. Log in to MySQL:
   ```bash
   mysql -u root -p
   ```
3. Run the schema script:
   ```bash
   mysql -u root -p < schema.sql
   ```
   This will create the `warehouse_db` database, all tables, and seed sample data.

---

## Configuration

Edit `src/main/resources/db.properties` to match your MySQL credentials:

```properties
db.url=jdbc:mysql://localhost:3306/warehouse_db?useSSL=false&serverTimezone=UTC
db.username=root
db.password=your_password_here
db.driver=com.mysql.cj.jdbc.Driver
```

---

## Running the Application

```bash
# Compile and run with Maven
mvn clean javafx:run

# Or build a fat JAR and run it
mvn clean package
java -jar target/warehouse-management-1.0.0.jar
```

**Default Login Credentials:**

| Role  | Username | Password |
|-------|----------|----------|
| Admin | `admin`  | `admin123` |
| User  | `user`   | `user123`  |

---

## Package Structure

```
src/main/java/com/warehouse/
├── App.java                     # JavaFX entry point
├── model/                       # POJOs mapping to DB tables
│   ├── User.java
│   ├── Product.java
│   ├── Category.java
│   ├── Rack.java
│   ├── Supplier.java
│   ├── StockTransaction.java
│   ├── Order.java
│   └── ActivityLog.java
├── dsa/                         # ★ Custom DSA Implementations
│   ├── CustomLinkedList.java    # Doubly linked list → Recent Activities
│   ├── CustomBST.java           # Binary Search Tree → Product lookup
│   ├── CustomHashTable.java     # Hash table (chaining) → O(1) cache
│   ├── CustomSorter.java        # Quick Sort + Merge Sort → Reports
│   └── CustomSearcher.java      # Linear + Binary Search → Search screen
├── util/
│   ├── DBConnection.java        # Singleton JDBC connection manager
│   ├── PasswordHasher.java      # SHA-256 + salt password hashing
│   └── SessionManager.java      # Logged-in user session state
├── dao/                         # JDBC data access objects
│   ├── UserDAO.java
│   ├── ProductDAO.java
│   ├── CategoryDAO.java
│   ├── RackDAO.java
│   ├── SupplierDAO.java
│   ├── StockTransactionDAO.java
│   ├── OrderDAO.java
│   └── ActivityLogDAO.java
├── service/
│   ├── ProductService.java      # BST + HashTable cache layer
│   └── SupplierService.java
└── controller/                  # JavaFX Controllers (one per screen)
    ├── LoginController.java
    ├── MainController.java
    ├── DashboardController.java
    ├── ProductController.java
    ├── InventoryController.java
    ├── RackController.java
    ├── SupplierController.java
    ├── OrderController.java
    ├── ReportsController.java
    ├── SearchController.java
    └── SettingsController.java

src/main/resources/
├── db.properties
├── view/                        # FXML layouts
│   ├── login.fxml
│   ├── main.fxml
│   ├── dashboard.fxml
│   ├── products.fxml
│   ├── inventory.fxml
│   ├── racks.fxml
│   ├── suppliers.fxml
│   ├── orders.fxml
│   ├── reports.fxml
│   ├── search.fxml
│   └── settings.fxml
└── css/
    └── styles.css
```

---

## DSA Usage Summary (for Project Report)

| DSA Structure / Algorithm | Location | Feature Used In | Why Chosen |
|--------------------------|----------|-----------------|------------|
| **Custom Doubly Linked List** | `dsa/CustomLinkedList.java` | Recent Activities, Inventory History | O(1) head/tail insert; ideal for append-heavy chronological logs |
| **Binary Search Tree (BST)** | `dsa/CustomBST.java` | Product Search, Range Queries | O(log n) search/insert; in-order traversal yields sorted product list |
| **Hash Table (chaining)** | `dsa/CustomHashTable.java` | In-memory cache for Product/Supplier by ID | O(1) avg lookup; avoids redundant DB calls per session |
| **Quick Sort** | `dsa/CustomSorter.java` | Reports — sort by Price, Quantity | O(n log n) avg; efficient in-place sort for large lists |
| **Merge Sort** | `dsa/CustomSorter.java` | Reports — sort by Name | O(n log n) stable sort; preserves order of equal elements |
| **Linear Search** | `dsa/CustomSearcher.java` | Search screen (unsorted data) | O(n); works without precondition on data ordering |
| **Binary Search** | `dsa/CustomSearcher.java` | Search screen (sorted data from BST) | O(log n); requires sorted input, demonstrating sort-search relationship |

---

## DBMS Concepts Demonstrated

- **Normalized schema (3NF)**: All tables free of partial/transitive dependencies
- **PreparedStatement**: Every query parameterized — no string concatenation SQL
- **Foreign Keys & Constraints**: Referential integrity enforced at DB level
- **Indexes**: On `products.name` for fast text search
- **JOIN queries**: Inventory Report joins Products + Racks + Suppliers
- **Aggregate queries**: Dashboard uses `SUM`, `COUNT`, `HAVING` for low stock
- **Transactions**: Stock In/Out uses `commit()`/`rollback()` for atomicity
- **Connection Management**: Singleton DBConnection with `try-with-resources`
