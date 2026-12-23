-- Reel Deal Movie Rentals (portfolio version)
-- Same tables as the assignment database, but with 30 real films, genres and top-billed cast.
-- Run this in a NEW, empty database (for example movierental_portfolio), never in the assignment database.
-- Ratings and running times are approximate. Customers, stores, copies and rentals are still synthetic.

BEGIN;

SET search_path TO public;

CREATE TABLE stores (
    store_id        integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    store_name      varchar(80) NOT NULL UNIQUE,
    street_address  varchar(120) NOT NULL,
    suburb          varchar(60) NOT NULL,
    postcode        char(4) NOT NULL CHECK (postcode ~ '^[0-9]{4}$'),
    phone           varchar(20) NOT NULL
);

CREATE TABLE customers (
    customer_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name  varchar(50) NOT NULL,
    last_name   varchar(50) NOT NULL,
    email       varchar(120) NOT NULL UNIQUE,
    phone       varchar(20),
    date_joined date NOT NULL
);

CREATE TABLE movies (
    movie_id          integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title             varchar(150) NOT NULL,
    release_year      smallint NOT NULL CHECK (release_year BETWEEN 1950 AND 2030),
    runtime_minutes   smallint NOT NULL CHECK (runtime_minutes BETWEEN 40 AND 300),
    classification    varchar(5) NOT NULL CHECK (classification IN ('G','PG','M','MA15+','R18+')),
    rental_price      numeric(5,2) NOT NULL CHECK (rental_price >= 0),
    description       varchar(1000) NOT NULL,
    poster_filename   varchar(255),
    UNIQUE (title, release_year)
);

CREATE TABLE genres (
    genre_id   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    genre_name varchar(40) NOT NULL UNIQUE
);

CREATE TABLE actors (
    actor_id      integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name    varchar(50) NOT NULL,
    last_name     varchar(50) NOT NULL,
    date_of_birth date
);

