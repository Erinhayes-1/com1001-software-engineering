-- Customer data --
-- Format: CustomerID, Name, Email, Password, AccountCreationDate, AccountStatus, LastLogin, Allergies
INSERT INTO Customers Values(1, "Mohan", "mohan@gmail.com", "Password123", '2026-3-14', "open", '2026-3-14', 'Lactose Intolerant');
INSERT INTO Customers Values(2, "Karin", "Karin@gmail.com", "Password123", '2026-1-21', "suspended", '2026-3-22', 'None');
INSERT INTO Customers Values(3, "Matthew", "Mathew@gmail.com", "Password123", '2026-3-14', "open", '2026-3-14', 'Gluten Intolerant');
INSERT INTO Customers Values(4, "Edward", "Edward@gmail.com", "Password123", '2026-2-17', "deleted", '2026-3-10', 'None');
INSERT INTO Customers Values(5, "Erin", "Erin@gmail.com", "Password123", '2026-2-10', "open", '2026-3-14', 'Severe Hazelnut Allergy');
INSERT INTO Customers Values(6, "Guy", "Guy@gmail.com", "Password123", '2026-1-11', "open", '2026-3-14', 'None');
INSERT INTO Customers Values(7, "Bob", "Bob@gmail.com", "Password123", '2026-3-20', "deleted", '2026-3-20', 'None');
INSERT INTO Customers Values(8, "Sophie", "Sophie@gmail.com", "Password123", '2026-3-12', "open", '2026-3-21', 'Soy Intolerant');
INSERT INTO Customers Values(9, "Jim", "Jim@gmail.com", "Password123", '2026-3-22', "suspended", '2026-3-22', 'None');

-- Employees data --
-- Format: EmployeeID, Email, Password, Role
-- Baristas --
INSERT INTO Employees VALUES(1, 'alex', 'alex12@gmail.com', 'barista123', 'Barista', 2026-3-14, "open", 2026-3-14);
INSERT INTO Employees VALUES(2, 'jessica', 'jessica63@gmail.com', 'barista456', 'Barista', 2026-3-14, "suspended", 2026-3-14);
INSERT INTO Employees VALUES(3, 'morgan', 'morgan76@gmail.com', 'barista789', 'Barista', 2026-3-14, "open", 2026-3-14);
INSERT INTO Employees VALUES(4, 'leah','leah90@gmail.com', 'barista101', 'Barista', 2026-3-14, "open", 2026-3-14);
-- Managers --
INSERT INTO Employees VALUES(5, 'taylor', 'taylor24@gmail.com', 'manager111', 'Manager', 2026-3-14, "deleted", 2026-3-14);
INSERT INTO Employees VALUES(6, 'joe', 'joe45@gmail.com', 'manager222', 'Manager', 2026-3-14, "open", 2026-3-14);
-- Admins --
INSERT INTO Employees VALUES(7, 'lily', 'lily58@gmail.com', 'admin091','Admin', 2026-3-14, "deleted", 2026-3-14);
INSERT INTO Employees VALUES(8, 'samuel', 'samuel01@gmail.com', 'admin541', 'Admin', 2026-3-14, "suspended", 2026-3-14);

-- Items --
-- Format: ItemID, Item Desc, Price, CoffeeType, BeanType, RoastLvl, Origin, Category
-- Beans --
INSERT INTO Items Values(101,'Ethiopian Yirgacheffe 250g', 12.50,'Whole Bean','Arabica','Light','Ethiopia','Bean');
INSERT INTO Items Values(102,'Arabic Madina Reserva 250g',15.00,'Whole Bean','Arabica', 'Medium', 'Arabic','Bean');
INSERT INTO Items Values(103, 'Sumatran Gayo Mountain 250g', 18.25,'Ground Coffee','Robusta','Dark','Indonesian','Bean');
INSERT INTO Items Values(104,'Brazilian Sul de Minas 250g',14.00,'Whole Bean','Arabica','Medium','Brazil','Bean');
-- Prepared Drinks --
INSERT INTO Items Values(201,'Coffee and steamed milk',3.50,'Flat White','House Blend','Medium-Dark','Brazil & Columbia','Drink');
INSERT INTO Items Values(202,'Coffee, steamed milk and intensely frothy',3.80,'Cappucino','House Blend','Medium-Dark','Brazil & Columbia','Drink');
INSERT INTO Items Values(203,'Coffee, steamed milk and a small layer of foam',3.80,'Latte','House Blend','Medium-Dark','Brazil & Columbia','Drink');
INSERT INTO Items Values(204,'Double-shot of coffee',2.50,'Americano','House Blend','Medium-Dark','Brazil & Columbia','Drink');
INSERT INTO Items Values(205,'Spanish coffee',4.20,'Cortado','House Blend','Medium-Dark','Brazil & Columbia','Drink');

