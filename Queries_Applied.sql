USE MarriageEventManagementDB;
GO


-- 1. Total number of clients
SELECT COUNT(*) AS TotalClients
FROM Clients;


-- 2. Maximum, minimum and average price of service items
SELECT 
    MAX(UnitPrice) AS MaximumPrice,
    MIN(UnitPrice) AS MinimumPrice,
    AVG(UnitPrice) AS AveragePrice
FROM ServiceItem;


-- 3. Total quantity of all services used
SELECT 
    SUM(Quantity) AS TotalQuantity
FROM EventService;


-- 4. Number of clients in each city/address
SELECT 
    Address,
    COUNT(*) AS TotalClients
FROM Clients
GROUP BY Address;


-- 5. Number of services in each category
SELECT 
    ServiceType,
    COUNT(*) AS TotalServices
FROM ServiceItem
GROUP BY ServiceType;


-- 6. Average service price for each category
SELECT 
    ServiceType,
    AVG(UnitPrice) AS AveragePrice
FROM ServiceItem
GROUP BY ServiceType;


-- 7. Maximum and minimum service price for each category
SELECT 
    ServiceType,
    MAX(UnitPrice) AS MaximumPrice,
    MIN(UnitPrice) AS MinimumPrice
FROM ServiceItem
GROUP BY ServiceType;


-- 8. Total quantity available/used in each service category
SELECT 
    SI.ServiceType,
    SUM(ES.Quantity) AS TotalQuantity
FROM ServiceItem SI
JOIN EventService ES
    ON SI.ServiceName = ES.ServiceName
GROUP BY SI.ServiceType;


-- 9. Total number of events for each event status
SELECT 
    Status,
    COUNT(*) AS TotalEvents
FROM Events
GROUP BY Status;


-- 10. Total quantity used/sold for each service
SELECT 
    ServiceName,
    SUM(Quantity) AS TotalQuantity
FROM EventService
GROUP BY ServiceName;


-- 11. Addresses having more than 2 clients
SELECT 
    Address,
    COUNT(*) AS TotalClients
FROM Clients
GROUP BY Address
HAVING COUNT(*) > 2;


-- 12. Service categories containing more than 3 services
SELECT 
    ServiceType,
    COUNT(*) AS TotalServices
FROM ServiceItem
GROUP BY ServiceType
HAVING COUNT(*) > 3;


-- 13. Categories whose average service price is above 5,000
SELECT 
    ServiceType,
    AVG(UnitPrice) AS AveragePrice
FROM ServiceItem
GROUP BY ServiceType
HAVING AVG(UnitPrice) > 5000;


-- 14. Categories whose total quantity is greater than 100
SELECT 
    SI.ServiceType,
    SUM(ES.Quantity) AS TotalQuantity
FROM ServiceItem SI
JOIN EventService ES
    ON SI.ServiceName = ES.ServiceName
GROUP BY SI.ServiceType
HAVING SUM(ES.Quantity) > 100;


-- 15. Clients who have placed more than 2 events
SELECT 
    C.ClientID,
    C.ContactPerson,
    COUNT(E.EventID) AS TotalEvents
FROM Clients C
JOIN Events E
    ON C.ClientID = E.ClientID
GROUP BY 
    C.ClientID,
    C.ContactPerson
HAVING COUNT(E.EventID) > 2;


-- 16. Services whose total quantity is greater than 10
SELECT 
    ServiceName,
    SUM(Quantity) AS TotalQuantity
FROM EventService
GROUP BY ServiceName
HAVING SUM(Quantity) > 10;


-- 17. Events containing more than 5 items in total
SELECT 
    EventID,
    SUM(Quantity) AS TotalItems
FROM EventService
GROUP BY EventID
HAVING SUM(Quantity) > 5;


-- 18. Events whose total amount is greater than 10,000
SELECT 
    EventID,
    SUM(TotalCost) AS TotalAmount
FROM EventService
GROUP BY EventID
HAVING SUM(TotalCost) > 10000;


-- 19. Clients whose total payment amount is greater than 20,000
SELECT 
    C.ClientID,
    C.ContactPerson,
    SUM(P.Amount) AS TotalPaymentAmount
FROM Clients C
JOIN Payments P
    ON C.ClientID = P.ClientID
GROUP BY 
    C.ClientID,
    C.ContactPerson
HAVING SUM(P.Amount) > 20000;


-- 20. Services appearing in more than 2 different events
SELECT 
    ServiceName,
    COUNT(DISTINCT EventID) AS TotalEvents
FROM EventService
GROUP BY ServiceName
HAVING COUNT(DISTINCT EventID) > 2;


-- 21. Services whose price is greater than average service price
SELECT 
    ServiceItemID,
    ServiceName,
    UnitPrice
FROM ServiceItem
WHERE UnitPrice > 
(
    SELECT AVG(UnitPrice)
    FROM ServiceItem
);


-- 22. Most expensive service
SELECT *
FROM ServiceItem
WHERE UnitPrice =
(
    SELECT MAX(UnitPrice)
    FROM ServiceItem
);


-- 23. Least expensive service
SELECT *
FROM ServiceItem
WHERE UnitPrice =
(
    SELECT MIN(UnitPrice)
    FROM ServiceItem
);


-- 24. Clients who have placed at least one event
SELECT DISTINCT
    C.ClientID,
    C.ContactPerson
FROM Clients C
JOIN Events E
    ON C.ClientID = E.ClientID;


-- 25. Clients who have never placed an event
SELECT 
    C.ClientID,
    C.ContactPerson
FROM Clients C
LEFT JOIN Events E
    ON C.ClientID = E.ClientID
WHERE E.EventID IS NULL;


-- 26. Services that have never been ordered/used
SELECT 
    SI.ServiceItemID,
    SI.ServiceName,
    SI.ServiceType
FROM ServiceItem SI
LEFT JOIN EventService ES
    ON SI.ServiceName = ES.ServiceName
WHERE ES.ServiceID IS NULL;


-- 27. Clients who have at least one Completed event
SELECT DISTINCT
    C.ClientID,
    C.ContactPerson
FROM Clients C
JOIN Events E
    ON C.ClientID = E.ClientID
WHERE E.Status = 'Completed';


-- 28. Services whose price is greater than
-- the average price of their own category
SELECT 
    SI.ServiceItemID,
    SI.ServiceName,
    SI.ServiceType,
    SI.UnitPrice
FROM ServiceItem SI
WHERE SI.UnitPrice >
(
    SELECT AVG(SI2.UnitPrice)
    FROM ServiceItem SI2
    WHERE SI2.ServiceType = SI.ServiceType
);
GO