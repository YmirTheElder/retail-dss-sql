-- Retail Decision Support System (DSS) Schema (SQLite)

-- 1. Suppliers Table
-- Stores info about vendors. DSS focus: PerformanceRating helps in vendor selection.
CREATE TABLE Suppliers (
    SupplierID INTEGER PRIMARY KEY AUTOINCREMENT,
    SupplierName TEXT NOT NULL,
    ContactName TEXT,
    Country TEXT,
    PerformanceRating REAL CHECK (PerformanceRating >= 0 AND PerformanceRating <= 5.0) -- DSS Column
);

-- 2. Categories Table
-- Groups products for high-level reporting (e.g., Electronics vs. Fashion).
CREATE TABLE Categories (
    CategoryID INTEGER PRIMARY KEY AUTOINCREMENT,
    CategoryName TEXT NOT NULL,
    Description TEXT
);

-- 3. Products Table
-- Tracks inventory. DSS focus: ReorderLevel triggers restock alerts.
CREATE TABLE Products (
    ProductID INTEGER PRIMARY KEY AUTOINCREMENT,
    ProductName TEXT NOT NULL,
    SupplierID INTEGER,
    CategoryID INTEGER,
    UnitPrice REAL NOT NULL,
    CurrentStock INTEGER DEFAULT 0,
    ReorderLevel INTEGER DEFAULT 10, -- DSS Column: Proactive inventory management
    FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
    FOREIGN KEY (CategoryID) REFERENCES Categories(CategoryID)
);

-- 4. Customers Table
-- Stores user data. DSS focus: City for regional sales distribution analysis.
CREATE TABLE Customers (
    CustomerID INTEGER PRIMARY KEY AUTOINCREMENT,
    FirstName TEXT NOT NULL,
    LastName TEXT NOT NULL,
    Email TEXT UNIQUE,
    City TEXT, -- DSS Column: Geographic segmentation
    JoinDate DATE DEFAULT CURRENT_DATE
);

-- 5. Orders Table
-- Header table for transactions.
CREATE TABLE Orders (
    OrderID INTEGER PRIMARY KEY AUTOINCREMENT,
    CustomerID INTEGER,
    OrderDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    TotalAmount REAL DEFAULT 0.0,
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

-- 6. Order_Items Table
-- Detail table for granular analysis of product popularity and basket size.
CREATE TABLE Order_Items (
    OrderItemID INTEGER PRIMARY KEY AUTOINCREMENT,
    OrderID INTEGER,
    ProductID INTEGER,
    Quantity INTEGER NOT NULL,
    UnitPrice REAL NOT NULL, -- Captured at time of sale
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID)
);
