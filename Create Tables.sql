CREATE TABLE MOVIES (
    Movie_ID INT PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    Release_date DATE,
    Duration INT CHECK (Duration <= 1000),
    Age_rate VARCHAR(5),
    Plot VARCHAR(1000),
    Boxoffice BIGINT CHECK (Boxoffice <= 10000000000000)
);


CREATE TABLE CREW_MEMBERS (
    Person_ID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Surname VARCHAR(100) NOT NULL,
    Date_of_birth DATETIME NOT NULL,
    Nationality VARCHAR(100),
    Date_of_death DATE
);


CREATE TABLE PRODUCTION_COMPANY (
    Production_Company_ID INT PRIMARY KEY,
    Name VARCHAR(100) NOT NULL,
    Headquarters VARCHAR(100),
    Year_of_founding DATE
);


CREATE TABLE GENRE (
    Name VARCHAR(50) PRIMARY KEY
);


CREATE TABLE COUNTRY (
    Name VARCHAR(100) PRIMARY KEY
);


CREATE TABLE LANGUAGE (
    Name VARCHAR(100) PRIMARY KEY
);

CREATE TABLE USERS (
    Nick VARCHAR(10) PRIMARY KEY,
    Email VARCHAR(30) UNIQUE NOT NULL,
    Password VARCHAR(30) NOT NULL,
    Role VARCHAR(10) CHECK (Role IN ('Admin', 'Not Admin'))
);

CREATE TABLE REVIEW (
    Review_ID INT PRIMARY KEY,
    Title VARCHAR(200),
    Amount_of_characters INT CHECK (Amount_of_characters <= 2000),
    Rate FLOAT CHECK (Rate BETWEEN 0 AND 10),
    Content VARCHAR(2000),
	Movie_ID INT, 
    Nick VARCHAR(10),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Nick) REFERENCES USERS(Nick)
);


CREATE TABLE COMMENTS (
    Comment_ID INT PRIMARY KEY,
    Amount_of_characters INT CHECK (Amount_of_characters <= 500),
    Content VARCHAR(500),
	Movie_ID INT,
    Nick VARCHAR(10),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Nick) REFERENCES USERS(Nick)
);




CREATE TABLE NORMAL_PEOPLE (
    Nick VARCHAR(10) PRIMARY KEY,
    Profile_description VARCHAR(100),
    Profile_picture VARCHAR(255),
    FOREIGN KEY (Nick) REFERENCES USERS(Nick) 
);


CREATE TABLE CAMERAS (
    Camera_ID INT PRIMARY KEY,
    Model VARCHAR(50),
    Brand VARCHAR(500),
    Format VARCHAR(10),
    Lens VARCHAR(100)
);

CREATE TABLE CATEGORY (
    Category_ID INT PRIMARY KEY,
    Name VARCHAR(100)
);

CREATE TABLE WON_AWARDS (
    Award_ID INT PRIMARY KEY,
    Year DATE,
    Award_name VARCHAR(50),
	Movie_ID INT, 
	Category_ID INT, 
	Person_ID INT, 
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
	FOREIGN KEY (Category_ID) REFERENCES CATEGORY(Category_ID),
	FOREIGN KEY (Person_ID) REFERENCES CREW_MEMBERS(Person_ID)
);


CREATE TABLE BUDGET (
    Budget_ID INT PRIMARY KEY,
    Amount INT CHECK (Amount <= 1000000000),
    Currency VARCHAR(100),
    How_divided VARCHAR(2000),
	Movie_ID INT NOT NULL,
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID)
);

CREATE TABLE SOUND_MIX (
    Sound_mix_ID INT PRIMARY KEY,
    Type VARCHAR(50)
);


CREATE TABLE MOVIE_ACTOR (
    Movie_ID INT,
    Person_ID INT,
    Role VARCHAR(50),
    Character_name VARCHAR(100),
    PRIMARY KEY (Movie_ID, Person_ID),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Person_ID) REFERENCES CREW_MEMBERS(Person_ID)
);


CREATE TABLE ROLE (
    Role_ID INT PRIMARY KEY,
    Name VARCHAR(100)
);


CREATE TABLE MOVIE_CREW_MEMBER (
    Movie_crew_member_ID INT PRIMARY KEY,
    Movie_ID INT,
    Person_ID INT,
    Role_ID INT,
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Person_ID) REFERENCES CREW_MEMBERS(Person_ID),
    FOREIGN KEY (Role_ID) REFERENCES ROLE(Role_ID)
);




CREATE TABLE UPDATES (
    Update_ID INT PRIMARY KEY,
    Information_added VARCHAR(200),
    Information_changed VARCHAR(200),
    Date_of_change DATE, 
	Movie_ID INT, 
	Nick VARCHAR(10), 
	FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
	FOREIGN KEY (Nick) REFERENCES USERS(Nick)
);


CREATE TABLE Production(
    Movie_ID INT,
    Production_company_ID INT,
    PRIMARY KEY (Movie_ID, Production_company_ID),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Production_company_ID) REFERENCES PRODUCTION_COMPANY(Production_Company_ID)
);


CREATE TABLE Recorded(
    Movie_ID INT,
    Camera_ID INT,
    PRIMARY KEY (Movie_ID, Camera_ID),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Camera_ID) REFERENCES CAMERAS(Camera_ID)
);


CREATE TABLE Categorized(
    Movie_ID INT,
    Name VARCHAR(50),
    PRIMARY KEY (Movie_ID, Name),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Name) REFERENCES GENRE(Name)
);


CREATE TABLE Shot(
    Movie_ID INT,
    Name VARCHAR(100),
    PRIMARY KEY (Movie_ID, Name),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Name) REFERENCES COUNTRY(Name)
);


CREATE TABLE Used(
    Movie_ID INT,
    Name VARCHAR(100),
    PRIMARY KEY (Movie_ID, Name),
    FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
    FOREIGN KEY (Name) REFERENCES LANGUAGE(Name)
);

CREATE TABLE Sound_made(
   Movie_ID INT, 
   Sound_mix_ID INT, 
   PRIMARY KEY (Movie_ID, Sound_mix_ID), 
   FOREIGN KEY (Movie_ID) REFERENCES MOVIES(Movie_ID),
   FOREIGN KEY (Sound_mix_ID) REFERENCES SOUND_MIX(Sound_mix_ID)
)