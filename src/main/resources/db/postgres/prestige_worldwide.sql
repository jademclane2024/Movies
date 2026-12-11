-- Prestige Worldwide
-- Week 11 Personal Project
-- Jade McLane
-- PostgreSQL Database

BEGIN;

-- ==========================================
-- SECTION 1: DATABASE STRUCTURE
-- ==========================================

-- Geographic regions
CREATE TABLE IF NOT EXISTS regions (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
    );

-- World currencies
CREATE TABLE IF NOT EXISTS currencies (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(3) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    symbol VARCHAR(10)
    );

-- Languages
CREATE TABLE IF NOT EXISTS languages (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
    );

-- Countries and destinations
CREATE TABLE IF NOT EXISTS destinations (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country VARCHAR(100) NOT NULL,
    capital VARCHAR(100) NOT NULL,
    region VARCHAR(100),
    currency_code VARCHAR(10),
    language VARCHAR(100)
    );

-- Add normalized foreign keys to the existing table
ALTER TABLE destinations
    ADD COLUMN IF NOT EXISTS region_id INTEGER
    REFERENCES regions(id),
    ADD COLUMN IF NOT EXISTS currency_id INTEGER
    REFERENCES currencies(id);

-- Country and language join table
CREATE TABLE IF NOT EXISTS destination_languages (
    destination_id INTEGER NOT NULL REFERENCES destinations(id),
    language_id INTEGER NOT NULL REFERENCES languages(id),
    is_official BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (destination_id, language_id)
    );

-- Cities
CREATE TABLE IF NOT EXISTS cities (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    destination_id INTEGER NOT NULL REFERENCES destinations(id),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6),
    UNIQUE (destination_id, name)
    );

-- Airports
CREATE TABLE IF NOT EXISTS airports (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_id INTEGER NOT NULL REFERENCES cities(id),
    name VARCHAR(200) NOT NULL,
    iata_code VARCHAR(3) NOT NULL UNIQUE
    );

-- Seasons
CREATE TABLE IF NOT EXISTS seasons (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(20) NOT NULL UNIQUE
    );

-- Seasonal city information
CREATE TABLE IF NOT EXISTS city_seasons (
    city_id INTEGER NOT NULL REFERENCES cities(id),
    season_id INTEGER NOT NULL REFERENCES seasons(id),
    average_high_f INTEGER,
    average_low_f INTEGER,
    estimated_flight_usd DECIMAL(10,2),
    estimated_hotel_usd DECIMAL(10,2),
    weather_description TEXT,
    travel_recommendation TEXT,
    PRIMARY KEY (city_id, season_id)
    );

-- Travel advisory classifications
CREATE TABLE IF NOT EXISTS advisory_levels (
    id INTEGER PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    CHECK (id BETWEEN 1 AND 4)
    );

-- Country travel advisories
CREATE TABLE IF NOT EXISTS travel_advisories (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    destination_id INTEGER NOT NULL REFERENCES destinations(id),
    advisory_level_id INTEGER NOT NULL REFERENCES advisory_levels(id),
    description TEXT NOT NULL,
    last_updated DATE,
    source_url TEXT,
    UNIQUE (destination_id)
    );

-- Vaccinations
CREATE TABLE IF NOT EXISTS vaccinations (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
    );

-- Country and vaccination join table
CREATE TABLE IF NOT EXISTS destination_vaccinations (
    destination_id INTEGER NOT NULL REFERENCES destinations(id),
    vaccination_id INTEGER NOT NULL REFERENCES vaccinations(id),
    recommendation TEXT NOT NULL,
    PRIMARY KEY (destination_id, vaccination_id)
    );

-- Cultural guideline categories
CREATE TABLE IF NOT EXISTS cultural_categories (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
    );

-- Country-specific cultural guidelines
CREATE TABLE IF NOT EXISTS cultural_guidelines (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    destination_id INTEGER NOT NULL REFERENCES destinations(id),
    category_id INTEGER NOT NULL REFERENCES cultural_categories(id),
    description TEXT NOT NULL,
    UNIQUE (destination_id, category_id)
    );

-- Tourist attractions
CREATE TABLE IF NOT EXISTS attractions (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    city_id INTEGER NOT NULL REFERENCES cities(id),
    name VARCHAR(200) NOT NULL,
    description TEXT,
    estimated_admission_usd DECIMAL(10,2),
    UNIQUE (city_id, name)
    );

-- ==========================================
-- SECTION 2: SEED DATA
-- ==========================================

-- Geographic regions
INSERT INTO regions (name)
VALUES
    ('Asia'),
    ('Europe'),
    ('Oceania'),
    ('North America'),
    ('South America')
    ON CONFLICT DO NOTHING;

