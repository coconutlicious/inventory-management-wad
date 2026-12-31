-- STOk Mart database: tables, views and sample records (SQL Server)
-- The website runs this file by itself the first time it starts (see DatabaseSetup.cs).
-- It only runs when the tables do not exist yet, so it never deletes your data.

CREATE TABLE ADMINISTRATOR (
    AdminID int IDENTITY PRIMARY KEY,
    Username varchar(50) NOT NULL UNIQUE,
    PasswordHash varchar(255) NOT NULL,
    FullName varchar(100) NOT NULL );

CREATE TABLE SUPPLIER (
    SupplierID int IDENTITY PRIMARY KEY,
    SupplierName varchar(100) NOT NULL UNIQUE,
    ContactNumber varchar(30) NOT NULL,
    Email varchar(100) NOT NULL );

CREATE TABLE STOCK_ITEM (
    ItemID int IDENTITY PRIMARY KEY,
    ItemCode varchar(10) NOT NULL UNIQUE,
    ItemName varchar(100) NOT NULL UNIQUE,
    Category varchar(50) NOT NULL,
    Unit varchar(20) NOT NULL,
    UnitCost decimal(10,2) NOT NULL CHECK (UnitCost > 0),
    OpeningQuantity int NOT NULL CHECK (OpeningQuantity >= 0),
    ReorderLevel int NOT NULL CHECK (ReorderLevel >= 1),
    RecordStatus varchar(20) NOT NULL DEFAULT 'Active' CHECK (RecordStatus IN ('Active', 'Inactive')) );

CREATE TABLE PURCHASE_ORDER (
    OrderID int IDENTITY PRIMARY KEY,
    OrderNo varchar(10) NOT NULL UNIQUE,
    SupplierID int NOT NULL REFERENCES SUPPLIER(SupplierID),
    ItemID int NOT NULL REFERENCES STOCK_ITEM(ItemID),
    AdminID int NOT NULL REFERENCES ADMINISTRATOR(AdminID),
    OrderDate date NOT NULL,
    ExpectedDelivery date NOT NULL,
    Quantity int NOT NULL CHECK (Quantity > 0),
    UnitPrice decimal(10,2) NOT NULL CHECK (UnitPrice > 0),
    DiscountRate decimal(5,2) NOT NULL DEFAULT 0 CHECK (DiscountRate BETWEEN 0 AND 100),
    TaxRate decimal(5,2) NOT NULL DEFAULT 0 CHECK (TaxRate BETWEEN 0 AND 100),
    Status varchar(30) NOT NULL DEFAULT 'Draft'
        CHECK (Status IN ('Draft', 'Ordered', 'Part received', 'Completed', 'Cancelled')),
    CHECK (ExpectedDelivery > OrderDate) );

CREATE TABLE STOCK_RECEIPT (
    ReceiptID int IDENTITY PRIMARY KEY,
    ReceiptNo varchar(10) NOT NULL UNIQUE,
    OrderID int NOT NULL REFERENCES PURCHASE_ORDER(OrderID),
    AdminID int NOT NULL REFERENCES ADMINISTRATOR(AdminID),
    ReceiptDate date NOT NULL,
    DeliveryNoteNo varchar(50) NOT NULL,
    QuantityReceived int NOT NULL CHECK (QuantityReceived > 0),
    QuantityDamaged int NOT NULL DEFAULT 0 CHECK (QuantityDamaged >= 0),
    Remarks varchar(255),
    CHECK (QuantityDamaged <= QuantityReceived) );

CREATE TABLE STOCK_ISSUE (
    IssueID int IDENTITY PRIMARY KEY,
    IssueNo varchar(10) NOT NULL UNIQUE,
    ItemID int NOT NULL REFERENCES STOCK_ITEM(ItemID),
    AdminID int NOT NULL REFERENCES ADMINISTRATOR(AdminID),
    Department varchar(50) NOT NULL,
    IssueDate date NOT NULL,
    Quantity int NOT NULL CHECK (Quantity > 0),
    RequestedBy varchar(100) NOT NULL,
    Purpose varchar(255) NOT NULL );
GO

-- Balance = opening quantity + accepted receipts - issues. It is calculated, never typed in.
CREATE VIEW vw_StockBalance AS
SELECT b.*, b.OpeningQuantity + b.Received - b.Issued AS Balance
FROM (
    SELECT i.ItemID, i.ItemCode, i.ItemName, i.Category, i.Unit, i.UnitCost, i.OpeningQuantity, i.ReorderLevel, i.RecordStatus,
        ISNULL((SELECT SUM(r.QuantityReceived - r.QuantityDamaged) FROM STOCK_RECEIPT r
                JOIN PURCHASE_ORDER o ON o.OrderID = r.OrderID WHERE o.ItemID = i.ItemID), 0) AS Received,
        ISNULL((SELECT SUM(s.Quantity) FROM STOCK_ISSUE s WHERE s.ItemID = i.ItemID), 0) AS Issued
    FROM STOCK_ITEM i ) b;
GO

-- Total = subtotal - discount + tax. Accepted = received - damaged, added up for each order.
CREATE VIEW vw_OrderStatus AS
SELECT t.*, t.Subtotal - t.Discount + ROUND((t.Subtotal - t.Discount) * t.TaxRate / 100, 2) AS Total
FROM (
    SELECT o.OrderID, o.OrderNo, o.SupplierID, p.SupplierName, o.ItemID, i.ItemName, o.OrderDate, o.ExpectedDelivery,
        o.Quantity, o.UnitPrice, o.DiscountRate, o.TaxRate, o.Status,
        o.Quantity * o.UnitPrice AS Subtotal,
        ROUND(o.Quantity * o.UnitPrice * o.DiscountRate / 100, 2) AS Discount,
        ISNULL((SELECT SUM(r.QuantityReceived - r.QuantityDamaged) FROM STOCK_RECEIPT r WHERE r.OrderID = o.OrderID), 0) AS Accepted
    FROM PURCHASE_ORDER o
    JOIN SUPPLIER p ON p.SupplierID = o.SupplierID
    JOIN STOCK_ITEM i ON i.ItemID = o.ItemID ) t;
