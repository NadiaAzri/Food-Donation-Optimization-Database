-- drop and create database

USE master;
GO
DROP DATABASE IF EXISTS fooddonationNYC;
GO

CREATE DATABASE fooddonationNYC;
GO

USE fooddonationNYC;
GO


-- create tables

-- neighborhoods
CREATE TABLE neighborhoods (
    neighborhood_id INT PRIMARY KEY IDENTITY,
    name VARCHAR(100) NOT NULL,
    borough VARCHAR(100) NOT NULL,
    population INT CHECK (population >= 0),
    food_insecurity_rate DECIMAL(5,2) CHECK (food_insecurity_rate >= 0 AND food_insecurity_rate <= 100),
    CONSTRAINT uq_neighborhood UNIQUE (name, borough)
);
GO

-- donors
CREATE TABLE donors (
    donor_id INT PRIMARY KEY IDENTITY,
    name VARCHAR(150) NOT NULL,
    type VARCHAR(100) NOT NULL,  
    address VARCHAR(200) NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    contact_name VARCHAR(100),
    contact_phone VARCHAR(30),
    neighborhood_id INT NOT NULL,
	registration_date DATETIME NOT NULL,
    CONSTRAINT fk_donors_neighborhood
        FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(neighborhood_id)
            ON DELETE NO ACTION
);
GO

-- receiver organizations
CREATE TABLE receiver_orgs (
    org_id INT PRIMARY KEY IDENTITY,
    name VARCHAR(150) NOT NULL,
    address VARCHAR(200) NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    contact_phone VARCHAR(30),
    neighborhood_id INT NOT NULL,
    CONSTRAINT fk_receiverorgs_neighborhood
        FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(neighborhood_id)
            ON DELETE NO ACTION,
    CONSTRAINT uq_receiverorg_name UNIQUE (name)
);
GO

-- volunteers
CREATE TABLE volunteers (
    volunteer_id INT PRIMARY KEY IDENTITY,
    org_id INT NOT NULL,
    name VARCHAR(150) NOT NULL,
    phone VARCHAR(30),
    email NVARCHAR(100),
    vehicle_type VARCHAR(50),
    availability VARCHAR(200),
    CONSTRAINT fk_volunteers_org
        FOREIGN KEY (org_id) REFERENCES receiver_orgs(org_id)
            ON DELETE NO ACTION
);
GO


-- donation centers
CREATE TABLE donation_centers (
    center_id INT PRIMARY KEY IDENTITY,
    name VARCHAR(150) NOT NULL,
    type VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    max_daily_capacity_lbs INT CHECK (max_daily_capacity_lbs > 0),
    neighborhood_id INT NOT NULL,
	registration_date DATETIME NOT NULL,
    CONSTRAINT fk_centers_neighborhood
        FOREIGN KEY (neighborhood_id) REFERENCES neighborhoods(neighborhood_id)
            ON DELETE NO ACTION
);
GO

-- donations
CREATE TABLE donations (
    donation_id INT PRIMARY KEY IDENTITY,
    donor_id INT NOT NULL,
    food_type VARCHAR(100) NOT NULL,
    quantity_lbs DECIMAL(10,2) NOT NULL CHECK (quantity_lbs > 0),
    ready_time DATETIME NOT NULL,
    expiration_time DATETIME NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'pending',
    CONSTRAINT fk_donations_donor
        FOREIGN KEY (donor_id) REFERENCES donors(donor_id)
            ON DELETE CASCADE,
    CHECK (expiration_time > ready_time)
);
GO


