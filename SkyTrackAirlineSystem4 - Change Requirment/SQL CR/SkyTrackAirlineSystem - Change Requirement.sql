USE SkyTrackAirlineSystem4;


--SkyTrack Airline System – CR-001: Physical Implementation

CREATE TABLE Airline (
    AirlineID    INT           IDENTITY(1,1) PRIMARY KEY,
    IATACode     VARCHAR(10)   NOT NULL UNIQUE,
    Name         VARCHAR(100)  NOT NULL UNIQUE,
    Country      VARCHAR(100)  NOT NULL,
    ContactEmail VARCHAR(100)  NOT NULL UNIQUE
);

CREATE TABLE Gate (
    GateID    INT          IDENTITY(1,1) PRIMARY KEY,
    GateCode  VARCHAR(10)  NOT NULL,
    Terminal  VARCHAR(50)  NOT NULL,
    AirportID INT          NOT NULL,

    CONSTRAINT uq_Gate_Code_Airport UNIQUE (GateCode, AirportID),

    CONSTRAINT fk_Gate_Airport
        FOREIGN KEY (AirportID)
        REFERENCES Airport(AirportID)
        ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE Baggage (
    BaggageID INT           IDENTITY(1,1) PRIMARY KEY,
    TagNumber VARCHAR(20)   NOT NULL UNIQUE,
    WeightKg  DECIMAL(5,2)  NOT NULL,
    Type      VARCHAR(10)   NOT NULL,
    BookingID INT           NOT NULL,

    CONSTRAINT chk_Baggage_Weight CHECK (WeightKg > 0),

    CONSTRAINT chk_Baggage_Type CHECK (
        Type IN ('Cabin', 'Checked')
    ),

    CONSTRAINT fk_Baggage_Booking
        FOREIGN KEY (BookingID)
        REFERENCES Booking(BookingID)
        ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE FlightDelayLog (
    DelayID         INT          IDENTITY(1,1) PRIMARY KEY,
    Reason          VARCHAR(255) NOT NULL,
    DurationMinutes INT          NOT NULL,
    RecordedAt      DATETIME     NOT NULL,
    FlightID        INT          NOT NULL,

    CONSTRAINT chk_Delay_Duration CHECK (DurationMinutes > 0),

    CONSTRAINT fk_DelayLog_Flight
        FOREIGN KEY (FlightID)
        REFERENCES Flight(FlightID)
        ON DELETE CASCADE ON UPDATE CASCADE
);




ALTER TABLE Flight ADD AirlineID INT NULL;


ALTER TABLE Flight ADD GateID INT NULL;


ALTER TABLE Flight
ADD CONSTRAINT fk_Flight_Airline
FOREIGN KEY (AirlineID)
REFERENCES Airline(AirlineID)
ON DELETE NO ACTION ON UPDATE CASCADE;


ALTER TABLE Flight
ADD CONSTRAINT fk_Flight_Gate
    FOREIGN KEY (GateID)
    REFERENCES Gate(GateID)
    ON DELETE SET NULL ON UPDATE CASCADE;



--Task 4 — Insert Sample Data

INSERT INTO Airline (IATACode, Name, Country, ContactEmail) VALUES
('WY',  'Oman Air',          'Oman',          'info@omanair.com'),
('EK',  'Emirates',          'UAE',           'info@emirates.com'),
('QR',  'Qatar Airways',     'Qatar',         'info@qatarairways.com'),
('BA',  'British Airways',   'United Kingdom','info@britishairways.com'),
('MS',  'EgyptAir',          'Egypt',         'info@egyptair.com');


INSERT INTO Gate (GateCode, Terminal, AirportID) VALUES
('A1', 'Terminal 1', 1),   
('A2', 'Terminal 1', 1),   
('A3', 'Terminal 2', 1),   
('B1', 'Terminal 1', 2),   
('B2', 'Terminal 2', 2),   
('B3', 'Terminal 3', 2),   
('C1', 'Terminal 1', 3),   
('C2', 'Terminal 2', 3),   
('D1', 'Terminal 1', 4);  


UPDATE Flight SET AirlineID = 1, GateID = 1 WHERE FlightID = 1; -- SK101 MCT→DXB, Oman Air, Gate A1
UPDATE Flight SET AirlineID = 2, GateID = 4 WHERE FlightID = 2; -- SK102 DXB→DOH, Emirates, Gate B1
UPDATE Flight SET AirlineID = 1, GateID = 2 WHERE FlightID = 3; -- SK103 MCT→LHR, Oman Air, Gate A2
UPDATE Flight SET AirlineID = 3, GateID = 7 WHERE FlightID = 4; -- SK104 DOH→CAI, Qatar Airways, Gate C1
UPDATE Flight SET AirlineID = 5, GateID = NULL WHERE FlightID = 5; -- SK105 CAI→KWI, EgyptAir, no gate yet
UPDATE Flight SET AirlineID = 1, GateID = 3 WHERE FlightID = 6; -- SK106 KWI→MCT, Oman Air, Gate A3
UPDATE Flight SET AirlineID = 2, GateID = 5 WHERE FlightID = 7; -- SK107 DXB→KWI, Emirates, Gate B2
UPDATE Flight SET AirlineID = 4, GateID = 9 WHERE FlightID = 8; -- SK108 LHR→MCT, British Airways, Gate D1


SELECT FlightID, FlightNumber, AirlineID, GateID 
FROM Flight;


ALTER TABLE Flight
ALTER COLUMN AirlineID INT NOT NULL;

SELECT FlightID, FlightNumber, AirlineID, GateID FROM Flight;

INSERT INTO Baggage (TagNumber, WeightKg, Type, BookingID) VALUES
('TAG-001', 7.5,  'Cabin',   1),
('TAG-002', 23.0, 'Checked', 1),
('TAG-003', 6.0,  'Cabin',   2),
('TAG-004', 25.0, 'Checked', 2),
('TAG-005', 8.0,  'Cabin',   3),
('TAG-006', 20.0, 'Checked', 4),
('TAG-007', 22.0, 'Checked', 5),
('TAG-008', 7.0,  'Cabin',   6),
('TAG-009', 30.0, 'Checked', 6),
('TAG-010', 5.5,  'Cabin',   7),
('TAG-011', 18.0, 'Checked', 8),
('TAG-012', 9.0,  'Cabin',   9);


SELECT * FROM Baggage;


INSERT INTO FlightDelayLog (Reason, DurationMinutes, RecordedAt, FlightID) VALUES
('Air traffic control hold',  45,  '2025-06-01 10:30', 2),
('Bad weather at origin',     90,  '2025-06-01 12:00', 2),
('Technical fault on aircraft',120, '2025-06-02 05:00', 3),
('Crew availability issue',   60,  '2025-06-04 06:30', 7);



-- CR-001: Basic Queries
-- 1
SELECT Name, Country
FROM Airline
ORDER BY Name ASC;


-- 2
SELECT
    G.GateCode,
    G.Terminal,
    A.Name AS AirportName,
    A.City
FROM Gate G
JOIN Airport A ON G.AirportID = A.AirportID;


-- 3
SELECT TagNumber, Type, WeightKg
FROM Baggage
ORDER BY WeightKg DESC;


-- 4
SELECT
    D.DelayID,
    F.FlightNumber,
    D.Reason,
    D.DurationMinutes,
    D.RecordedAt
FROM FlightDelayLog D
JOIN Flight F ON D.FlightID = F.FlightID
ORDER BY D.RecordedAt ASC;


-- 5
SELECT FlightNumber, Status, DepartureDateTime
FROM Flight
WHERE GateID IS NULL;



--CR-001: Medium Level

--1
SELECT F.FlightNumber, AL.Name, G.GateCode
FROM Flight F, Airline AL, Gate G
WHERE F.AirlineID = AL.AirlineID
AND F.GateID = G.GateID;

--2
SELECT B.TagNumber, B.Type, B.WeightKg, P.FullName, F.FlightNumber
FROM Baggage B, Booking BK, Passenger P, Flight F
WHERE B.BookingID = BK.BookingID
AND BK.PassengerID = P.PassengerID
AND BK.FlightID = F.FlightID;

--3
SELECT BK.BookingID, P.FullName, COUNT(B.BaggageID) AS BaggageCount
FROM Baggage B, Booking BK, Passenger P
WHERE B.BookingID = BK.BookingID
AND BK.PassengerID = P.PassengerID
GROUP BY BK.BookingID, P.FullName
ORDER BY BaggageCount DESC;

--4
SELECT F.FlightNumber, AL.Name, D.Reason, D.DurationMinutes
FROM FlightDelayLog D, Flight F, Airline AL
WHERE D.FlightID = F.FlightID
AND F.AirlineID = AL.AirlineID;

--5
SELECT F.FlightNumber, SUM(B.WeightKg) AS TotalCheckedWeight
FROM Baggage B, Booking BK, Flight F
WHERE B.BookingID = BK.BookingID
AND BK.FlightID = F.FlightID
AND B.Type = 'Checked'
GROUP BY F.FlightNumber
ORDER BY TotalCheckedWeight DESC;

--6
SELECT AL.Name, COUNT(F.FlightID) AS TotalFlights
FROM Airline AL, Flight F
WHERE AL.AirlineID = F.AirlineID
GROUP BY AL.Name
ORDER BY TotalFlights DESC;

--7
SELECT F.FlightNumber, COUNT(D.DelayID) AS TotalDelays
FROM Flight F, FlightDelayLog D
WHERE F.FlightID = D.FlightID
GROUP BY F.FlightNumber
HAVING COUNT(D.DelayID) > 1
ORDER BY TotalDelays DESC;