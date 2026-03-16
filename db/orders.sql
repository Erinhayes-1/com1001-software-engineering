-- Orders data -- 
-- Format: (OrderID, CustomerID, Time (and date), TotalCost, OrderStatus, OrderType
-- First 10, Online Orders --
INSERT INTO Orders VALUES(500,1,'2026-03-14 08:06:22', 12.50 , 'Delivered','Online'); -- 1x Ethiopian Beans
INSERT INTO Orders VALUES(501,2,'2026-03-14 08:30:00', 25.00, 'Delivered','Online'); -- 2x Ethiopian Beans
INSERT INTO Orders VALUES(502,3,'2026-03-14 10:30:50', 15.00, 'To Fulfil','Online'); -- 1x Colombian Beans
INSERT INTO Orders VALUES(503,4,'2026-03-15 12:30:04', 30.00, 'Shipped','Online'); -- 2x Colombian Beans
INSERT INTO Orders VALUES(504,5,'2026-03-15 13:48:09', 18.25, 'In Transit','Online'); -- 1x Sumatran Beans
INSERT INTO Orders VALUES(505,6,'2026-03-16 14:04:18', 36.50, 'Out For Delivery','Online'); -- 2x Sumatran Beans
INSERT INTO Orders VALUES(506,7,'2026-03-17 16:26:45', 14.00, 'In Transit','Online'); -- 1x Brazilian Beans
INSERT INTO Orders VALUES(507,8,'2026-03-17 17:53:34', 28.00, 'Ready To Ship','Online'); -- 2x Brazilian Beans
INSERT INTO Orders VALUES(508,9,'2026-03-20 19:41:08', 25.00, 'To Fulfil','Online'); -- 2x Ethiopian Beans
INSERT INTO Orders VALUES(509,10,'2026-03-23 20:19:53', 15.00, 'Shipped','Online'); -- 1x Colombian Beans
-- In-Store Only, Non-Refundable, NULL for orders where account has not been made --
INSERT INTO Orders VALUES(600, 11, '2026-03-14 9:05:32', 3.50,'Completed','In-Store');  -- 1x Flat white
INSERT INTO Orders VALUES(601, NULL, '2026-03-14 9:21:41', 3.80,'Completed', 'In-Store'); -- 1x Cappucino
INSERT INTO Orders VALUES(602, 12, '2026-03-14 10:45:54', 7.60,'Completed', 'In-Store'); -- 2x Lattes
INSERT INTO Orders VALUES(603, NULL, '2026-03-14 10:06:35', 2.50,'Completed', 'In-Store'); -- 1x Espresso
INSERT INTO Orders VALUES(604, 13, '2026-03-14 11:52:07', 3.50,'Completed', 'In-Store'); -- 1x Flat White
INSERT INTO Orders VALUES(605, 14, '2026-03-14 12:15:47', 4.20,'Completed', 'In-Store'); -- 1x Mocha
INSERT INTO Orders VALUES(606, NULL, '2026-03-14 13:22:18', 3.80,'Completed', 'In-Store'); -- 1x Cappucino
INSERT INTO Orders VALUES(607, NULL, '2026-03-14 14:12:37', 11.40,'Completed', 'In-Store'); -- 3x Cappucinos
INSERT INTO Orders VALUES(608, 15, '2026-03-14 15:55:52', 10.10,'Completed', 'In-Store'); -- 2x Lattes + 1x Mocha
INSERT INTO Orders VALUES(609, 16, '2026-03-14 16:02:22', 12.60,'Completed', 'In-Store'); -- 3x Mochas