GO

-- Sample records. The password is stored as a salted hash, never as plain text.
INSERT INTO ADMINISTRATOR (Username, PasswordHash, FullName) VALUES
('store.admin', 'Wx+gw36dQmiPBLbR4pN6xQ==:ZPBP3liEGnbySmcN+0gBLlGvcAOc3eVWQ8zzEVeBnls=', 'Store Admin');

INSERT INTO SUPPLIER (SupplierName, ContactNumber, Email) VALUES
('Pena Office Supplies', '03-5550 0101', 'sales@pena.example'),
('Kerusi Jaya Furniture', '03-5550 0102', 'sales@kerusijaya.example'),
('Segar Catering Supply', '03-5550 0103', 'sales@segar.example'),
('Smash Sports Trading', '03-5550 0104', 'sales@smash.example'),
('Volta Electrical', '03-5550 0105', 'sales@volta.example');

INSERT INTO STOCK_ITEM (ItemCode, ItemName, Category, Unit, UnitCost, OpeningQuantity, ReorderLevel) VALUES
('ITM-001', 'Banquet Chair', 'Furniture', 'Piece', 85.00, 300, 150),
('ITM-002', 'Folding Table 6ft', 'Furniture', 'Piece', 160.00, 100, 40),
('ITM-003', 'A4 Paper', 'Stationery', 'Ream', 14.50, 200, 60),
('ITM-004', 'Mineral Water 500ml', 'Catering', 'Carton', 12.00, 0, 50),
('ITM-005', 'Extension Cable 10m', 'Equipment', 'Piece', 38.00, 40, 25),
('ITM-006', 'Badminton Shuttlecock', 'Sports', 'Tube', 72.00, 0, 20),
('ITM-007', 'Name Badge Holder', 'Stationery', 'Box', 24.00, 8, 15),
('ITM-008', 'Microphone Stand', 'Equipment', 'Piece', 45.00, 20, 10);

INSERT INTO PURCHASE_ORDER (OrderNo, SupplierID, ItemID, AdminID, OrderDate, ExpectedDelivery, Quantity, UnitPrice, DiscountRate, TaxRate, Status) VALUES
('PO-0012', 2, 1, 1, '2026-12-01', '2026-12-05', 100, 85.00, 5, 10, 'Completed'),
('PO-0013', 1, 3, 1, '2026-12-01', '2026-12-07', 150, 14.50, 3, 10, 'Completed'),
('PO-0014', 3, 4, 1, '2026-12-02', '2026-12-28', 200, 12.00, 3, 10, 'Part received'),
('PO-0015', 4, 6, 1, '2026-12-04', '2026-12-30', 40, 72.00, 3, 10, 'Part received'),
('PO-0016', 5, 5, 1, '2026-12-05', '2026-12-12', 20, 38.00, 0, 10, 'Completed'),
('PO-0017', 1, 7, 1, '2026-12-09', '2026-12-18', 40, 24.00, 0, 10, 'Completed'),
('PO-0018', 1, 3, 1, '2026-12-21', '2027-01-08', 200, 14.50, 3, 10, 'Draft');

INSERT INTO STOCK_RECEIPT (ReceiptNo, OrderID, AdminID, ReceiptDate, DeliveryNoteNo, QuantityReceived, QuantityDamaged, Remarks) VALUES
('GRN-0021', 1, 1, '2026-12-03', 'DN-20391', 100, 0, ''),
('GRN-0022', 2, 1, '2026-12-05', 'DN-20396', 150, 0, ''),
('GRN-0023', 3, 1, '2026-12-08', 'DN-20402', 125, 5, '5 cartons crushed'),
('GRN-0024', 5, 1, '2026-12-10', 'DN-20407', 20, 0, ''),
('GRN-0025', 4, 1, '2026-12-14', 'DN-20411', 32, 2, '2 tubes opened'),
('GRN-0026', 6, 1, '2026-12-16', 'DN-20415', 40, 0, '');

INSERT INTO STOCK_ISSUE (IssueNo, ItemID, AdminID, Department, IssueDate, Quantity, RequestedBy, Purpose) VALUES
('ISS-0038', 3, 1, 'Training', '2026-12-02', 150, 'Farah Lim', 'Course handouts'),
('ISS-0039', 3, 1, 'Customer Support', '2026-12-09', 110, 'Daniel Raj', 'Forms and notices'),
('ISS-0040', 4, 1, 'Catering', '2026-12-10', 60, 'Siti Hajar', 'Seminar refreshments'),
('ISS-0041', 2, 1, 'Event Operations', '2026-12-14', 15, 'Nur Aisyah', 'Registration counters'),
('ISS-0042', 5, 1, 'Event Operations', '2026-12-15', 8, 'Nur Aisyah', 'Exhibition booths, Hall B'),
('ISS-0043', 6, 1, 'Sports Services', '2026-12-17', 12, 'Jason Wong', 'Weekend badminton class'),
('ISS-0044', 1, 1, 'Event Operations', '2026-12-18', 80, 'Nur Aisyah', 'Annual dinner seating'),
('ISS-0045', 3, 1, 'Training', '2026-12-19', 50, 'Farah Lim', 'Workshop materials'),
('ISS-0046', 4, 1, 'Catering', '2026-12-21', 60, 'Siti Hajar', 'Community event drinks');
GO
