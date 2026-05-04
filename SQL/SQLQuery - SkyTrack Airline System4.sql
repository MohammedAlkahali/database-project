CREATE DATABASE SkyTrackAirlineSystem4;

USE SkyTrackAirlineSystem4;


-- 1. AIRPORT
CREATE TABLE Airport (
AirportID   INT          IDENTITY(1,1) PRIMARY KEY,
IATACode    VARCHAR(3)   NOT NULL UNIQUE,
Name        VARCHAR(100) NOT NULL,
City        VARCHAR(100) NOT NULL,
Country     VARCHAR(100) NOT NULL
);


-- 2. AIRCRAFT
CREATE TABLE Aircraft (
    AircraftID           INT          IDENTITY(1,1) PRIMARY KEY,
    RegistrationNumber   VARCHAR(20)  NOT NULL UNIQUE,
    Model                VARCHAR(100) NOT NULL,
    Manufacturer         VARCHAR(100) NOT NULL,
    Capacity             INT          NOT NULL,
    YearOfManufacture    INT,

    CONSTRAINT chk_Capacity CHECK (Capacity > 0)
);


-- 3. FLIGHT

CREATE TABLE Flight (
    FlightID             INT          IDENTITY(1,1) PRIMARY KEY,
    FlightNumber         VARCHAR(10)  NOT NULL UNIQUE,
    DepartureDateTime    DATETIME     NOT NULL,
    ArrivalDateTime      DATETIME     NOT NULL,
    Status               VARCHAR(20)  NOT NULL DEFAULT 'Scheduled',
    AircraftID           INT          NOT NULL,
    OriginAirportID      INT          NOT NULL,
    DestinationAirportID INT          NOT NULL,

    CONSTRAINT chk_Status CHECK (
        Status IN ('Scheduled', 'Delayed', 'Cancelled', 'Completed')
    ),

    CONSTRAINT chk_ArrivalAfterDeparture CHECK (
        ArrivalDateTime > DepartureDateTime
    ),

    CONSTRAINT fk_Flight_Aircraft
        FOREIGN KEY (AircraftID)
        REFERENCES Aircraft(AircraftID)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_Flight_Origin
        FOREIGN KEY (OriginAirportID)
        REFERENCES Airport(AirportID)
        ON DELETE NO ACTION ON UPDATE NO ACTION,

    CONSTRAINT fk_Flight_Destination
        FOREIGN KEY (DestinationAirportID)
        REFERENCES Airport(AirportID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);


-- 4. PASSENGER
CREATE TABLE Passenger (
    PassengerID   INT          IDENTITY(1,1) PRIMARY KEY,
    NationalID    VARCHAR(20)  NOT NULL UNIQUE,
    FullName      VARCHAR(100) NOT NULL,
    Email         VARCHAR(100) NOT NULL UNIQUE,
    Phone         VARCHAR(20),
    Nationality   VARCHAR(50)  NOT NULL,
    DateOfBirth   DATE         NOT NULL
);


-- 5. BOOKING
CREATE TABLE Booking (
    BookingID    INT           IDENTITY(1,1) PRIMARY KEY,
    SeatNumber   VARCHAR(10)   NOT NULL,
    Class        VARCHAR(20)   NOT NULL,
    Price        DECIMAL(10,2) NOT NULL,
    BookingDate  DATE          NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    PassengerID  INT           NOT NULL,
    FlightID     INT           NOT NULL,

    CONSTRAINT chk_Class CHECK (
        Class IN ('Economy', 'Business', 'First')
    ),

    CONSTRAINT chk_Price CHECK (Price > 0),

    CONSTRAINT fk_Booking_Passenger
        FOREIGN KEY (PassengerID)
        REFERENCES Passenger(PassengerID)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_Booking_Flight
        FOREIGN KEY (FlightID)
        REFERENCES Flight(FlightID)
        ON DELETE NO ACTION ON UPDATE NO ACTION
);


-- 6. CREW MEMBER
CREATE TABLE CrewMember (
    CrewMemberID  INT          IDENTITY(1,1) PRIMARY KEY,
    FullName      VARCHAR(100) NOT NULL,
    Role          VARCHAR(30)  NOT NULL,
    LicenseNumber VARCHAR(20)  NOT NULL UNIQUE,

    CONSTRAINT chk_Role CHECK (
        Role IN ('Pilot', 'Co-Pilot', 'Flight Attendant', 'Engineer')
    )
);


-- 7. FLIGHT CREW

CREATE TABLE FlightCrew (
    FlightID     INT NOT NULL,
    CrewMemberID INT NOT NULL,

    CONSTRAINT pk_FlightCrew
        PRIMARY KEY (FlightID, CrewMemberID),

    CONSTRAINT fk_FlightCrew_Flight
        FOREIGN KEY (FlightID)
        REFERENCES Flight(FlightID)
        ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_FlightCrew_CrewMember
        FOREIGN KEY (CrewMemberID)
        REFERENCES CrewMember(CrewMemberID)
        ON DELETE CASCADE ON UPDATE CASCADE
);




-- 1. AIRPORTS
INSERT INTO Airport (IATACode, Name, City, Country) VALUES
('MCT', 'Muscat International Airport',  'Muscat',      'Oman'),
('DXB', 'Dubai International Airport',   'Dubai',       'UAE'),
('DOH', 'Hamad International Airport',   'Doha',        'Qatar'),
('LHR', 'Heathrow Airport',              'London',      'United Kingdom'),
('KWI', 'Kuwait International Airport',  'Kuwait City', 'Kuwait'),
('CAI', 'Cairo International Airport',   'Cairo',       'Egypt');



-- 2. AIRCRAFT
INSERT INTO Aircraft (RegistrationNumber, Model, Manufacturer, Capacity, YearOfManufacture) VALUES
('A4O-AA', 'Boeing 737',   'Boeing',  180, 2015),
('A4O-BB', 'Airbus A320',  'Airbus',  160, 2018),
('A4O-CC', 'Boeing 787',   'Boeing',  250, 2020),
('A4O-DD', 'Airbus A380',  'Airbus',  520, 2017),
('A4O-EE', 'Embraer E175', 'Embraer', 80,  2019),
('A4O-FF', 'Boeing 777',   'Boeing',  350, 2016);



-- 3. FLIGHTS

INSERT INTO Flight (FlightNumber, DepartureDateTime, ArrivalDateTime, Status, AircraftID, OriginAirportID, DestinationAirportID) VALUES
('SK101', '2025-06-01 08:00', '2025-06-01 10:00', 'Scheduled', 1, 1, 2),  -- MCT → DXB
('SK102', '2025-06-01 11:00', '2025-06-01 13:30', 'Delayed',   2, 2, 3),  -- DXB → DOH
('SK103', '2025-06-02 06:00', '2025-06-02 13:00', 'Cancelled', 3, 1, 4),  -- MCT → LHR
('SK104', '2025-06-02 14:00', '2025-06-02 16:00', 'Completed', 4, 3, 6),  -- DOH → CAI
('SK105', '2025-06-03 09:00', '2025-06-03 11:00', 'Scheduled', 5, 6, 5),  -- CAI → KWI
('SK106', '2025-06-03 15:00', '2025-06-03 17:30', 'Completed', 6, 5, 1),  -- KWI → MCT
('SK107', '2025-06-04 07:00', '2025-06-04 09:00', 'Delayed',   1, 2, 5),  -- DXB → KWI
('SK108', '2025-06-04 12:00', '2025-06-04 19:00', 'Scheduled', 3, 4, 1);  -- LHR → MCT




-- 4. PASSENGERS
INSERT INTO Passenger (NationalID, FullName, Email, Phone, Nationality, DateOfBirth) VALUES
('OM1001', 'Mohammed Al-Kahali',  'mohammed@email.com', '+96891000001', 'Omani',     '1998-03-15'),
('AE2001', 'Sara Al-Mansoori',   'sara@email.com',     '+97150000002', 'Emirati',   '1995-07-22'),
('QA3001', 'Khalid Al-Thani',    'khalid@email.com',   '+97433000003', 'Qatari',    '1990-11-10'),
('GB4001', 'James Carter',       'james@email.com',    '+44700000004', 'British',   '1985-01-30'),
('EG5001', 'Layla Hassan',       'layla@email.com',    '+20100000005', 'Egyptian',  '2000-05-18'),
('KW6001', 'Fahad Al-Mutairi',   'fahad@email.com',    '+96550000006', 'Kuwaiti',   '1993-09-05'),
('JO7001', 'Rania Khalil',       'rania@email.com',    '+96200000007', 'Jordanian', '1997-12-25'),
('SA8001', 'Omar Al-Ghamdi',     'omar@email.com',     '+96600000008', 'Saudi',     '1988-04-14');




-- 5. BOOKINGS
INSERT INTO Booking (SeatNumber, Class, Price, BookingDate, PassengerID, FlightID) VALUES
('12A', 'Economy',  150.00, '2025-05-01', 1, 1),  -- Mohammed  → SK101
('5B',  'Business', 400.00, '2025-05-02', 2, 1),  -- Sara      → SK101
('3A',  'First',    800.00, '2025-05-02', 3, 2),  -- Khalid    → SK102
('22C', 'Economy',  120.00, '2025-05-03', 4, 2),  -- James     → SK102
('8D',  'Business', 350.00, '2025-05-03', 5, 3),  -- Layla     → SK103
('1A',  'First',    950.00, '2025-05-04', 6, 4),  -- Fahad     → SK104
('15B', 'Economy',  200.00, '2025-05-04', 7, 4),  -- Rania     → SK104
('9C',  'Business', 420.00, '2025-05-05', 8, 5),  -- Omar      → SK105
('6A',  'First',    870.00, '2025-05-05', 1, 6),  -- Mohammed  → SK106
('18D', 'Economy',  175.00, '2025-05-06', 2, 7);  -- Sara      → SK107




-- 6.
INSERT INTO CrewMember (FullName, Role, LicenseNumber) VALUES
('Captain Ali Hassan',        'Pilot',            'PIL-001'),
('First Officer Tariq',       'Co-Pilot',         'COP-002'),
('Engineer Salim Noor',       'Engineer',         'ENG-003'),
('Attendant Fatma Said',      'Flight Attendant', 'ATT-004'),
('Captain Nadia Al-Balushi',  'Pilot',            'PIL-005'),
('Attendant Yousuf Malik',    'Flight Attendant', 'ATT-006'),
('Engineer Hana Qasim',       'Engineer',         'ENG-007'),
('First Officer Reem Al-Ali', 'Co-Pilot',         'COP-008');




-- 7. 
INSERT INTO FlightCrew (FlightID, CrewMemberID) VALUES
(1, 1),  
(1, 2),  
(1, 4),  
(2, 5),  
(2, 6),  
(3, 1),  
(3, 3),  
(3, 4),  
(4, 5),  
(4, 7),  
(4, 6),  
(5, 1),  
(5, 4),  
(6, 5),  
(6, 8),  
(6, 6),  
(7, 1),  
(7, 4),  
(8, 5),  
(8, 6);  



SELECT * FROM FlightCrew;



SELECT 'Airport'    AS TableName, COUNT(*) AS TotalRows FROM Airport    UNION ALL
SELECT 'Aircraft'   AS TableName, COUNT(*) AS TotalRows FROM Aircraft   UNION ALL
SELECT 'Flight'     AS TableName, COUNT(*) AS TotalRows FROM Flight     UNION ALL
SELECT 'Passenger'  AS TableName, COUNT(*) AS TotalRows FROM Passenger  UNION ALL
SELECT 'Booking'    AS TableName, COUNT(*) AS TotalRows FROM Booking    UNION ALL
SELECT 'CrewMember' AS TableName, COUNT(*) AS TotalRows FROM CrewMember UNION ALL
SELECT 'FlightCrew' AS TableName, COUNT(*) AS TotalRows FROM FlightCrew;





--Basic Level
--1
SELECT FlightNumber, Status, DepartureDateTime
FROM Flight
ORDER BY DepartureDateTime ASC;


--2
SELECT *
FROM Passenger
ORDER BY FullName ASC;


--3
SELECT RegistrationNumber, Model, Manufacturer, Capacity
FROM Aircraft
ORDER BY Capacity DESC;


--4
SELECT DISTINCT Class
FROM Booking;


--5
SELECT FlightNumber, Status, DepartureDateTime
FROM Flight
WHERE Status = 'Delayed' OR Status = 'Cancelled';


--6
SELECT *
FROM Passenger
WHERE Nationality = 'Omani';


--7
SELECT *
FROM Airport
ORDER BY Country ASC;


--Medium Level
--1
SELECT F.FlightNumber, O.Name, D.Name FROM Flight F, Airport O, Airport D

WHERE F.OriginAirportID = O.AirportID
AND F.DestinationAirportID = D.AirportID

--2
SELECT B.BookingID, P.FullName, F.FlightNumber FROM Booking B, Passenger P, Flight F

WHERE B.PassengerID = P.PassengerID
AND B.FlightID = F.FlightID

--3
SELECT CM.FullName, CM.Role FROM CrewMember CM, FlightCrew FC, Flight F
WHERE FC.CrewMemberID = CM.CrewMemberID 
AND FC.FlightID = F.FlightID 
AND F.FlightNumber = 'SK101'

--4
SELECT F.Status, AIR.Model FROM Flight F, Aircraft AIR
WHERE F.AircraftID = AIR.AircraftID
AND F.Status = 'Completed'


--5
SELECT P.FullName, COUNT(B.BookingID) AS Total_Booking
FROM Passenger P, Booking B
WHERE P.PassengerID = B.PassengerID
GROUP BY P.FullName
ORDER BY Total_Booking DESC;

--6
SELECT Class, SUM (Price) AS [Total Revenue]
FROM Booking
 GROUP BY CLASS;


 --7
 SELECT
COUNT(f.FlightID) AS TotalFlights
FROM Flight , Aircraft ac
JOIN Flight f ON ac.AircraftID = f.AircraftID
GROUP BY ac.RegistrationNumber, ac.Model
ORDER BY TotalFlights DESC;


--8
SELECT
    f.FlightNumber,
    COUNT(b.BookingID) AS TotalBookings
FROM Flight f
JOIN Booking b ON f.FlightID = b.FlightID
GROUP BY f.FlightNumber
HAVING COUNT(b.BookingID) > 1
ORDER BY TotalBookings DESC;


--9
SELECT
    P.FullName       AS PassengerName,
    F.FlightNumber,
    O.Name           AS OriginAirport,
    D.Name           AS DestinationAirport,
    B.Class,
    B.Price
FROM Booking B, Passenger P, Flight F, Airport O, Airport D
WHERE B.PassengerID        = P.PassengerID
AND   B.FlightID           = F.FlightID
AND   F.OriginAirportID    = O.AirportID
AND   F.DestinationAirportID = D.AirportID;