-- Currencies
INSERT INTO currencies (code, name, symbol)
VALUES
    ('JPY', 'Japanese Yen', '¥'),
    ('EUR', 'Euro', '€'),
    ('KRW', 'South Korean Won', '₩'),
    ('AUD', 'Australian Dollar', 'A$'),
    ('CAD', 'Canadian Dollar', 'C$'),
    ('BRL', 'Brazilian Real', 'R$'),
    ('MXN', 'Mexican Peso', 'Mex$')
    ON CONFLICT DO NOTHING;

-- Languages
INSERT INTO languages (name)
VALUES
    ('Japanese'),
    ('Italian'),
    ('French'),
    ('German'),
    ('Spanish'),
    ('Korean'),
    ('English'),
    ('Portuguese')
    ON CONFLICT DO NOTHING;

-- Seasons
INSERT INTO seasons (name)
VALUES
    ('Spring'),
    ('Summer'),
    ('Fall'),
    ('Winter')
    ON CONFLICT DO NOTHING;

-- Travel advisory classifications
INSERT INTO advisory_levels (id, name, description)
VALUES
    (1, 'Exercise Normal Precautions',
     'Follow standard travel safety precautions.'),
    (2, 'Exercise Increased Caution',
     'Be aware of heightened safety and security risks.'),
    (3, 'Reconsider Travel',
     'Consider postponing travel due to serious risks.'),
    (4, 'Do Not Travel',
     'Travel is strongly discouraged due to severe risks.')
    ON CONFLICT DO NOTHING;

-- Vaccinations
INSERT INTO vaccinations (name, description)
VALUES
    ('Routine Vaccinations', 'Standard age-appropriate immunizations.'),
    ('Hepatitis A', 'Protection against hepatitis A infection.'),
    ('Hepatitis B', 'Protection against hepatitis B infection.'),
    ('Typhoid', 'Protection against typhoid fever.'),
    ('Rabies', 'Protection against rabies infection.'),
    ('Japanese Encephalitis', 'Protection against Japanese encephalitis.'),
    ('Yellow Fever', 'Protection against yellow fever.'),
    ('Influenza', 'Protection against seasonal influenza.'),
    ('COVID-19', 'Protection against COVID-19.')
    ON CONFLICT DO NOTHING;

-- Cultural guideline categories
INSERT INTO cultural_categories (name)
VALUES
    ('Clothing'),
    ('Dining Etiquette'),
    ('Greetings'),
    ('Tipping'),
    ('Public Behavior'),
    ('Religious Customs'),
    ('Transportation Etiquette'),
    ('General Customs')
    ON CONFLICT DO NOTHING;

-- Countries
-- Preserve existing records and insert missing countries if needed
INSERT INTO destinations
(country, capital, region, currency_code, language)
SELECT v.*
FROM (VALUES
          ('Japan', 'Tokyo', 'Asia', 'JPY', 'Japanese'),
          ('Italy', 'Rome', 'Europe', 'EUR', 'Italian'),
          ('France', 'Paris', 'Europe', 'EUR', 'French'),
          ('Germany', 'Berlin', 'Europe', 'EUR', 'German'),
          ('Spain', 'Madrid', 'Europe', 'EUR', 'Spanish'),
          ('South Korea', 'Seoul', 'Asia', 'KRW', 'Korean'),
          ('Australia', 'Canberra', 'Oceania', 'AUD', 'English'),
          ('Canada', 'Ottawa', 'North America', 'CAD', 'English'),
          ('Brazil', 'Brasilia', 'South America', 'BRL', 'Portuguese'),
          ('Mexico', 'Mexico City', 'North America', 'MXN', 'Spanish')
     ) AS v(country, capital, region, currency_code, language)
WHERE NOT EXISTS (
    SELECT 1 FROM destinations d
    WHERE d.country = v.country
);

-- Connect destinations to geographic regions
UPDATE destinations d
SET region_id = r.id
    FROM regions r
WHERE d.region = r.name;

-- Connect destinations to currencies
UPDATE destinations d
SET currency_id = c.id
    FROM currencies c
WHERE d.currency_code = c.code;

-- Connect destinations to languages
INSERT INTO destination_languages
(destination_id, language_id, is_official)
SELECT d.id, l.id,
       d.country NOT IN ('Australia', 'Mexico')
FROM destinations d
         JOIN languages l ON d.language = l.name
    ON CONFLICT DO NOTHING;

-- Additional languages
INSERT INTO destination_languages
(destination_id, language_id, is_official)
SELECT d.id, l.id, TRUE
FROM destinations d
         CROSS JOIN languages l
WHERE d.country = 'Canada'
  AND l.name = 'French'
    ON CONFLICT DO NOTHING;

