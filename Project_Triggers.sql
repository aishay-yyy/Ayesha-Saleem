CREATE TRIGGER trg_UpdateRemainingAmount
ON Payments
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM HallBooking H
        INNER JOIN (
            SELECT EventID, SUM(Amount) AS TotalPaid
            FROM inserted
            GROUP BY EventID
        ) P ON H.EventID = P.EventID
        WHERE P.TotalPaid > H.RemainingAmount
    )
    BEGIN
        THROW 50001, 'Payment exceeds remaining amount.', 1;
    END;

    UPDATE H
    SET H.RemainingAmount =
        H.RemainingAmount - P.TotalPaid
    FROM HallBooking H
    INNER JOIN (
        SELECT EventID, SUM(Amount) AS TotalPaid
        FROM inserted
        GROUP BY EventID
    ) P ON H.EventID = P.EventID;
END;
GO

CREATE TRIGGER trg_CheckHallBooking
ON HallBooking
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted I
        INNER JOIN HallBooking H
        ON I.HallID = H.HallID
        AND I.BookingDate = H.BookingDate
        AND I.HallBookingID <> H.HallBookingID
    )
    BEGIN
        THROW 50002, 'This hall is already booked on this date.', 1;
    END;
END;
GO

CREATE TRIGGER trg_CheckEventDate
ON Events
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM deleted)
       OR UPDATE(EventDate)
    BEGIN
        IF EXISTS (
            SELECT 1
            FROM inserted
            WHERE EventDate < CAST(GETDATE() AS DATE)
        )
        BEGIN
            THROW 50003, 'Past event dates are not allowed.', 1;
        END;
    END;
END;
GO

CREATE TABLE Client_Registration_Log
(
    Log_ID INT IDENTITY(1,1) PRIMARY KEY,
    ClientID INT,
    FamilyName VARCHAR(100),
    ContactPerson VARCHAR(100),
    Registration_Date DATETIME
);
GO

CREATE TRIGGER trg_ClientRegistrationLog
ON Clients
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Client_Registration_Log
    (
        ClientID,
        FamilyName,
        ContactPerson,
        Registration_Date
    )
    SELECT
        ClientID,
        FamilyName,
        ContactPerson,
        ISNULL(CreatedAt, GETDATE())
    FROM inserted;
END;
GO

-- Check Payment Trigger
SELECT * FROM HallBooking;

-- Check Hall Booking Trigger
SELECT * FROM HallBooking;

-- Check Client Registration Trigger
SELECT * FROM Client_Registration_Log;

-- Check Event Date Trigger
SELECT * FROM Events;