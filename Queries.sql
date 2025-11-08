
CREATE VIEW MovieProductionDetails AS
SELECT 
    MOVIES.Movie_ID,
    MOVIES.Title,
    PRODUCTION_COMPANY.Name AS ProductionCompany,
    AVG(REVIEW.Rate) AS AverageRate,
    COUNT(REVIEW.Rate) AS AmountOfReviews,
    (SELECT COUNT(*) FROM COMMENTS WHERE COMMENTS.Movie_ID = MOVIES.Movie_ID) AS AmountOfComments,
    Categorized.Name AS Genre,
    MOVIES.Release_date
FROM MOVIES
LEFT JOIN REVIEW ON MOVIES.Movie_ID = REVIEW.Movie_ID
LEFT JOIN Production ON MOVIES.Movie_ID = Production.Movie_ID
LEFT JOIN PRODUCTION_COMPANY ON Production.Production_company_ID = PRODUCTION_COMPANY.Production_Company_ID
LEFT JOIN Categorized ON MOVIES.Movie_ID = Categorized.Movie_ID
GROUP BY 
    MOVIES.Movie_ID, 
    MOVIES.Title, 
    PRODUCTION_COMPANY.Name, 
    Categorized.Name, 
    MOVIES.Release_date;

Go
 

 --List of cameras and how how many movies used this model for recording
SELECT Recorded.Camera_ID, Model, COUNT(*) AS NumOfMovies
  FROM Recorded 
  JOIN CAMERAS ON Recorded.Camera_ID = CAMERAS.Camera_ID
  GROUP BY Recorded.Camera_ID, Model
  ORDER BY NumOfMovies DESC;



--List of actors and amount of science fiction movies they played
 SELECT CREW_MEMBERS.Person_ID, CREW_MEMBERS.Name, Surname, COUNT(*) AS NumOfMovies
  FROM CREW_MEMBERS
  JOIN MOVIE_ACTOR ON CREW_MEMBERS.Person_ID = MOVIE_ACTOR.Person_ID
  JOIN MovieProductionDetails ON MOVIE_ACTOR.Movie_ID = MovieProductionDetails.Movie_ID
  Where MovieProductionDetails.Genre = 'Science Fiction'
  GROUP BY CREW_MEMBERS.Person_ID, CREW_MEMBERS.Name, Surname
  ORDER BY NumOfMovies DESC;



 --List of movies where the same person is an director and screenwriter
SELECT DISTINCT CREW_MEMBERS.Person_ID, CREW_MEMBERS.Name, CREW_MEMBERS.Surname, MOVIES.Title
  FROM CREW_MEMBERS
  JOIN MOVIE_CREW_MEMBER ON CREW_MEMBERS.Person_ID = MOVIE_CREW_MEMBER.Person_ID
  JOIN MOVIES ON MOVIE_CREW_MEMBER.Movie_ID = MOVIES.Movie_ID
  WHERE MOVIE_CREW_MEMBER.Movie_ID IN
    (SELECT Movie_ID
    FROM MOVIE_CREW_MEMBER
    WHERE Role_ID = (SELECT Role_ID FROM ROLE WHERE Name = 'Director') AND Person_ID = CREW_MEMBERS.Person_ID)

  AND MOVIE_CREW_MEMBER.Movie_ID IN
    (SELECT Movie_ID
    FROM MOVIE_CREW_MEMBER
    WHERE Role_ID = (SELECT Role_ID FROM ROLE WHERE Name = 'ScreenWriter') AND Person_ID = CREW_MEMBERS.Person_ID)

  AND MOVIE_CREW_MEMBER.Role_ID IN
    (SELECT Role_ID
    FROM ROLE
    WHERE Name IN ('Director', 'ScreenWriter'));




--Which director directed movie with the biggest budget
SELECT TOP 1 CREW_MEMBERS.Name, Surname, CREW_MEMBERS.Person_ID, Title, MOVIES.Movie_ID, Amount
FROM CREW_MEMBERS
JOIN MOVIE_CREW_MEMBER ON CREW_MEMBERS.Person_ID = MOVIE_CREW_MEMBER.Person_ID
JOIN BUDGET ON MOVIE_CREW_MEMBER.Movie_ID = BUDGET.Movie_ID
JOIN MOVIES ON MOVIE_CREW_MEMBER.Movie_ID = MOVIES.Movie_ID
WHERE MOVIE_CREW_MEMBER.Role_ID = (SELECT Role_ID FROM ROLE WHERE Name = 'Director')
ORDER BY Amount DESC;