-- Major cities
INSERT INTO cities
(destination_id, name, description, latitude, longitude)
SELECT d.id, v.name, v.description, v.latitude, v.longitude
FROM (VALUES

          -- Japan
          ('Japan', 'Tokyo', 'Capital city known for technology, shopping and entertainment.', 35.6762, 139.6503),
          ('Japan', 'Osaka', 'Popular culinary destination with vibrant nightlife.', 34.6937, 135.5023),
          ('Japan', 'Kyoto', 'Historic city known for temples, gardens and traditional architecture.', 35.0116, 135.7681),

          -- Italy
          ('Italy', 'Rome', 'Capital city featuring ancient ruins and historic landmarks.', 41.9028, 12.4964),
          ('Italy', 'Florence', 'Renaissance art, architecture and Tuscan cuisine.', 43.7696, 11.2558),
          ('Italy', 'Venice', 'Historic city famous for canals and gondolas.', 45.4408, 12.3155),

          -- France
          ('France', 'Paris', 'Capital city known for art, fashion and architecture.', 48.8566, 2.3522),
          ('France', 'Nice', 'Mediterranean coastal destination.', 43.7102, 7.2620),
          ('France', 'Lyon', 'Historic city celebrated for French cuisine.', 45.7640, 4.8357),

          -- Germany
          ('Germany', 'Berlin', 'Capital city with historic landmarks and modern culture.', 52.5200, 13.4050),
          ('Germany', 'Munich', 'Bavarian culture, architecture and festivals.', 48.1351, 11.5820),
          ('Germany', 'Frankfurt', 'Major financial and transportation center.', 50.1109, 8.6821),

          -- Spain
          ('Spain', 'Madrid', 'Capital city featuring museums and historic plazas.', 40.4168, -3.7038),
          ('Spain', 'Barcelona', 'Coastal city known for distinctive architecture.', 41.3874, 2.1686),
          ('Spain', 'Seville', 'Historic Andalusian city known for flamenco.', 37.3891, -5.9845),

          -- South Korea
          ('South Korea', 'Seoul', 'Capital city combining modern technology and historic palaces.', 37.5665, 126.9780),
          ('South Korea', 'Busan', 'Coastal city known for beaches and seafood markets.', 35.1796, 129.0756),
          ('South Korea', 'Jeju', 'Island destination featuring volcanic landscapes.', 33.4996, 126.5312),

          -- Australia
          ('Australia', 'Sydney', 'Harbor city known for iconic architecture and beaches.', -33.8688, 151.2093),
          ('Australia', 'Melbourne', 'Cultural center known for art and coffee.', -37.8136, 144.9631),
          ('Australia', 'Canberra', 'Capital city featuring national museums and government buildings.', -35.2809, 149.1300),

          -- Canada
          ('Canada', 'Toronto', 'Major multicultural city with entertainment and landmarks.', 43.6532, -79.3832),
          ('Canada', 'Vancouver', 'Coastal city surrounded by mountains and forests.', 49.2827, -123.1207),
          ('Canada', 'Ottawa', 'Capital city featuring national museums and historic buildings.', 45.4215, -75.6972),

          -- Brazil
          ('Brazil', 'Rio de Janeiro', 'Coastal city known for beaches and mountain scenery.', -22.9068, -43.1729),
          ('Brazil', 'Sao Paulo', 'Major metropolitan center known for culture and dining.', -23.5505, -46.6333),
          ('Brazil', 'Brasilia', 'Capital city known for modernist architecture.', -15.7939, -47.8828),

          -- Mexico
          ('Mexico', 'Mexico City', 'Capital city featuring museums and historic architecture.', 19.4326, -99.1332),
          ('Mexico', 'Cancun', 'Caribbean destination known for beaches and resorts.', 21.1619, -86.8515),
          ('Mexico', 'Guadalajara', 'Cultural destination known for mariachi and traditional cuisine.', 20.6597, -103.3496)

     ) AS v(country, name, description, latitude, longitude)
         JOIN destinations d ON d.country = v.country
    ON CONFLICT DO NOTHING;

