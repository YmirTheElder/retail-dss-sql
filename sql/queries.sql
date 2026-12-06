-- Retail Decision Support System (DSS) Analytical Queries (SQLite)

-- ==========================================================
-- SECTION 1: INVENTORY & SUPPLY CHAIN MANAGEMENT
-- ==========================================================

-- Query 1: Low Stock Alert
-- Identify products that are below their reorder level.
-- Managerial Use: Trigger immediate restocking to prevent loss of sales.
SELECT p.ProductName, p.CurrentStock, p.ReorderLevel, s.SupplierName
FROM Products p
JOIN Suppliers s ON p.SupplierID = s.SupplierID
WHERE p.CurrentStock <= p.ReorderLevel
ORDER BY p.CurrentStock ASC;

-- Query 2: Supplier Performance Assessment
-- Calculate average supplier rating per category.
-- Managerial Use: Identify which categories have weak supply chains and need new vendors.
SELECT c.CategoryName, AVG(s.PerformanceRating) as AvgRating, COUNT(p.ProductID) as ProductCount
FROM Categories c
JOIN Products p ON c.CategoryID = p.CategoryID
JOIN Suppliers s ON p.SupplierID = s.SupplierID
GROUP BY c.CategoryName
ORDER BY AvgRating DESC;

-- Query 3: Inventory Valuation
-- Total capital tied up in current stock by category.
-- Managerial Use: Balance budget and identify categories where too much cash is locked in slow-moving stock.
SELECT c.CategoryName, SUM(p.CurrentStock * p.UnitPrice) as TotalValuation
FROM Products p
JOIN Categories c ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
ORDER BY TotalValuation DESC;

-- Query 4: Estimated Lost Revenue (Out-of-Stock Impact)
-- Identify items with 0 stock and their historical average monthly sales.
-- Managerial Use: Quantify the cost of stockouts to justify higher inventory buffers.
SELECT p.ProductName, 
       (SUM(oi.Quantity) / 12.0) as AvgMonthlyUnitsSold,
       (SUM(oi.Quantity * oi.UnitPrice) / 12.0) as EstimatedMonthlyLostRevenue
FROM Products p
JOIN Order_Items oi ON p.ProductID = oi.ProductID
WHERE p.CurrentStock = 0
GROUP BY p.ProductID
ORDER BY EstimatedMonthlyLostRevenue DESC;

-- Query 5: Supplier Dependency Risk
-- Identify categories where more than 50% of products come from a single supplier with a rating < 3.0.
-- Managerial Use: Mitigate supply chain risks by diversifying vendors for critical categories.
SELECT c.CategoryName, s.SupplierName, s.PerformanceRating, COUNT(p.ProductID) as ProductCount
FROM Categories c
JOIN Products p ON c.CategoryID = p.CategoryID
JOIN Suppliers s ON p.SupplierID = s.SupplierID
WHERE s.PerformanceRating < 3.0
GROUP BY c.CategoryName, s.SupplierID
HAVING ProductCount > (SELECT COUNT(*) FROM Products p2 WHERE p2.CategoryID = c.CategoryID) / 2;


-- ==========================================================
-- SECTION 2: SALES & REVENUE ANALYSIS
-- ==========================================================

-- Query 6: Top Sellers (Volume vs Revenue)
-- Compare products by total units sold and total revenue generated.
-- Managerial Use: Identify "High-Volume, Low-Margin" vs "High-Margin, Low-Volume" items.
SELECT p.ProductName, SUM(oi.Quantity) as TotalUnits, SUM(oi.Quantity * oi.UnitPrice) as TotalRevenue
FROM Products p
JOIN Order_Items oi ON p.ProductID = oi.ProductID
GROUP BY p.ProductID
ORDER BY TotalRevenue DESC
LIMIT 10;

-- Query 7: Monthly Sales Trends
-- Aggregate sales by month to identify seasonal peaks.
-- Managerial Use: Plan promotional campaigns and staff allocation for peak months.
SELECT strftime('%Y-%m', OrderDate) as Month, SUM(TotalAmount) as MonthlyRevenue, COUNT(OrderID) as OrderCount
FROM Orders
GROUP BY Month
ORDER BY Month ASC;

-- Query 8: Category Profitability (Margin Analysis)
-- (Assuming UnitPrice is selling price and we compare across categories)
-- Managerial Use: Focus marketing efforts on the most profitable product categories.
SELECT c.CategoryName, SUM(oi.Quantity * oi.UnitPrice) as Revenue, COUNT(DISTINCT o.OrderID) as TransactionCount
FROM Categories c
JOIN Products p ON c.CategoryID = p.CategoryID
JOIN Order_Items oi ON p.ProductID = oi.ProductID
JOIN Orders o ON oi.OrderID = o.OrderID
GROUP BY c.CategoryName
ORDER BY Revenue DESC;

-- Query 9: Customer Basket Analysis (AOV and Items per Order)
-- Track average order value and items per order over time.
-- Managerial Use: Assess if "Add-to-cart" upselling strategies are working.
SELECT strftime('%Y-%m', OrderDate) as Month, 
       AVG(TotalAmount) as AverageOrderValue,
       AVG(ItemCount) as AverageItemsPerOrder
FROM (
    SELECT o.OrderID, o.OrderDate, o.TotalAmount, SUM(oi.Quantity) as ItemCount
    FROM Orders o
    JOIN Order_Items oi ON o.OrderID = oi.OrderID
    GROUP BY o.OrderID
)
GROUP BY Month;

-- Query 10: Regional Revenue Performance
-- Revenue and order counts across different customer cities.
-- Managerial Use: Guidance for regional marketing budgets and logistics hub planning.
SELECT c.City, SUM(o.TotalAmount) as TotalRevenue, COUNT(o.OrderID) as TotalOrders
FROM Customers c
JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.City
ORDER BY TotalRevenue DESC;