CREATE TABLE movie_genres (
    movie_id integer NOT NULL REFERENCES movies(movie_id) ON DELETE CASCADE,
    genre_id integer NOT NULL REFERENCES genres(genre_id),
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE movie_actors (
    movie_id       integer NOT NULL REFERENCES movies(movie_id) ON DELETE CASCADE,
    actor_id       integer NOT NULL REFERENCES actors(actor_id),
    character_name varchar(100) NOT NULL,
    PRIMARY KEY (movie_id, actor_id)
);

CREATE TABLE copies (
    copy_id       integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    movie_id      integer NOT NULL REFERENCES movies(movie_id),
    store_id      integer NOT NULL REFERENCES stores(store_id),
    date_acquired date NOT NULL,
    condition     varchar(12) NOT NULL CHECK (condition IN ('New','Good','Fair','Damaged')),
    retired       boolean NOT NULL DEFAULT false
);

CREATE TABLE rentals (
    rental_id   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers(customer_id),
    rental_date date NOT NULL
);

CREATE TABLE rental_items (
    rental_id    integer NOT NULL REFERENCES rentals(rental_id) ON DELETE CASCADE,
    copy_id      integer NOT NULL REFERENCES copies(copy_id),
    due_date     date NOT NULL,
    return_date  date,
    rental_price numeric(5,2) NOT NULL CHECK (rental_price >= 0),
    late_fee     numeric(6,2) NOT NULL DEFAULT 0 CHECK (late_fee >= 0),
    PRIMARY KEY (rental_id, copy_id),
    CHECK (due_date >= (DATE '2000-01-01')),
    CHECK (return_date IS NULL OR return_date >= (due_date - 14))
);

CREATE INDEX idx_copy_movie ON copies(movie_id);
CREATE INDEX idx_copy_store ON copies(store_id);
CREATE INDEX idx_rental_customer ON rentals(customer_id);
CREATE INDEX idx_rental_store_date ON rentals(rental_date);
CREATE INDEX idx_rental_item_copy ON rental_items(copy_id);
CREATE INDEX idx_movie_genre_genre ON movie_genres(genre_id);
CREATE INDEX idx_movie_actor_actor ON movie_actors(actor_id);

-- Stores
INSERT INTO stores (store_name, street_address, suburb, postcode, phone) VALUES
('Northside Movies', '84 O''Connell Street', 'North Adelaide', '5006', '08 8123 4101'),
('Reel Deal Movies', '156 The Parade', 'Norwood', '5067', '08 8123 4102'),
('Movie Shack', '42 Jetty Road', 'Glenelg', '5045', '08 8123 4103');

-- Genres
INSERT INTO genres (genre_name) VALUES
('Action'), ('Adventure'), ('Animation'), ('Comedy'), ('Crime'), ('Documentary'),
('Drama'), ('Family'), ('Fantasy'), ('Horror'), ('Mystery'), ('Romance'),
('Science Fiction'), ('Thriller');

-- Customers. The .test domain is reserved for testing/example use.
INSERT INTO customers (first_name, last_name, email, phone, date_joined) VALUES
('Amelia','Taylor','amelia.taylor@example.test','0412 300 001','2022-03-14'),
('Noah','Walker','noah.walker@example.test','0412 300 002','2022-05-22'),
('Olivia','Singh','olivia.singh@example.test','0412 300 003','2022-08-03'),
('Jack','Nguyen','jack.nguyen@example.test','0412 300 004','2022-10-19'),
('Isla','Brown','isla.brown@example.test','0412 300 005','2023-01-11'),
('Henry','Martin','henry.martin@example.test','0412 300 006','2023-02-27'),
('Mia','Lee','mia.lee@example.test','0412 300 007','2023-04-08'),
('Leo','Wilson','leo.wilson@example.test','0412 300 008','2023-06-16'),
('Ava','Harris','ava.harris@example.test','0412 300 009','2023-07-29'),
('Oscar','Clark','oscar.clark@example.test','0412 300 010','2023-09-12'),
('Grace','Young','grace.young@example.test','0412 300 011','2023-11-04'),
('Ethan','King','ethan.king@example.test','0412 300 012','2024-01-20'),
('Sophie','Scott','sophie.scott@example.test','0412 300 013','2024-03-03'),
('Liam','Green','liam.green@example.test','0412 300 014','2024-05-17'),
('Chloe','Baker','chloe.baker@example.test','0412 300 015','2024-07-06'),
('Lucas','Adams','lucas.adams@example.test','0412 300 016','2024-09-24'),
('Zoe','Hill','zoe.hill@example.test','0412 300 017','2024-11-02'),
('Archer','Evans','archer.evans@example.test','0412 300 018','2025-02-15'),
('Ruby','Hall','ruby.hall@example.test','0412 300 019','2025-05-09'),
('Max','Wright','max.wright@example.test','0412 300 020','2025-08-21');

-- Movie catalogue. poster_filename matches the poster image saved in /Image/posters/.
INSERT INTO movies (title, release_year, runtime_minutes, classification, rental_price, description, poster_filename) VALUES
('Inception',2010,148,'M',4.50,'A skilled thief who steals secrets from people''s dreams is offered a chance to plant an idea instead.','inception.jpg'),
('The Dark Knight',2008,152,'M',4.50,'Batman faces a chaotic criminal mastermind who pushes Gotham City to its limits.','the-dark-knight.jpg'),
('Interstellar',2014,169,'M',5.00,'A former pilot joins a mission through a wormhole to find a new home for humanity.','interstellar.jpg'),
('The Shawshank Redemption',1994,142,'MA15+',3.50,'A banker sentenced to prison builds an unlikely friendship and never gives up hope.','the-shawshank-redemption.jpg'),
('Toy Story',1995,81,'G',3.50,'A cowboy doll is shaken when a flashy space ranger toy becomes his owner''s new favourite.','toy-story.jpg'),
('Finding Nemo',2003,100,'G',3.50,'An anxious clownfish crosses the ocean with a forgetful friend to find his missing son.','finding-nemo.jpg'),
('The Lion King',1994,88,'G',3.50,'A young lion prince flees his kingdom after tragedy, then returns to claim his place.','the-lion-king.jpg'),
('Frozen',2013,102,'PG',4.00,'A fearless princess sets out to find her sister, whose icy powers have trapped their kingdom in winter.','frozen.jpg'),
('Spider-Man: Into the Spider-Verse',2018,117,'PG',4.50,'Teenager Miles Morales becomes Spider-Man and meets other heroes from across the multiverse.','spider-man-into-the-spider-verse.jpg'),
('Avengers: Endgame',2019,181,'M',5.00,'The surviving heroes make a last attempt to undo a catastrophe that wiped out half of all life.','avengers-endgame.jpg'),
('Black Panther',2018,134,'M',4.50,'A new king of a hidden African nation must defend his throne and his people from a powerful rival.','black-panther.jpg'),
('Mad Max: Fury Road',2015,120,'MA15+',4.50,'In a desert wasteland, a drifter and a rebel warrior race across the sands to escape a tyrant.','mad-max-fury-road.jpg'),
('Top Gun: Maverick',2022,130,'M',5.00,'After thirty years of service, a veteran test pilot trains a new generation for a dangerous mission.','top-gun-maverick.jpg'),
('Jurassic Park',1993,127,'M',3.50,'A theme park of living dinosaurs turns deadly when its security systems fail.','jurassic-park.jpg'),
('The Matrix',1999,136,'M',3.50,'A hacker discovers that his world is a simulation and joins a rebellion against its machine rulers.','the-matrix.jpg'),
('Gladiator',2000,155,'MA15+',4.00,'A betrayed Roman general is forced into the arena and seeks revenge on the emperor who wronged him.','gladiator.jpg'),
('Titanic',1997,194,'M',4.00,'A young artist and a wealthy passenger fall in love aboard the doomed ocean liner.','titanic.jpg'),
('La La Land',2016,128,'M',4.50,'A jazz pianist and an aspiring actress chase their dreams and fall for each other in Los Angeles.','la-la-land.jpg'),
('Pride & Prejudice',2005,129,'PG',3.50,'In Regency England, a spirited young woman and a proud gentleman misjudge each other.','pride-and-prejudice.jpg'),
('The Grand Budapest Hotel',2014,99,'M',4.00,'A legendary hotel concierge and his young lobby boy are caught up in a theft and a family feud.','the-grand-budapest-hotel.jpg'),
('Barbie',2023,114,'M',5.00,'A doll leaves her perfect pink world and discovers what it means to live in the real one.','barbie.jpg'),
('Knives Out',2019,130,'M',4.50,'A famous detective investigates the sudden death of a wealthy novelist and his scheming family.','knives-out.jpg'),
('Get Out',2017,104,'MA15+',4.00,'A young man visiting his girlfriend''s family uncovers a disturbing secret.','get-out.jpg'),
('A Quiet Place',2018,90,'M',4.00,'A family must live in silence to hide from creatures that hunt by sound.','a-quiet-place.jpg'),
('Parasite',2019,132,'MA15+',4.50,'A poor family schemes its way into the lives of a wealthy household, with unexpected consequences.','parasite.jpg'),
('Catch Me If You Can',2002,141,'M',3.50,'A teenage con artist forges his way through a series of identities while an agent chases him.','catch-me-if-you-can.jpg'),
('Free Solo',2018,100,'M',4.00,'Climber Alex Honnold prepares to scale El Capitan without ropes in this documentary.','free-solo.jpg'),
('Coco',2017,105,'PG',4.00,'A boy who dreams of being a musician crosses into the Land of the Dead to uncover his family''s past.','coco.jpg'),
('Harry Potter and the Sorcerer''s Stone',2001,152,'PG',4.00,'An orphaned boy learns he is a wizard and starts at a school of magic.','harry-potter-and-the-sorcerers-stone.jpg'),
('The Lord of the Rings: The Fellowship of the Ring',2001,178,'M',4.50,'A hobbit and eight companions set out to destroy a powerful ring before it falls into the wrong hands.','lord-of-the-rings-fellowship.jpg');

-- Movie genres. Several movies deliberately have two genres.
INSERT INTO movie_genres (movie_id, genre_id) VALUES
(1,13),(1,14),(2,1),(2,5),(2,14),(3,13),(3,7),(3,2),(4,7),(5,3),(5,8),(5,4),(6,3),(6,8),(6,2),(7,3),(7,8),(7,7),(8,3),(8,8),(8,9),(9,3),(9,1),(9,2),(10,1),(10,13),(10,2),(11,1),(11,2),(11,13),(12,1),(12,2),(12,13),(13,1),(13,7),(14,2),(14,13),(14,14),(15,1),(15,13),(16,1),(16,7),(16,2),(17,7),(17,12),(18,12),(18,7),(18,4),(19,12),(19,7),(20,4),(20,5),(20,2),(21,4),(21,9),(21,2),(22,11),(22,4),(22,5),(23,10),(23,11),(23,14),(24,10),(24,13),(24,14),(25,14),(25,7),(25,4),(26,5),(26,7),(26,4),(27,6),(27,2),(28,3),(28,8),(28,9),(29,9),(29,2),(29,8),(30,9),(30,2),(30,1);

-- Synthetic actors
INSERT INTO actors (first_name,last_name,date_of_birth) VALUES
('Leonardo','DiCaprio',NULL),
('Joseph','Gordon-Levitt',NULL),
('Marion','Cotillard',NULL),
('Christian','Bale',NULL),
('Heath','Ledger',NULL),
('Aaron','Eckhart',NULL),
('Matthew','McConaughey',NULL),
('Anne','Hathaway',NULL),
('Jessica','Chastain',NULL),
('Tim','Robbins',NULL),
('Morgan','Freeman',NULL),
('Bob','Gunton',NULL),
('Tom','Hanks',NULL),
('Tim','Allen',NULL),
('Don','Rickles',NULL),
('Albert','Brooks',NULL),
('Ellen','DeGeneres',NULL),
('Alexander','Gould',NULL),
('Matthew','Broderick',NULL),
('James Earl','Jones',NULL),
('Jeremy','Irons',NULL),
('Kristen','Bell',NULL),
('Idina','Menzel',NULL),
('Jonathan','Groff',NULL),
('Shameik','Moore',NULL),
('Jake','Johnson',NULL),
('Hailee','Steinfeld',NULL),
('Robert','Downey Jr.',NULL),
('Chris','Evans',NULL),
('Scarlett','Johansson',NULL),
('Chadwick','Boseman',NULL),
('Michael B.','Jordan',NULL),
('Lupita','Nyong''o',NULL),
('Tom','Hardy',NULL),
('Charlize','Theron',NULL),
('Nicholas','Hoult',NULL),
('Tom','Cruise',NULL),
('Miles','Teller',NULL),
('Jennifer','Connelly',NULL),
('Sam','Neill',NULL),
('Laura','Dern',NULL),
('Jeff','Goldblum',NULL),
('Keanu','Reeves',NULL),
('Laurence','Fishburne',NULL),
('Carrie-Anne','Moss',NULL),
('Russell','Crowe',NULL),
('Joaquin','Phoenix',NULL),
('Connie','Nielsen',NULL),
('Kate','Winslet',NULL),
('Billy','Zane',NULL),
('Ryan','Gosling',NULL),
('Emma','Stone',NULL),
('John','Legend',NULL),
('Keira','Knightley',NULL),
('Matthew','Macfadyen',NULL),
('Rosamund','Pike',NULL),
('Ralph','Fiennes',NULL),
('Tony','Revolori',NULL),
('Saoirse','Ronan',NULL),
('Margot','Robbie',NULL),
('America','Ferrera',NULL),
('Daniel','Craig',NULL),
('Ana','de Armas',NULL),
('Daniel','Kaluuya',NULL),
('Allison','Williams',NULL),
('Catherine','Keener',NULL),
('Emily','Blunt',NULL),
('John','Krasinski',NULL),
('Millicent','Simmonds',NULL),
('Song','Kang-ho',NULL),
('Lee','Sun-kyun',NULL),
('Cho','Yeo-jeong',NULL),
('Christopher','Walken',NULL),
('Alex','Honnold',NULL),
('Tommy','Caldwell',NULL),
('Sanni','McCandless',NULL),
('Anthony','Gonzalez',NULL),
('Gael','García Bernal',NULL),
('Benjamin','Bratt',NULL),
('Daniel','Radcliffe',NULL),
('Emma','Watson',NULL),
('Rupert','Grint',NULL),
('Elijah','Wood',NULL),
('Ian','McKellen',NULL),
('Viggo','Mortensen',NULL);

-- Three credited actors per movie. Actors recur across the catalogue.
INSERT INTO movie_actors (movie_id, actor_id, character_name) VALUES
(1,1,'Dom Cobb'),
(1,2,'Arthur'),
(1,3,'Mal'),
(2,4,'Bruce Wayne'),
(2,5,'The Joker'),
(2,6,'Harvey Dent'),
(3,7,'Cooper'),
(3,8,'Dr Brand'),
(3,9,'Murph'),
(4,10,'Andy Dufresne'),
(4,11,'Ellis Boyd ''Red'' Redding'),
(4,12,'Warden Norton'),
(5,13,'Woody'),
(5,14,'Buzz Lightyear'),
(5,15,'Mr Potato Head'),
(6,16,'Marlin'),
(6,17,'Dory'),
(6,18,'Nemo'),
(7,19,'Simba'),
(7,20,'Mufasa'),
(7,21,'Scar'),
(8,22,'Anna'),
(8,23,'Elsa'),
(8,24,'Kristoff'),
(9,25,'Miles Morales'),
(9,26,'Peter B. Parker'),
(9,27,'Gwen Stacy'),
(10,28,'Tony Stark'),
(10,29,'Steve Rogers'),
(10,30,'Natasha Romanoff'),
(11,31,'T''Challa'),
(11,32,'Erik Killmonger'),
(11,33,'Nakia'),
(12,34,'Max Rockatansky'),
(12,35,'Imperator Furiosa'),
(12,36,'Nux'),
(13,37,'Pete ''Maverick'' Mitchell'),
(13,38,'Bradley ''Rooster'' Bradshaw'),
(13,39,'Penny Benjamin'),
(14,40,'Dr Alan Grant'),
(14,41,'Dr Ellie Sattler'),
(14,42,'Dr Ian Malcolm'),
(15,43,'Neo'),
(15,44,'Morpheus'),
(15,45,'Trinity'),
(16,46,'Maximus'),
(16,47,'Commodus'),
(16,48,'Lucilla'),
(17,1,'Jack Dawson'),
(17,49,'Rose DeWitt Bukater'),
(17,50,'Cal Hockley'),
(18,51,'Sebastian'),
(18,52,'Mia'),
(18,53,'Keith'),
(19,54,'Elizabeth Bennet'),
(19,55,'Mr Darcy'),
(19,56,'Jane Bennet'),
(20,57,'M. Gustave'),
(20,58,'Zero Moustafa'),
(20,59,'Agatha'),
(21,60,'Barbie'),
(21,51,'Ken'),
(21,61,'Gloria'),
(22,62,'Benoit Blanc'),
(22,63,'Marta Cabrera'),
(22,29,'Ransom Drysdale'),
(23,64,'Chris Washington'),
(23,65,'Rose Armitage'),
(23,66,'Missy Armitage'),
(24,67,'Evelyn Abbott'),
(24,68,'Lee Abbott'),
(24,69,'Regan Abbott'),
(25,70,'Kim Ki-taek'),
(25,71,'Park Dong-ik'),
(25,72,'Park Yeon-kyo'),
(26,1,'Frank Abagnale Jr.'),
(26,13,'Carl Hanratty'),
(26,73,'Frank Abagnale Sr.'),
(27,74,'Himself'),
(27,75,'Himself'),
(27,76,'Herself'),
(28,77,'Miguel'),
(28,78,'Héctor'),
(28,79,'Ernesto de la Cruz'),
(29,80,'Harry Potter'),
(29,81,'Hermione Granger'),
(29,82,'Ron Weasley'),
(30,83,'Frodo Baggins'),
(30,84,'Gandalf'),
(30,85,'Aragorn');

-- Physical copies. Each movie is available in at least one store; selected titles span all three.
INSERT INTO copies (movie_id, store_id, date_acquired, condition, retired) VALUES
(1,1,'2022-01-15','Good',false),(1,2,'2022-01-18','Good',false),(1,3,'2022-02-01','Fair',false),
(2,1,'2020-03-12','Good',false),(2,2,'2020-03-12','Fair',false),
(3,1,'2024-02-02','New',false),(3,2,'2024-02-03','Good',false),(3,3,'2024-02-04','Good',false),
(4,3,'2018-01-20','Fair',false),(4,1,'2018-02-10','Good',false),
(5,2,'2020-08-11','Good',false),(5,3,'2020-08-15','Good',false),
(6,1,'2022-11-01','Good',false),(6,2,'2022-11-02','Good',false),(6,3,'2022-11-03','Good',false),
(7,1,'2023-04-06','Good',false),(7,2,'2023-04-07','New',false),
(8,2,'2019-05-14','Fair',false),(8,3,'2019-05-18','Good',false),
(9,1,'2017-01-05','Fair',false),(9,3,'2017-01-08','Fair',true),
(10,1,'2025-03-01','New',false),(10,2,'2025-03-01','New',false),(10,3,'2025-03-02','New',false),
(11,2,'2016-06-01','Good',false),(12,3,'2023-07-12','Good',false),(12,1,'2023-07-13','Good',false),
(13,1,'2020-09-09','Good',false),(13,2,'2020-09-09','Good',false),(13,3,'2020-09-10','Fair',false),
(14,2,'2015-02-20','Fair',false),(15,3,'2022-03-15','Good',false),(15,1,'2022-03-16','Good',false),
(16,1,'2024-05-22','New',false),(16,2,'2024-05-23','Good',false),(17,3,'2021-07-04','Good',false),
(18,1,'2019-10-13','Good',false),(18,2,'2019-10-15','Fair',false),(19,3,'2018-02-17','Good',false),
(20,1,'2025-05-07','New',false),(20,2,'2025-05-08','New',false),(20,3,'2025-05-09','New',false),
(21,2,'2017-06-12','Fair',false),(21,3,'2017-06-13','Good',false),(22,1,'2023-08-19','Good',false),
(22,2,'2023-08-20','Good',false),(22,3,'2023-08-21','Good',false),(23,3,'2020-10-31','Fair',false),
(24,1,'2024-09-11','New',false),(24,2,'2024-09-11','Good',false),(25,1,'2016-08-20','Fair',false),
(25,3,'2016-08-25','Fair',false),(26,2,'2021-04-14','Good',false),(26,3,'2021-04-15','Good',false),
(27,1,'2022-06-18','Good',false),(27,2,'2022-06-18','Good',false),(28,1,'2025-07-02','New',false),
(28,2,'2025-07-02','New',false),(28,3,'2025-07-03','New',false),(29,3,'2019-03-12','Fair',false),
(29,1,'2019-03-13','Good',false),(30,2,'2016-04-09','Fair',false),(30,3,'2016-04-12','Good',true);

-- Completed and current rentals. Historical rental_price is stored on rental_item.
INSERT INTO rentals (customer_id, rental_date) VALUES
(1,'2025-01-10'),(2,'2025-02-14'),(3,'2025-03-20'),(4,'2025-04-05'),
(5,'2025-05-09'),(6,'2025-06-13'),(7,'2025-07-18'),(8,'2025-08-22'),
(9,'2025-09-26'),(10,'2025-10-03'),(1,'2026-01-16'),(3,'2026-02-20'),
(5,'2026-03-27'),(7,'2026-04-10'),(9,'2026-05-15'),(11,'2026-06-19'),
(13,'2026-07-24'),(15,'2026-08-14'),(2,'2026-09-05'),(4,'2026-09-12'),
(6,'2026-09-17'),(8,'2026-09-18'),(10,'2026-09-20'),(12,'2026-09-21');

INSERT INTO rental_items (rental_id, copy_id, due_date, return_date, rental_price, late_fee) VALUES
(1,1,'2025-01-17','2025-01-15',4.50,0),(1,4,'2025-01-17','2025-01-20',4.00,4.50),
(2,11,'2025-02-21','2025-02-19',4.50,0),(3,12,'2025-03-27','2025-03-25',5.00,0),
(4,14,'2025-04-12','2025-04-11',4.50,0),(5,18,'2025-05-16','2025-05-18',4.00,3.00),
(6,9,'2025-06-20','2025-06-17',3.50,0),(7,25,'2025-07-25','2025-07-23',4.00,0),
(8,28,'2025-08-29','2025-08-28',4.00,0),(9,38,'2025-10-03','2025-10-01',4.00,0),
(10,20,'2025-10-10','2025-10-09',5.50,0),(11,21,'2026-01-23','2026-01-22',5.50,0),
(12,30,'2026-02-27','2026-03-02',4.00,4.50),(13,32,'2026-04-03','2026-04-01',4.00,0),
(14,35,'2026-04-17','2026-04-16',3.50,0),(15,40,'2026-05-22','2026-05-20',5.50,0),
(16,43,'2026-06-26','2026-06-29',4.00,4.50),(17,45,'2026-07-31','2026-07-30',4.50,0),
(18,47,'2026-08-21','2026-08-19',4.50,0),
-- Current loans as at the date this teaching data set was prepared.
(19,8,'2026-09-12',NULL,5.50,0),(20,31,'2026-09-19',NULL,4.00,0),
(21,37,'2026-09-24',NULL,4.00,0),(22,39,'2026-09-25',NULL,4.50,0),
(23,42,'2026-09-27',NULL,5.50,0),(24,44,'2026-09-28',NULL,4.50,0);

COMMIT;

-- Suggested application queries can derive availability rather than reading a stored status.
-- A copy is available when it is not retired and there is no rental_item for that copy
-- whose return_date is NULL.

SELECT movie_id, title FROM movies ORDER BY movie_id DESC LIMIT 3;
DELETE FROM movies WHERE movie_id = 31;