-- Major airports
INSERT INTO airports (city_id, name, iata_code)
SELECT c.id, v.airport_name, v.iata_code
FROM (VALUES

          -- Japan
          ('Japan', 'Tokyo', 'Haneda Airport', 'HND'),
          ('Japan', 'Tokyo', 'Narita International Airport', 'NRT'),
          ('Japan', 'Osaka', 'Kansai International Airport', 'KIX'),

          -- Italy
          ('Italy', 'Rome', 'Leonardo da Vinci International Airport', 'FCO'),
          ('Italy', 'Florence', 'Florence Airport', 'FLR'),
          ('Italy', 'Venice', 'Venice Marco Polo Airport', 'VCE'),

          -- France
          ('France', 'Paris', 'Charles de Gaulle Airport', 'CDG'),
          ('France', 'Nice', 'Nice Cote d Azur Airport', 'NCE'),
          ('France', 'Lyon', 'Lyon Saint Exupery Airport', 'LYS'),

          -- Germany
          ('Germany', 'Berlin', 'Berlin Brandenburg Airport', 'BER'),
          ('Germany', 'Munich', 'Munich Airport', 'MUC'),
          ('Germany', 'Frankfurt', 'Frankfurt Airport', 'FRA'),

          -- Spain
          ('Spain', 'Madrid', 'Adolfo Suarez Madrid Barajas Airport', 'MAD'),
          ('Spain', 'Barcelona', 'Barcelona El Prat Airport', 'BCN'),
          ('Spain', 'Seville', 'Seville Airport', 'SVQ'),

          -- South Korea
          ('South Korea', 'Seoul', 'Incheon International Airport', 'ICN'),
          ('South Korea', 'Busan', 'Gimhae International Airport', 'PUS'),
          ('South Korea', 'Jeju', 'Jeju International Airport', 'CJU'),

          -- Australia
          ('Australia', 'Sydney', 'Sydney Airport', 'SYD'),
          ('Australia', 'Melbourne', 'Melbourne Airport', 'MEL'),
          ('Australia', 'Canberra', 'Canberra Airport', 'CBR'),

          -- Canada
          ('Canada', 'Toronto', 'Toronto Pearson International Airport', 'YYZ'),
          ('Canada', 'Vancouver', 'Vancouver International Airport', 'YVR'),
          ('Canada', 'Ottawa', 'Ottawa International Airport', 'YOW'),

          -- Brazil
          ('Brazil', 'Rio de Janeiro', 'Galeao International Airport', 'GIG'),
          ('Brazil', 'Sao Paulo', 'Guarulhos International Airport', 'GRU'),
          ('Brazil', 'Brasilia', 'Brasilia International Airport', 'BSB'),

          -- Mexico
          ('Mexico', 'Mexico City', 'Benito Juarez International Airport', 'MEX'),
          ('Mexico', 'Cancun', 'Cancun International Airport', 'CUN'),
          ('Mexico', 'Guadalajara', 'Guadalajara International Airport', 'GDL')

     ) AS v(country, city, airport_name, iata_code)
         JOIN destinations d ON d.country = v.country
         JOIN cities c ON c.destination_id = d.id
    AND c.name = v.city
    ON CONFLICT DO NOTHING;

-- Seasonal weather and estimated travel costs
-- Illustrative seed data, not live travel quotes or verified climate averages.
-- Temperatures are in Fahrenheit.
-- Flights represent estimated round-trip economy airfare from the US.
-- Hotels represent estimated nightly room rates in USD.

WITH city_baselines AS (
    SELECT *
    FROM (VALUES
              -- Country, City, Spring High, Spring Low,
              -- Summer High, Summer Low, Fall High, Fall Low,
              -- Winter High, Winter Low, Base Flight, Base Hotel

              -- Japan
              ('Japan', 'Tokyo', 65, 50, 86, 73, 70, 55, 50, 36, 950, 120),
              ('Japan', 'Osaka', 67, 51, 89, 75, 72, 57, 51, 37, 1000, 95),
              ('Japan', 'Kyoto', 66, 49, 89, 73, 70, 54, 49, 34, 1000, 110),

              -- Italy
              ('Italy', 'Rome', 68, 49, 87, 66, 72, 54, 55, 39, 750, 130),
              ('Italy', 'Florence', 67, 47, 88, 65, 70, 51, 51, 36, 850, 125),
              ('Italy', 'Venice', 63, 46, 83, 65, 66, 50, 45, 33, 800, 150),

              -- France
              ('France', 'Paris', 61, 44, 77, 58, 61, 47, 45, 35, 700, 150),
              ('France', 'Nice', 64, 50, 81, 67, 69, 55, 55, 43, 850, 130),
              ('France', 'Lyon', 63, 44, 81, 60, 62, 46, 44, 33, 850, 100),

              -- Germany
              ('Germany', 'Berlin', 58, 40, 75, 57, 57, 43, 38, 28, 750, 100),
              ('Germany', 'Munich', 58, 39, 74, 55, 57, 40, 37, 25, 800, 120),
              ('Germany', 'Frankfurt', 61, 42, 77, 58, 60, 44, 41, 30, 700, 105),

              -- Spain
              ('Spain', 'Madrid', 66, 45, 89, 65, 68, 48, 50, 34, 700, 100),
              ('Spain', 'Barcelona', 65, 50, 83, 69, 71, 56, 56, 42, 750, 125),
              ('Spain', 'Seville', 75, 53, 97, 71, 79, 57, 62, 43, 850, 95),

              -- South Korea
              ('South Korea', 'Seoul', 64, 44, 84, 71, 65, 47, 35, 20, 950, 95),
              ('South Korea', 'Busan', 64, 49, 82, 71, 69, 53, 46, 32, 1050, 85),
              ('South Korea', 'Jeju', 65, 51, 83, 72, 70, 57, 48, 38, 1100, 90),

              -- Australia
              ('Australia', 'Sydney', 72, 56, 80, 66, 72, 58, 62, 47, 1300, 150),
              ('Australia', 'Melbourne', 66, 49, 79, 58, 68, 51, 56, 43, 1350, 130),
              ('Australia', 'Canberra', 66, 43, 82, 55, 66, 44, 53, 32, 1450, 110),

              -- Canada
              ('Canada', 'Toronto', 54, 37, 79, 62, 58, 43, 30, 18, 350, 140),
              ('Canada', 'Vancouver', 56, 43, 73, 56, 56, 44, 45, 35, 450, 150),
              ('Canada', 'Ottawa', 54, 34, 79, 59, 55, 38, 24, 9, 450, 115),

              -- Brazil
              ('Brazil', 'Rio de Janeiro', 82, 69, 88, 75, 82, 70, 77, 64, 850, 95),
              ('Brazil', 'Sao Paulo', 77, 62, 83, 68, 77, 62, 72, 55, 800, 80),
              ('Brazil', 'Brasilia', 84, 65, 81, 65, 81, 63, 79, 56, 950, 75),

              -- Mexico
              ('Mexico', 'Mexico City', 79, 53, 75, 56, 73, 51, 70, 43, 450, 85),
              ('Mexico', 'Cancun', 87, 73, 91, 77, 87, 74, 82, 68, 400, 140),
              ('Mexico', 'Guadalajara', 86, 55, 83, 63, 80, 57, 77, 45, 500, 75)

         ) AS v(
                country, city,
                spring_high, spring_low,
                summer_high, summer_low,
                fall_high, fall_low,
                winter_high, winter_low,
                base_flight, base_hotel
        )
)

