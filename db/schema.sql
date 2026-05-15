CREATE TABLE Customers (
  CustomerID INTEGER PRIMARY KEY,
  Name TEXT,
  Email TEXT,
  Password TEXT,
  AccountCreationDate DATETIME,
  AccountStatus TEXT,
  LastLoginTime DATETIME,
  Allergies TEXT
);

CREATE TABLE Employees (
  EmployeeID INTEGER PRIMARY KEY,
  Name TEXT,
  Email TEXT,
  Password TEXT,
  Role TEXT,
  AccountCreationDate DATETIME,
  AccountStatus TEXT,
  LastLoginTime DATETIME
);

CREATE TABLE Items (
  ItemID INTEGER PRIMARY KEY,
  ItemDescription TEXT,
  Price REAL,
  CoffeeType TEXT,
  BeanType TEXT,
  Roastlvl TEXT,
  Origin TEXT,
  Category TEXT
);

CREATE TABLE Orders (
  OrderID INTEGER PRIMARY KEY,
  CustomerID INTEGER,
  OrderDate DATETIME,
  TotalCost REAL,
  OrderStatus TEXT,
  OrderType TEXT,
  TrackingID Integer,
  DiscountApplied BOOLEAN,
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE OrderItems (
  OrderID INTEGER,
  ItemID INTEGER,
  Quantity INTEGER,
  Price REAL,
  PRIMARY KEY (OrderID, ItemID),
  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
  FOREIGN KEY (ItemID) REFERENCES Items(ItemID)
);


CREATE TABLE Stocks (
  StockID INTEGER PRIMARY KEY,
  ItemID INTEGER,
  StockNum INTEGER,
  LowThreshold INTEGER,
  FOREIGN KEY (ItemID) REFERENCES Items(ItemID)
);

CREATE TABLE Loyalty (
  LoyaltyID INTEGER PRIMARY KEY,
  CustomerID INTEGER,
  Discount REAL,
  StampCount INTEGER,
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Payments (
  PaymentID INTEGER PRIMARY KEY,
  OrderID INTEGER,
  StoreOrderNumb TEXT,
  ShippingID INTEGER,
  PaymentStatus TEXT,
  PaymentMethod TEXT,
  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);

CREATE TABLE Refunds (
  RefundID INTEGER PRIMARY KEY,
  OrderID INTEGER,
  CustomerID INTEGER,
  ExternalTrackID TEXT,
  RefundAmount REAL,
  Reason TEXT,
  RefundStatus TEXT,
  RefundDate DATETIME,
  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Accessibility (
  AccessID INTEGER PRIMARY KEY,
  CustomerID INTEGER,
  FontSize INTEGER,
  DarkMode BOOLEAN,
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE Favourites (
  CustomerID INTEGER,
  ItemID INTEGER,
  PRIMARY KEY (CustomerID, ItemID),
  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID),
  FOREIGN KEY (ItemID) REFERENCES Items(ItemID)
);

CREATE TABLE HelpTickets (
  TicketID INTEGER PRIMARY KEY AUTOINCREMENT,
  CustomerID INTEGER,
  QueryText TEXT,
  IssueType TEXT,
  AssignedQueue TEXT,
  RelatedOrderID INTEGER,
  TicketStatus TEXT DEFAULT 'Open',
  CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP, ReturnMethod TEXT, ReturnLabel TEXT, ExternalTrackingID TEXT,

  FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);

CREATE TABLE sqlite_sequence(name,seq);
CREATE TABLE OrderItems (
  OrderID INTEGER,
  ItemID INTEGER,
  Quantity INTEGER,
  Price REAL,
  MilkType TEXT,
  Size TEXT,

  PRIMARY KEY (OrderID, ItemID, MilkType, Size),

  FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
  FOREIGN KEY (ItemID) REFERENCES Items(ItemID)
);