-- Orders data -- 
-- Format: (OrderID, CustomerID, Time (and date), TotalCost, OrderStatus, OrderType, TrackingID, DiscountApplied (5 pound loyalty credit)
-- First 10, Online Orders --
INSERT INTO Orders VALUES(500,1,'2026-03-14 08:06:22', 12.50 , 'Delivered','Online', 'ON745752500UK', false); -- 1x Ethiopian Beans
INSERT INTO Orders VALUES(501,2,'2026-03-14 08:30:00', 25.00, 'Delivered','Online', 'ON823456791UK', false); -- 2x Ethiopian Beans
INSERT INTO Orders VALUES(502,3,'2026-03-14 10:30:50', 15.00, 'To Fulfil','Online', NULL, false); -- 1x Arabic Beans
INSERT INTO Orders VALUES(503,4,'2026-03-15 12:30:04', 30.00, 'Shipped','Online', 'ON823456791UK', false); -- 2x Arabic Beans
INSERT INTO Orders VALUES(504,5,'2026-03-15 13:48:09', 18.25, 'In Transit','Online', 'ON823456791UK', false); -- 1x Sumatran Beans
INSERT INTO Orders VALUES(505,6,'2026-03-16 14:04:18', 36.50, 'Out For Delivery','Online', 'ON234567890UK', false); -- 2x Sumatran Beans
INSERT INTO Orders VALUES(506,7,'2026-03-17 16:26:45', 14.00, 'In Transit','Online', 'ON234567890UK', false); -- 1x Brazilian Beans
INSERT INTO Orders VALUES(507,8,'2026-03-17 17:53:34', 28.00, 'To Fulfil','Online', NULL, false); -- 2x Brazilian Beans
INSERT INTO Orders VALUES(508,9,'2026-03-20 19:41:08', 25.00, 'To Fulfil','Online', NULL, false); -- 2x Ethiopian Beans
INSERT INTO Orders VALUES(509,10,'2026-03-23 20:19:53', 15.00, 'Shipped','Online', 'ON345678912UK', false); -- 1x Arabic Beans
-- In-Store Only, Non-Refundable, NULL for orders where account has not been made --
INSERT INTO Orders VALUES(600, 11, datetime('now','-14 minutes'), 3.50,'Completed','In-Store', NULL, false);  -- 1x Flat white
INSERT INTO Orders VALUES(601, NULL, datetime('now','+20 minutes'), 3.80,'Completed', 'In-Store', NULL, false); -- 1x Cappucino
INSERT INTO Orders VALUES(602, 12, datetime('now','+34 minutes'), 7.60,'Completed', 'In-Store', NULL, true); -- 2x Lattes
INSERT INTO Orders VALUES(603, NULL, datetime('now','+3 minutes'), 2.50,'Completed', 'In-Store', NULL, false); -- 1x Espresso
INSERT INTO Orders VALUES(604, 13, datetime('now','+1 minutes'), 3.50,'Completed', 'In-Store', NULL, false); -- 1x Flat White
INSERT INTO Orders VALUES(605, 14, datetime('now','+1 hour'), 4.20,'Completed', 'In-Store', NULL, false); -- 1x Mocha
INSERT INTO Orders VALUES(606, NULL, datetime('now','+1 hour','+12 minutes'), 3.80,'Completed', 'In-Store', NULL, false); -- 1x Cappucino
INSERT INTO Orders VALUES(607, NULL, datetime('now','+2 hours', '+30 minutes'), 11.40,'Completed', 'In-Store', NULL, false); -- 3x Cappucinos
INSERT INTO Orders VALUES(608, 15, datetime('now','+3 hours'), 10.10,'Completed', 'In-Store', NULL, false); -- 2x Lattes + 1x Mocha
INSERT INTO Orders VALUES(609, 16, datetime('now','+3 hours', '+5 minutes'), 12.60,'Completed', 'In-Store', NULL, false); -- 3x Mochas

-- OrderItems --
-- Format: OrderID, ItemID, Quantity, Price --
-- ONLINE ORDERS --
INSERT INTO OrderItems VALUES(500,101,1,12.50, NULL, NULL); -- 1x Ethiopian Beans
INSERT INTO OrderItems VALUES(501,101,2,12.50, NULL, NULL); -- 2x Ethiopian Beans
INSERT INTO OrderItems VALUES(502,102,1,15.00, NULL, NULL); -- 1x Arabic Beans
INSERT INTO OrderItems VALUES(503,102,2,15.00, NULL, NULL); -- 2x Arabic Beans
INSERT INTO OrderItems Values(504,103,1,18.25, NULL, NULL); -- 1x Sumatran Beans
INSERT INTO OrderItems Values(505,103,2,18.25, NULL, NULL); -- 2x Sumatran Beans
INSERT INTO OrderItems VALUES(506,104,1,14.00, NULL, NULL); -- 1x Brazilian Beans
INSERT INTO OrderItems VALUES(507,104,2,14.00, NULL, NULL); -- 2x Brazilian Beans
INSERT INTO OrderItems VALUES(508,101,2,12.50, NULL, NULL); -- 2x Ethiopian Beans
INSERT INTO OrderItems VALUES(509,102,1,15.00, NULL, NULL); -- 1x Arabic Beans
-- IN-STORE --
INSERT INTO OrderItems VALUES(600,201,1,3.50, 'Whole milk', 'Regular'); -- 1x Flat White
INSERT INTO OrderItems VALUES(601,202,1,3.80, 'Soy milk', 'Regular'); -- 1x Cappucino
INSERT INTO OrderItems VALUES(602,203,2,3.80, 'Oat milk', 'Large'); -- 2x Lattes
INSERT INTO OrderItems VALUES(603,204,1,2.50, 'Whole milk', 'Large'); -- 1x Americano
INSERT INTO OrderItems VALUES(604,201,1,3.50, 'Soy milk', 'Regular'); -- 1x Flat White
INSERT INTO OrderItems VALUES(605,205,1,4.20, 'Oat milk', 'Large'); -- 1x Mocha
INSERT INTO OrderItems VALUES(606,202,1,3.80, 'Oat milk', 'Large'); -- 1x Cappucino
INSERT INTO OrderItems VALUES(607,202,3,3.80, 'Whole milk', 'Regular'); -- 3x Cappucinos
INSERT INTO OrderItems VALUES(608,203,2,3.80, 'Oat milk', 'Large'); -- 2x Lattes (mixed order)
INSERT INTO OrderItems VALUES(608,205,1,4.20, 'Soy milk', 'Regular'); -- 1x Cortado (mixed order)
INSERT INTO OrderItems VALUES(609,205,3,4.20, 'Whole milk', 'Regular'); -- 3x Cortado

-- Stock --
-- Format: StockID, ItemID, StockNum, LowThreshold
INSERT INTO Stocks VALUES (1, 101, 50, 10); -- Ethiopian
INSERT INTO Stocks VALUES (2, 102, 8, 15); -- Arabic (LOW STOCK)
INSERT INTO Stocks VALUES (3, 103, 25, 5); -- Sumatran
INSERT INTO Stocks VALUES (4, 104, 12, 10); -- Brazilian

-- loyalty table --
-- not all customers have a loyalty account -- 
-- Format: LoyaltyID, CustomerID, Discount, StampCount
INSERT INTO Loyalty VALUES (10000001, 1, 0.00, 8);
INSERT INTO Loyalty VALUES (10000002, 2, 0.00, 3);
INSERT INTO Loyalty VALUES (10000003, 3, 0.00, 5);
INSERT INTO Loyalty VALUES (10000004, 4, 0.00, 0);
INSERT INTO Loyalty VALUES (10000005, 5, 5.00, 0); -- has £5.00 credit from previous stamps
INSERT INTO Loyalty VALUES (10000006, 6, 0.00, 2);
INSERT INTO Loyalty VALUES (10000008, 8, 0.00, 9);
INSERT INTO Loyalty VALUES (10000009, 9, 0.00, 8);
INSERT INTO Loyalty VALUES (10000010, 12, 0.00, 0); -- has just used credit

-- payments data --
-- Format: OrderID, StoreOrderNumb, ShippingID, PaymentStatus, PaymentMethod)
-- Online -- 
INSERT INTO Payments VALUES (100, 500, 'ONL-500', 7001, 'Paid','Card');
INSERT INTO Payments VALUES (101, 501, 'ONL-501', 7002, 'Paid','Card');
INSERT INTO Payments VALUES (102, 502, 'ONL-502', 7003, 'Pending','Card');
INSERT INTO Payments VALUES (103, 503, 'ONL-503', 7004, 'Paid','Card');
INSERT INTO Payments VALUES (104, 504, 'ONL-504', 7005, 'Paid','Card');
INSERT INTO Payments VALUES (105, 505, 'ONL-505', 7006, 'Paid','Card');
INSERT INTO Payments VALUES (106, 506, 'ONL-506', 7007, 'Paid','Card');
INSERT INTO Payments VALUES (107, 507, 'ONL-507', 7008, 'Pay In Store', 'Cash');
INSERT INTO Payments VALUES (108, 508, 'ONL-508', 7009, 'Paid','Card');
INSERT INTO Payments VALUES (109, 509, 'ONL-509', 7010, 'Paid','Card');
-- InStore -- 
INSERT INTO Payments VALUES(110, 600, 'STR-600', NULL, 'Paid','Card');
INSERT INTO Payments VALUES(111, 601, 'STR-601', NULL, 'Paid','Cash');
INSERT INTO Payments VALUES(112, 602, 'STR-602', NULL, 'Paid','Cash');
INSERT INTO Payments VALUES(113, 603, 'STR-603', NULL, 'Paid','Cash');
INSERT INTO Payments VALUES(114, 604, 'STR-604', NULL, 'Paid','Card');
INSERT INTO Payments VALUES(115, 605, 'STR-605', NULL, 'Paid','Cash');
INSERT INTO Payments VALUES(116, 606, 'STR-606', NULL, 'Paid','Cash');
INSERT INTO Payments VALUES(117, 607, 'STR-607', NULL, 'Paid','Card');
INSERT INTO Payments VALUES(118, 608, 'STR-608', NULL, 'Paid','Cash');
INSERT INTO Payments VALUES(119, 609, 'STR-609', NULL, 'Paid','Card');