INSERT INTO city_seasons (
    city_id,
    season_id,
    average_high_f,
    average_low_f,
    estimated_flight_usd,
    estimated_hotel_usd,
    weather_description,
    travel_recommendation
)
SELECT
    c.id,
    s.id,

    CASE s.name
        WHEN 'Spring' THEN b.spring_high
        WHEN 'Summer' THEN b.summer_high
        WHEN 'Fall' THEN b.fall_high
        WHEN 'Winter' THEN b.winter_high
        END,

    CASE s.name
        WHEN 'Spring' THEN b.spring_low
        WHEN 'Summer' THEN b.summer_low
        WHEN 'Fall' THEN b.fall_low
        WHEN 'Winter' THEN b.winter_low
        END,

    ROUND(b.base_flight *
          CASE s.name
              WHEN 'Spring' THEN 1.05
              WHEN 'Summer' THEN 1.25
              WHEN 'Fall' THEN 0.95
              WHEN 'Winter' THEN 0.85
              END, 2),

    ROUND(b.base_hotel *
          CASE s.name
              WHEN 'Spring' THEN 1.10
              WHEN 'Summer' THEN 1.30
              WHEN 'Fall' THEN 0.95
              WHEN 'Winter' THEN 0.85
              END, 2),

    CASE s.name
        WHEN 'Spring' THEN 'Transitional spring temperatures.'
        WHEN 'Summer' THEN 'Typical warmer seasonal temperatures.'
        WHEN 'Fall' THEN 'Transitional autumn temperatures.'
        WHEN 'Winter' THEN 'Typical cooler seasonal temperatures.'
        END,

    CASE s.name
        WHEN 'Spring' THEN 'Consider sightseeing and outdoor activities.'
        WHEN 'Summer' THEN 'Plan activities around local weather conditions.'
        WHEN 'Fall' THEN 'Consider cultural attractions and sightseeing.'
        WHEN 'Winter' THEN 'Consider indoor attractions and seasonal activities.'
        END

FROM city_baselines b
         JOIN destinations d ON d.country = b.country
         JOIN cities c ON c.destination_id = d.id
    AND c.name = b.city
         CROSS JOIN seasons s
    ON CONFLICT DO NOTHING;

-- Travel advisories
-- DEMO DATA ONLY: These are placeholder classifications.
-- Verify current advisories before displaying them to travelers.

INSERT INTO travel_advisories
(destination_id, advisory_level_id, description, last_updated, source_url)
SELECT d.id, v.advisory_level,
       'Demo classification only. Consult the official travel advisory before traveling.',
       NULL,
       'https://travel.state.gov/'
FROM (VALUES
          ('Japan', 1),
          ('Italy', 2),
          ('France', 2),
          ('Germany', 2),
          ('Spain', 2),
          ('South Korea', 1),
          ('Australia', 1),
          ('Canada', 1),
          ('Brazil', 2),
          ('Mexico', 2)
     ) AS v(country, advisory_level)
         JOIN destinations d ON d.country = v.country
    ON CONFLICT DO NOTHING;


