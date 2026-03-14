-- OrderItems --
-- Format: OrderID, ItemID, Quantity, Price --
-- ONLINE ORDERS --
INSERT INTO OrderItems VALUES(500,101,1,12.50); -- 1x Ethiopian Beans
INSERT INTO OrdersItems VALUES(501,101,2,12.50); -- 2x Ethiopian Beans
INSERT INTO OrderItems VALUES(502,102,1,15.00); -- 1x Colombian Beans
INSERT INTO OrdersItems VALUES(503,102,2,15.00); -- 2x Colombian Beans
INSERT INTO OrdersItems Values(504,103,1,18.25); -- 1x Sumatran Beans
INSERT INTO OrdersItems Values(505,103,2,18.25); -- 2x Sumatran Beans
INSERT INTO OrdersItems VALUES(506,104,1,14.00); -- 1x Brazilian Beans
INSERT INTO OrdersItems VALUES(507,104,2,14.00); -- 2x Brazilian Beans
INSERT INTO OrdersItems VALUES(508,101,2,12.50); -- 2x Ethiopian Beans
INSERT INTO OrdersItems VALUES(509,102,1,15.00); -- 1x Colombian Beans
-- IN-STORE --
INSERT INTO OrdersItems VALUES(600,201,1,3.50); -- 1x Flat White
INSERT INTO OrdersItems VALUES(601,202,1,3.80); -- 1x Cappucino
INSERT INTO OrdersItems VALUES(602,203,2,3.80); -- 2x Lattes
INSERT INTO OrdersItems VALUES(603,204,1,2.50); -- 1x Espresso
INSERT INTO OrdersItems VALUES(604,201,1,3.50); -- 1x Flat White
INSERT INTO OrdersItems VALUES(605,205,1,4.20); -- 1x Mocha
INSERT INTO OrdersItems VALUES(606,202,1,3.80); -- 1x Cappucino
INSERT INTO OrdersItems VALUES(607,202,3,3.80); -- 3x Cappucinos
INSERT INTO OrdersItems VALUES(608,203,2,3.80); -- 2x Lattes (mixed order)
INSERT INTO OrdersItems VALUES(608,205,1,4.20); -- 1x Mocha (mixed order)
INSERT INTO OrdersItems VALUES(609,205,3,4.20); -- 3x Mochas