--List of production companies with the least amount of movie awarded and awards at all
SELECT PRODUCTION_COMPANY.Production_Company_ID, PRODUCTION_COMPANY.Name, COUNT(DISTINCT CASE WHEN WON_AWARDS.Movie_ID IS NOT NULL THEN WON_AWARDS.Movie_ID END) AS NumOfAwardedMovies, COUNT(WON_AWARDS.Award_ID) AS TotalAwards
FROM PRODUCTION_COMPANY
JOIN Production ON PRODUCTION_COMPANY.Production_Company_ID = Production.Production_company_ID
JOIN MOVIES ON Production.Movie_ID = MOVIES.Movie_ID
LEFT JOIN WON_AWARDS ON MOVIES.Movie_ID = WON_AWARDS.Movie_ID
GROUP BY PRODUCTION_COMPANY.Production_Company_ID, PRODUCTION_COMPANY.Name
ORDER BY TotalAwards;




--numbers of movies made in each genre in each decade
SELECT Genre, COUNT(*) AS NumOfMovies, '1990-2000' AS Decade
FROM MovieProductionDetails
WHERE Release_date BETWEEN '1990-01-01' AND '1999-12-31'
GROUP BY Genre
UNION
SELECT Genre, COUNT(*) AS NumOfMovies, '2000-2010' AS Decade
FROM MovieProductionDetails
WHERE Release_date BETWEEN '2000-01-01' AND '2009-12-31'
GROUP BY Genre
UNION
SELECT Genre, COUNT(*) AS NumOfMovies, '2010-2020' AS Decade
FROM MovieProductionDetails
WHERE Release_date BETWEEN '2010-01-01' AND '2019-12-31'
GROUP BY Genre
ORDER BY Decade, NumOfMovies DESC;



--List of the most popular movies based according to their averge rate, num of reviews and num of comments
SELECT Movie_ID, Title, AverageRate, AmountOfReviews, AmountOfComments
FROM 
  (SELECT Movie_ID, Title, AverageRate, AmountOfReviews, AmountOfComments, ROW_NUMBER() OVER (PARTITION BY Movie_ID ORDER BY AverageRate DESC) AS RowNum
   FROM MovieProductionDetails) RankedMovies
WHERE RowNum = 1 AND AverageRate >= 7
ORDER BY AverageRate DESC, AmountOfReviews DESC, AmountOfComments DESC;



--actors and director collaboration that occured more then once
SELECT actors.Person_ID AS Actor_ID, actors.Name AS Actor_Name, actors.Surname AS Actor_Surname, directors.Person_ID AS Director_ID, directors.Name AS Director_Name, directors.Surname AS Director_Surname,  COUNT(*) AS NumOfCollaborations
FROM MOVIE_ACTOR actor_roles
JOIN CREW_MEMBERS actors ON actor_roles.Person_ID = actors.Person_ID --get actors names ect
JOIN MOVIES ON actor_roles.Movie_ID = MOVIES.Movie_ID--get movies on which actor was
JOIN MOVIE_CREW_MEMBER crew_roles ON actor_roles.Movie_ID = crew_roles.Movie_ID--info about all crew who worked at the same movie as actor
JOIN CREW_MEMBERS directors ON crew_roles.Person_ID = directors.Person_ID--gets name of all the crew
JOIN ROLE roles ON crew_roles.Role_ID = roles.Role_ID
WHERE roles.Name = 'Director'
GROUP BY actors.Person_ID, actors.Name, actors.Surname, directors.Person_ID, directors.Name, directors.Surname
HAVING  COUNT(*) >1
ORDER BY NumOfCollaborations DESC;


--how many awrded actor play in this movie
SELECT MOVIES.Movie_ID, MOVIES.Title, CREW_MEMBERS.Name, CREW_MEMBERS.Surname, COUNT(DISTINCT WON_AWARDS.Person_ID) AS AwardedActorsCount
FROM MOVIES
JOIN MOVIE_ACTOR ON MOVIES.Movie_ID = MOVIE_ACTOR.Movie_ID
JOIN WON_AWARDS ON MOVIE_ACTOR.Person_ID = WON_AWARDS.Person_ID
JOIN MOVIE_CREW_MEMBER ON MOVIES.Movie_ID = MOVIE_CREW_MEMBER.Movie_ID
JOIN CREW_MEMBERS ON MOVIE_CREW_MEMBER.Person_ID = CREW_MEMBERS.Person_ID
WHERE MOVIE_CREW_MEMBER.Role_ID = (SELECT Role_ID FROM ROLE WHERE Name = 'Actor')
GROUP BY MOVIES.Movie_ID, MOVIES.Title, CREW_MEMBERS.Name, CREW_MEMBERS.Surname
ORDER BY AwardedActorsCount DESC;


--Movies produced by each company and its average rate (if it has any)
SELECT Movie_ID, Title, ProductionCompany, AverageRate
FROM MovieProductionDetails
WHERE ProductionCompany IS NOT NULL
ORDER BY ProductionCompany;


  