-- Destination vaccinations
-- Educational starter data, not individualized medical advice.

INSERT INTO destination_vaccinations
(destination_id, vaccination_id, recommendation)
SELECT d.id, v.id,
       'Review routine immunizations with a healthcare provider before traveling.'
FROM destinations d
         CROSS JOIN vaccinations v
WHERE v.name = 'Routine Vaccinations'
    ON CONFLICT DO NOTHING;

INSERT INTO destination_vaccinations
(destination_id, vaccination_id, recommendation)
SELECT d.id, v.id, data.recommendation
FROM (VALUES
          ('Japan', 'Japanese Encephalitis', 'Discuss with a healthcare provider based on itinerary and length of stay.'),
          ('Japan', 'Hepatitis B', 'Review vaccination status before travel.'),
          ('Italy', 'Hepatitis B', 'Review vaccination status before travel.'),
          ('France', 'Hepatitis B', 'Review vaccination status before travel.'),
          ('Germany', 'Hepatitis B', 'Review vaccination status before travel.'),
          ('Spain', 'Hepatitis B', 'Review vaccination status before travel.'),
          ('South Korea', 'Japanese Encephalitis', 'Discuss with a healthcare provider based on itinerary and exposure.'),
          ('South Korea', 'Hepatitis A', 'Discuss vaccination with a healthcare provider.'),
          ('Australia', 'Hepatitis B', 'Review vaccination status before travel.'),
          ('Canada', 'Influenza', 'Review seasonal vaccination status.'),
          ('Brazil', 'Yellow Fever', 'Review destination-specific guidance with a healthcare provider.'),
          ('Brazil', 'Hepatitis A', 'Discuss vaccination with a healthcare provider.'),
          ('Brazil', 'Typhoid', 'Discuss vaccination based on itinerary and exposure.'),
          ('Mexico', 'Hepatitis A', 'Discuss vaccination with a healthcare provider.'),
          ('Mexico', 'Typhoid', 'Discuss vaccination based on itinerary and exposure.'),
          ('Mexico', 'Rabies', 'Discuss vaccination if activities involve animal exposure.')
     ) AS data(country, vaccination, recommendation)
         JOIN destinations d ON d.country = data.country
         JOIN vaccinations v ON v.name = data.vaccination
    ON CONFLICT DO NOTHING;


-- Cultural guidelines

INSERT INTO cultural_guidelines
(destination_id, category_id, description)
SELECT d.id, c.id, v.description
FROM (VALUES

          -- Japan
          ('Japan', 'Clothing', 'Dress modestly when visiting religious sites.'),
          ('Japan', 'Dining Etiquette', 'Avoid placing chopsticks upright in rice.'),
          ('Japan', 'Greetings', 'Bowing is a common form of greeting.'),
          ('Japan', 'Tipping', 'Tipping is generally not customary.'),
          ('Japan', 'Public Behavior', 'Keep conversations quiet in shared public spaces.'),
          ('Japan', 'Religious Customs', 'Follow posted instructions when visiting shrines and temples.'),
          ('Japan', 'Transportation Etiquette', 'Queue politely and avoid loud phone conversations on trains.'),
          ('Japan', 'General Customs', 'Remove shoes when entering homes and designated indoor spaces.'),

          -- Italy
          ('Italy', 'Clothing', 'Cover shoulders and knees when visiting churches that require modest dress.'),
          ('Italy', 'Dining Etiquette', 'Meals are often treated as social occasions.'),
          ('Italy', 'Greetings', 'Use polite greetings when entering shops and restaurants.'),
          ('Italy', 'Tipping', 'Check whether service charges are included before tipping.'),

          -- France
          ('France', 'Clothing', 'Neat casual clothing is suitable for most urban settings.'),
          ('France', 'Greetings', 'Say Bonjour when entering shops and beginning conversations.'),
          ('France', 'Dining Etiquette', 'Allow time for meals and observe local dining customs.'),
          ('France', 'Tipping', 'Additional tips are optional when service is included.'),

          -- Germany
          ('Germany', 'Greetings', 'Use polite greetings in formal settings.'),
          ('Germany', 'General Customs', 'Punctuality is generally appreciated.'),
          ('Germany', 'Public Behavior', 'Respect designated quiet hours and public rules.'),
          ('Germany', 'Transportation Etiquette', 'Check whether tickets require validation before boarding.'),

          -- Spain
          ('Spain', 'Dining Etiquette', 'Evening meals are often served later than in the United States.'),
          ('Spain', 'Greetings', 'Use polite greetings when meeting people.'),
          ('Spain', 'Clothing', 'Dress respectfully when visiting religious buildings.'),
          ('Spain', 'Tipping', 'Small tips may be appreciated but are not always expected.'),

          -- South Korea
          ('South Korea', 'Greetings', 'A slight bow is a common respectful greeting.'),
          ('South Korea', 'Dining Etiquette', 'Follow the lead of your host during shared meals.'),
          ('South Korea', 'General Customs', 'Remove shoes when entering homes where requested.'),
          ('South Korea', 'Transportation Etiquette', 'Respect priority seating on public transportation.'),

          -- Australia
          ('Australia', 'Greetings', 'Friendly informal greetings are common.'),
          ('Australia', 'Tipping', 'Tipping is generally optional.'),
          ('Australia', 'Clothing', 'Casual clothing is common in everyday settings.'),
          ('Australia', 'General Customs', 'Respect Indigenous cultural sites and access restrictions.'),

          -- Canada
          ('Canada', 'Greetings', 'Polite and friendly greetings are common.'),
          ('Canada', 'Tipping', 'Tipping is customary in many full-service restaurants.'),
          ('Canada', 'Clothing', 'Prepare clothing appropriate for regional and seasonal temperatures.'),
          ('Canada', 'Public Behavior', 'Respect personal space and public queues.'),

          -- Brazil
          ('Brazil', 'Greetings', 'Greeting customs vary by region and familiarity.'),
          ('Brazil', 'Dining Etiquette', 'Shared meals are an important social activity.'),
          ('Brazil', 'Tipping', 'Check restaurant bills for included service charges.'),
          ('Brazil', 'Clothing', 'Dress according to the setting and local climate.'),

          -- Mexico
          ('Mexico', 'Greetings', 'Polite greetings are appreciated before beginning conversations.'),
          ('Mexico', 'Dining Etiquette', 'Meals are often social occasions.'),
          ('Mexico', 'Tipping', 'Tipping is customary in many service settings.'),
          ('Mexico', 'Religious Customs', 'Dress respectfully when visiting churches.')

     ) AS v(country, category, description)
         JOIN destinations d ON d.country = v.country
         JOIN cultural_categories c ON c.name = v.category
    ON CONFLICT DO NOTHING;