-- Refunds data --
-- Format: RefundID, OrderID, CustomerID, ExternalTrackID, RefundAmount, Reason, RefundStatus, RefundDate
INSERT INTO Refunds VALUES(1, 500, 1, 'RA745752500UK', 12.50, 'Damaged Packaging', 'Pending', '2026-04-02 09:01:34');
INSERT INTO Refunds VALUES(2, 501, 2, 'RA745753501UK', 25.00, 'Wrong item sent', 'Pending', '2026-03-25 10:32:51');
INSERT INTO Refunds VALUES(3, 504, 5, 'RA745754504UK', 18.25, 'Beans tasted off', 'Pending', '2026-03-28 14:12:09');
INSERT INTO Refunds VALUES(4, 506, 7, 'RA745755506UK', 14.00, 'Late delivery: arrived 3 days late', 'Pending', '2026-03-29 11:42:27');
INSERT INTO Refunds VALUES(5, 508, 9, 'RA745756508UK', 25.00, 'Ordered by mistake', 'Pending', '2026-03-30 16:20:47');

-- HelpTickets data converted from old Refunds data
-- Format: TicketID, CustomerID, QueryText, IssueType, AssignedQueue, RelatedOrderID, TicketStatus, CreatedAt, ReturnMethod, ReturnLabel, ExternalTrackingID

-- INSERT INTO HelpTickets VALUES(1, 1, 'Damaged Packaging', 'Refund', 'Barista', 500, 'Pending', '2026-04-02 09:01:34', 'Postal return', 'LBL-847291', 'RA745752500UK');
-- INSERT INTO HelpTickets VALUES(2, 2, 'Wrong item sent', 'Refund', 'Barista', 501, 'Pending', '2026-03-25 10:32:51', 'Postal return', 'LBL-502184', 'RA745753501UK');
-- INSERT INTO HelpTickets VALUES(3, 5, 'Beans tasted off', 'Refund', 'Barista', 504, 'Pending', '2026-03-28 14:12:09', 'Return in store', NULL, NULL);
-- INSERT INTO HelpTickets VALUES(4, 7, 'Late delivery: arrived 3 days late', 'Refund', 'Barista', 506, 'Pending', '2026-03-29 11:42:27', 'Postal return', 'LBL-502184', 'RA745755506UK');
-- INSERT INTO HelpTickets VALUES(5, 9, 'Ordered by mistake', 'Refund', 'Barista', 508, 'Pending', '2026-03-30 16:20:47', 'Return in store', NULL, NULL); 