-- matches (includes pickup logs)
CREATE TABLE matches (
    match_id INT PRIMARY KEY IDENTITY,
    donation_id INT NOT NULL,
    org_id INT NOT NULL,
    center_id INT NOT NULL,
    volunteer_id INT NOT NULL,
    match_time DATETIME NOT NULL,
    pickup_time DATETIME,
    delivery_time DATETIME,
    route_description VARCHAR(300),
    issues VARCHAR(300),
    status VARCHAR(50) NOT NULL DEFAULT 'pending',

    CONSTRAINT fk_matches_donation
        FOREIGN KEY (donation_id) REFERENCES donations(donation_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_matches_org
        FOREIGN KEY (org_id) REFERENCES receiver_orgs(org_id)
            ON DELETE CASCADE,

    CONSTRAINT fk_matches_center
        FOREIGN KEY (center_id) REFERENCES donation_centers(center_id)
            ON DELETE NO ACTION,

    CONSTRAINT fk_matches_volunteer
        FOREIGN KEY (volunteer_id) REFERENCES volunteers(volunteer_id)
            ON DELETE NO ACTION,

    CHECK (delivery_time IS NULL OR pickup_time IS NOT NULL),
    CHECK (pickup_time IS NULL OR pickup_time >= match_time)
);
GO


-- insert sample data

-- neighborhoods
INSERT INTO neighborhoods (name, borough, population, food_insecurity_rate)
VALUES
('Harlem', 'Manhattan', 116000, 18.5),
('Astoria', 'Queens', 165000, 12.2),
('Williamsburg', 'Brooklyn', 151000, 14.1),
('Mott Haven', 'Bronx', 68000, 23.4),
('St. George', 'Staten Island', 53000, 10.5);
GO

-- donors
INSERT INTO donors 
(name, type, address, latitude, longitude, contact_name, contact_phone, neighborhood_id, registration_date)
VALUES
('Fresh Market Harlem', 'Grocery Store', '245 W 125th St, NY', 40.8100, -73.9500, 'Maria Lopez', '212-555-1001', 1,'2025-11-26 14:00'),
('Astoria Greens', 'Restaurant', '32-17 Broadway, Queens, NY', 40.7600, -73.9200, 'Samir Haddad', '718-555-2222', 2, '2025-11-26 14:00'),
('Williamsburg Bites', 'Café', '87 Bedford Ave, Brooklyn, NY', 40.7180, -73.9570, 'Alex Chen', '718-555-3333', 3, GETDATE()),
('Bronx Family Deli', 'Deli', '389 E 149th St, Bronx, NY', 40.8160, -73.9070, 'Jamal Wright', '347-555-0909', 4, GETDATE());
GO

-- receiver organizations
INSERT INTO receiver_orgs
(name, address, latitude, longitude, contact_phone, neighborhood_id)
VALUES
('City Harvest Harlem Hub', '110 E 125th St, NY', 40.8080, -73.9390, '212-555-4500', 1),
('Queens Food Rescue', '25-01 Astoria Blvd, Queens', 40.7740, -73.9130, '718-555-7788', 2),
('Brooklyn Food Connect', '200 Kent Ave, Brooklyn', 40.7160, -73.9650, '718-555-8899', 3);
GO

-- volunteers
INSERT INTO volunteers
(org_id, name, phone, email, vehicle_type, availability)
VALUES
(1, 'Daniel Roberts', '917-555-1111', 'danielr@rescue.org', 'Van', 'Mon-Fri'),
(1, 'Elena Martinez', '917-555-2222', 'elenam@rescue.org', 'Car', 'Weekends'),
(2, 'Ahmed Ali', '646-555-3333', 'ahmedali@rescue.org', 'Bike', 'Mon, Wed, Fri'),
(3, 'Rachel Green', '646-555-4444', 'rachel@rescue.org', 'Car', 'Tue-Thu');
GO

-- donation centers
INSERT INTO donation_centers
(name, type, address, latitude, longitude, max_daily_capacity_lbs, neighborhood_id, registration_date)
VALUES
('Harlem Shelter Kitchen', 'Soup Kitchen', '8 W 124th St, NY', 40.8070, -73.9430, 500, 1, '2025-11-26 14:00'),
('Astoria Community Pantry', 'Food Pantry', '28-15 33rd St, Queens', 40.7650, -73.9160, 300, 2, '2025-11-26 14:00'),
('Brooklyn Family Shelter', 'Shelter', '140 N 6th St, Brooklyn', 40.7160, -73.9610, 400, 3, GETDATE()),
('Mott Haven Food Hub', 'Community Fridge', '320 E 138th St, Bronx', 40.8110, -73.9210, 150, 4, GETDATE());
GO

-- donations
INSERT INTO donations
(donor_id, food_type, quantity_lbs, ready_time, expiration_time, status)
VALUES
(1, 'Produce Boxes', 120.5, '2025-11-26 10:00', '2025-11-26 14:00', 'delivered'),
(2, 'Prepared Meals', 45.0, '2025-11-26 11:30', '2025-11-26 15:00', 'delivered'),
(3, 'Baked Goods', 30.0, '2025-11-26 09:00', '2025-11-26 12:00', 'delivered'),
(4, 'Canned Items', 60.0, '2025-11-26 08:00', '2025-11-26 20:00', 'matched');
GO

-- matches
INSERT INTO matches
(donation_id, org_id, center_id, volunteer_id, match_time, pickup_time, delivery_time, route_description, issues, status)
VALUES
(1, 1, 1, 1, '2025-11-26 10:15', '2025-11-26 11:00', '2025-11-26 11:30', 'Harlem → City Harvest → Harlem Shelter Kitchen', NULL, 'delivered'),
(2, 2, 2, 3, '2025-11-26 11:45', '2025-11-26 12:10', '2025-11-26 12:40', 'Astoria Greens → Queens Rescue → Astoria Pantry', NULL, 'delivered'),
(3, 3, 3, 4, '2025-11-26 09:20', '2025-11-26 09:40', '2025-11-26 10:00', 'Williamsburg Bites → Brooklyn Connect → Brooklyn Shelter', NULL, 'delivered'),
(4, 1, 4, 2, '2025-11-26 08:30', NULL, NULL, 'Bronx Deli → Harlem Hub → Mott Haven Food Hub', 'Volunteer running late', 'pending');
GO


-- useful select statements using JOIN, GROUP BY, Aggregation func and CASE statments


SELECT * FROM neighborhoods;
SELECT donor_id, name, type, neighborhood_id, registration_date FROM donors;
SELECT center_id, name, type, max_daily_capacity_lbs FROM donation_centers;
SELECT donation_id, food_type, quantity_lbs, ready_time, status FROM donations;
SELECT match_id, donation_id, volunteer_id, status, delivery_time FROM matches;

-- donors and their neighborhoods
SELECT d.name AS donor, n.name AS neighborhood, n.borough
FROM donors d
LEFT JOIN neighborhoods n ON d.neighborhood_id = n.neighborhood_id;

-- all delivered donations
SELECT donation_id, donor_id, food_type, quantity_lbs, ready_time
FROM donations
WHERE status = 'delivered';

-- volunteer assignments
SELECT v.name AS volunteer, m.match_id, m.pickup_time, m.delivery_time
FROM matches m
JOIN volunteers v ON m.volunteer_id = v.volunteer_id;

-- all donations delivered to a specific center
SELECT m.match_id, d.food_type, d.quantity_lbs, c.name AS center
FROM matches m
JOIN donations d ON m.donation_id = d.donation_id
JOIN donation_centers c ON m.center_id = c.center_id;


-- all successful deliveries
SELECT
    D.name AS DonorName,
    DN.food_type,
    DN.quantity_lbs,
    DC.name AS DeliveryCenter,
    M.delivery_time
FROM
    matches M
JOIN
    donations DN ON M.donation_id = DN.donation_id
JOIN
    donors D ON DN.donor_id = D.donor_id
JOIN
    donation_centers DC ON M.center_id = DC.center_id
WHERE
    M.status = 'delivered';


-- volunteers and their assigned organization for pending pickups 
SELECT
    V.name AS VolunteerName,
    V.vehicle_type,
    O.name AS OrganizationName,
    DN.ready_time
FROM
    volunteers V
JOIN
    receiver_orgs O ON V.org_id = O.org_id
JOIN
    matches M ON V.volunteer_id = M.volunteer_id
JOIN
    donations DN ON M.donation_id = DN.donation_id
WHERE
    M.status = 'pending';


-- all Food Centers in high insecurity neighborhoods 
SELECT
    DC.name AS CenterName,
    N.name AS Neighborhood,
    N.food_insecurity_rate
FROM
    donation_centers DC
JOIN
    neighborhoods N ON DC.neighborhood_id = N.neighborhood_id
WHERE
    N.food_insecurity_rate > 15.00;


-- total quantity of food donated by each food type, ordered from most to least
SELECT
    food_type,
    SUM(quantity_lbs) AS TotalPoundsDonated
FROM
    donations
GROUP BY
    food_type
ORDER BY
    TotalPoundsDonated DESC;


-- count of deliveries handled by each receiver organization
SELECT
    O.name AS Organization,
    COUNT(M.match_id) AS TotalMatchesHandled
FROM
    receiver_orgs O
JOIN
    matches M ON O.org_id = M.org_id
GROUP BY
    O.name
ORDER BY
    TotalMatchesHandled DESC;


-- calculate the average size in lbs of delivered donations
SELECT
    AVG(DN.quantity_lbs) AS AverageDeliveredDonationSize
FROM
    donations DN
JOIN
    matches M ON DN.donation_id = M.donation_id
WHERE
    M.status = 'delivered';


-- finding the maximum capacity of any donation center
SELECT
    MAX(max_daily_capacity_lbs) AS MaxCenterCapacity
FROM
    donation_centers;


-- classifying neighborhood's insecurity level using CASE statement
SELECT
    name AS Neighborhood,
    food_insecurity_rate,
    CASE
        WHEN food_insecurity_rate >= 20.00 THEN 'Critical Need'
        WHEN food_insecurity_rate >= 10.00 THEN 'High Need'
        ELSE 'Moderate Need'
    END AS InsecurityLevel
FROM
    neighborhoods
ORDER BY
    food_insecurity_rate DESC;


-- calculate the Pickup Time delay
SELECT
    DN.donation_id,
    DN.ready_time,
    M.pickup_time,
    CASE
        WHEN M.pickup_time IS NOT NULL THEN DATEDIFF(minute, DN.ready_time, M.pickup_time)
        ELSE NULL 
    END AS PickupDelayMinutes
FROM
    donations DN
JOIN
    matches M ON DN.donation_id = M.donation_id
WHERE
    M.status IN ('delivered', 'picked_up');

GO


-- create views

-- general view
CREATE VIEW donation_flow AS
SELECT 
    m.match_id,
    d.food_type,
    d.quantity_lbs,
    donors.name AS donor_name,
    donation_centers.name AS center_name,
    volunteers.name AS volunteer_name,
    m.pickup_time,
    m.delivery_time,
    m.status
FROM matches m
JOIN donations d ON m.donation_id = d.donation_id
JOIN donors ON d.donor_id = donors.donor_id
JOIN donation_centers ON m.center_id = donation_centers.center_id
LEFT JOIN volunteers ON m.volunteer_id = volunteers.volunteer_id;
GO

-- volunteer workload
CREATE VIEW volunteer_workload AS
SELECT 
    v.name AS volunteer,
    COUNT(m.match_id) AS total_pickups,
    MIN(m.pickup_time) AS earliest_pickup,
    MAX(m.pickup_time) AS latest_pickup
FROM volunteers v
LEFT JOIN matches m ON v.volunteer_id = m.volunteer_id
GROUP BY v.name;
GO


SELECT * FROM donation_flow;
GO

SELECT * FROM volunteer_workload;
GO

-- showing centers in high insecurity neighborhoods
CREATE VIEW High_Need_Centers AS
SELECT
    DC.name AS CenterName,
    DC.type AS CenterType,
    DC.max_daily_capacity_lbs,
    N.name AS Neighborhood,
    N.borough,
    N.food_insecurity_rate
FROM
    donation_centers DC
JOIN
    neighborhoods N ON DC.neighborhood_id = N.neighborhood_id
WHERE
    N.food_insecurity_rate >= 15.00;
GO

SELECT * FROM High_Need_Centers;
GO

-- showing total pounds delivered by each volunteer
CREATE VIEW Volunteer_Performance AS
SELECT
    V.name AS VolunteerName,
    V.vehicle_type,
    O.name AS Organization,
    SUM(DN.quantity_lbs) AS TotalPoundsDelivered
FROM
    matches M
JOIN
    volunteers V ON M.volunteer_id = V.volunteer_id
JOIN
    receiver_orgs O ON V.org_id = O.org_id
JOIN
    donations DN ON M.donation_id = DN.donation_id
WHERE
    M.status = 'delivered'
GROUP BY
    V.name, V.vehicle_type, O.name;
GO

SELECT VolunteerName, TotalPoundsDelivered FROM Volunteer_Performance ORDER BY TotalPoundsDelivered DESC;
GO


-- calculates the number of days a donor has been registered 
-- dropping procedure if it exists
DROP PROC IF EXISTS Get_Donor_Registration_Days;
GO

CREATE PROC Get_Donor_Registration_Days
    @proc_donor_id INT,
    @proc_registration_days INT OUTPUT 
AS
    DECLARE @reg_date DATETIME;
    SELECT @reg_date = registration_date
    FROM donors
    WHERE donor_id = @proc_donor_id;
    
    SET @proc_registration_days = DATEDIFF(day, @reg_date, GETDATE());
GO

-- execution of the procedure 
DECLARE @RegDays INT;
EXEC Get_Donor_Registration_Days @proc_donor_id = 1, @proc_registration_days = @RegDays OUTPUT;
SELECT @RegDays AS DonorRegistrationDays; 
GO


-- loging the time a volunteer picks up a donation
DROP PROC IF EXISTS Log_Pickup;
GO

CREATE PROC Log_Pickup 
    @proc_match_id INT

AS
    UPDATE matches
    SET
        status = 'picked_up',
        pickup_time = GETDATE()
    WHERE
        match_id = @proc_match_id
        AND status = 'pending'
        AND pickup_time IS NULL;
GO

-- loging the time a volunteer delivers the donation
DROP PROC IF EXISTS Log_Delivery;
GO

CREATE PROC Log_Delivery 
    @proc_match_id INT
AS
    UPDATE matches
    SET
        status = 'delivered',
        delivery_time = GETDATE()
    WHERE
        match_id = @proc_match_id
        AND status = 'picked_up' 
        AND pickup_time IS NOT NULL
        AND delivery_time IS NULL; 

     UPDATE donations
     SET status = 'delivered'
     WHERE donation_id = (SELECT donation_id FROM matches WHERE match_id = @proc_match_id);
GO

-- using match ID 4 which is currently 'pending'
SELECT status, pickup_time, delivery_time FROM matches WHERE match_id = 4;
GO

EXEC Log_Pickup @proc_match_id = 4;
GO

SELECT status, pickup_time, delivery_time FROM matches WHERE match_id = 4;
GO

EXEC Log_Delivery @proc_match_id = 4;
GO

SELECT status, pickup_time, delivery_time FROM matches WHERE match_id = 4;
GO