-- Tourist attractions
-- Admission prices are illustrative USD estimates.

INSERT INTO attractions
(city_id, name, description, estimated_admission_usd)
SELECT c.id, v.name, v.description, v.admission
FROM (VALUES

          -- Japan
          ('Japan', 'Tokyo', 'Tokyo Skytree', 'Observation tower with panoramic city views.', 20.00),
          ('Japan', 'Tokyo', 'Senso-ji Temple', 'Historic Buddhist temple in Asakusa.', 0.00),
          ('Japan', 'Tokyo', 'Shibuya Crossing', 'Famous pedestrian intersection.', 0.00),
          ('Japan', 'Osaka', 'Osaka Castle', 'Historic castle and surrounding park.', 10.00),
          ('Japan', 'Osaka', 'Dotonbori', 'Entertainment and dining district.', 0.00),
          ('Japan', 'Osaka', 'Universal Studios Japan', 'Large entertainment theme park.', 75.00),
          ('Japan', 'Kyoto', 'Fushimi Inari Shrine', 'Shinto shrine famous for its torii gates.', 0.00),
          ('Japan', 'Kyoto', 'Kinkaku-ji', 'Historic Golden Pavilion temple.', 5.00),
          ('Japan', 'Kyoto', 'Arashiyama Bamboo Grove', 'Scenic bamboo forest walking area.', 0.00),

          -- Italy
          ('Italy', 'Rome', 'Colosseum', 'Ancient Roman amphitheater.', 25.00),
          ('Italy', 'Rome', 'Trevi Fountain', 'Historic Baroque fountain.', 0.00),
          ('Italy', 'Florence', 'Uffizi Gallery', 'Museum featuring Renaissance artwork.', 30.00),
          ('Italy', 'Florence', 'Ponte Vecchio', 'Historic bridge over the Arno River.', 0.00),
          ('Italy', 'Venice', 'Doge''s Palace', 'Historic Venetian palace.', 35.00),
          ('Italy', 'Venice', 'Grand Canal', 'Major waterway through Venice.', 0.00),

          -- France
          ('France', 'Paris', 'Eiffel Tower', 'Iconic observation tower.', 30.00),
          ('France', 'Paris', 'Louvre Museum', 'Museum featuring historic artwork.', 25.00),
          ('France', 'Nice', 'Promenade des Anglais', 'Scenic Mediterranean waterfront.', 0.00),
          ('France', 'Lyon', 'Vieux Lyon', 'Historic Renaissance district.', 0.00),

          -- Germany
          ('Germany', 'Berlin', 'Brandenburg Gate', 'Historic neoclassical monument.', 0.00),
          ('Germany', 'Berlin', 'Museum Island', 'Historic museum complex.', 25.00),
          ('Germany', 'Munich', 'Marienplatz', 'Historic central city square.', 0.00),
          ('Germany', 'Frankfurt', 'Main Tower', 'Skyscraper observation deck.', 12.00),

          -- Spain
          ('Spain', 'Madrid', 'Prado Museum', 'Museum featuring European artwork.', 18.00),
          ('Spain', 'Barcelona', 'Sagrada Familia', 'Basilica designed by Antoni Gaudi.', 35.00),
          ('Spain', 'Barcelona', 'Park Guell', 'Public park featuring Gaudi architecture.', 20.00),
          ('Spain', 'Seville', 'Plaza de Espana', 'Historic architectural plaza.', 0.00),

          -- South Korea
          ('South Korea', 'Seoul', 'Gyeongbokgung Palace', 'Historic royal palace.', 5.00),
          ('South Korea', 'Seoul', 'N Seoul Tower', 'Observation tower overlooking Seoul.', 15.00),
          ('South Korea', 'Busan', 'Haeundae Beach', 'Popular coastal beach.', 0.00),
          ('South Korea', 'Jeju', 'Seongsan Ilchulbong', 'Volcanic crater and scenic hiking destination.', 5.00),

          -- Australia
          ('Australia', 'Sydney', 'Sydney Opera House', 'Iconic performing arts venue with guided tours.', 30.00),
          ('Australia', 'Sydney', 'Bondi Beach', 'Popular coastal beach.', 0.00),
          ('Australia', 'Melbourne', 'Royal Botanic Gardens', 'Public botanical gardens.', 0.00),
          ('Australia', 'Canberra', 'Australian War Memorial', 'National memorial and museum.', 0.00),

          -- Canada
          ('Canada', 'Toronto', 'CN Tower', 'Observation tower overlooking Toronto.', 35.00),
          ('Canada', 'Vancouver', 'Stanley Park', 'Large urban waterfront park.', 0.00),
          ('Canada', 'Ottawa', 'National Gallery of Canada', 'National art museum.', 20.00),

          -- Brazil
          ('Brazil', 'Rio de Janeiro', 'Christ the Redeemer', 'Landmark statue overlooking the city.', 25.00),
          ('Brazil', 'Rio de Janeiro', 'Copacabana Beach', 'Famous coastal beach.', 0.00),
          ('Brazil', 'Sao Paulo', 'Ibirapuera Park', 'Large urban park and cultural destination.', 0.00),
          ('Brazil', 'Brasilia', 'Cathedral of Brasilia', 'Modernist religious landmark.', 0.00),

          -- Mexico
          ('Mexico', 'Mexico City', 'National Museum of Anthropology', 'Museum of Mexican cultural history.', 10.00),
          ('Mexico', 'Mexico City', 'Chapultepec Castle', 'Historic castle and museum.', 10.00),
          ('Mexico', 'Cancun', 'Playa Delfines', 'Public Caribbean beach.', 0.00),
          ('Mexico', 'Guadalajara', 'Guadalajara Cathedral', 'Historic cathedral in the city center.', 0.00)

     ) AS v(country, city, name, description, admission)
         JOIN destinations d ON d.country = v.country
         JOIN cities c ON c.destination_id = d.id
    AND c.name = v.city
    ON CONFLICT DO NOTHING;

COMMIT;

-- ==========================================
-- SECTION 3: DATABASE VERIFICATION
-- ==========================================

SELECT 'regions' AS table_name, COUNT(*) AS record_count FROM regions
UNION ALL
SELECT 'currencies', COUNT(*) FROM currencies
UNION ALL
SELECT 'languages', COUNT(*) FROM languages
UNION ALL
SELECT 'destinations', COUNT(*) FROM destinations
UNION ALL
SELECT 'destination_languages', COUNT(*) FROM destination_languages
UNION ALL
SELECT 'cities', COUNT(*) FROM cities
UNION ALL
SELECT 'airports', COUNT(*) FROM airports
UNION ALL
SELECT 'seasons', COUNT(*) FROM seasons
UNION ALL
SELECT 'city_seasons', COUNT(*) FROM city_seasons
UNION ALL
SELECT 'advisory_levels', COUNT(*) FROM advisory_levels
UNION ALL
SELECT 'travel_advisories', COUNT(*) FROM travel_advisories
UNION ALL
SELECT 'vaccinations', COUNT(*) FROM vaccinations
UNION ALL
SELECT 'destination_vaccinations', COUNT(*) FROM destination_vaccinations
UNION ALL
SELECT 'cultural_categories', COUNT(*) FROM cultural_categories
UNION ALL
SELECT 'cultural_guidelines', COUNT(*) FROM cultural_guidelines
UNION ALL
SELECT 'attractions', COUNT(*) FROM attractions;

-- Verify that the movie dataset remains intact
SELECT COUNT(*) AS movie_count FROM movies;