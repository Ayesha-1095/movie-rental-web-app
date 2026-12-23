# Third Normal Films: Movie Rental Web App

A streaming-style movie rental website built with **ASP.NET Razor pages** and **PostgreSQL**. I designed and built the three main pages (browse, details and create) and their styling on top of a course-provided starter project. Every page is driven by SQL queries.

**Tools:** ASP.NET (Razor), C#, PostgreSQL, SQL, HTML, CSS, Bootstrap

**Demo video:** [Watch the walkthrough on LinkedIn](https://www.linkedin.com/feed/update/urn:li:activity:7535618617456009216/)

## Screenshots

**Home page: search bar, featured movie and genre rows**

![Home page](Screenshots/01-home.png)
![Genre rows](Screenshots/02-genre-rows.png)

**Movie details: cast, store availability, loan history and rental statistics**

![Details page](Screenshots/03-details.png)
![Rental statistics](Screenshots/04-details-stats.png)

**Create movie form with validation**

![Create page](Screenshots/05-create.png)

## Features

- **Browse by genre** in a streaming-style layout, with a featured movie banner (the newest release) and one scrolling row per genre
- **Search** by title, actor or genre, and **sort** results A to Z or Z to A
- **Details page** with genres, cast, copies available by store, loan history and rental statistics (times rented, late fees collected, copies on loan, average price paid)
- **Create form** with server-side validation: the classification must be an allowed value, and the release year, runtime and price must be within valid ranges

## Project structure

```
movie-rental-web-app/
├── README.md
├── Views/
│   └── Movies/
│       ├── Index.cshtml
│       ├── Details.cshtml
│       └── Create.cshtml
├── Content/
│   └── reeldeal.css
├── database/
│   └── movie_rental_portfolio.sql
└── screenshots/
```

## What I wrote

This repository contains only the files I wrote. The rest of the starter project (configuration, shared layout and other course files) is not included.

| File | What it does |
|---|---|
| `Views/Movies/Index.cshtml` | Home page: search and filter form, featured banner and genre rows |
| `Views/Movies/Details.cshtml` | Movie details: genres, cast, store availability, loan history and statistics |
| `Views/Movies/Create.cshtml` | Form to add a movie, with validation and error messages |
| `Content/reeldeal.css` | My custom stylesheet for the streaming-style design, built on top of Bootstrap 5 |
| `database/movie_rental_portfolio.sql` | PostgreSQL script that creates the 10 tables and loads 30 films with genres and cast |

## Database

The script creates a relational schema with 10 tables: `stores`, `customers`, `movies`, `genres`, `actors`, `movie_genres`, `movie_actors`, `copies`, `rentals` and `rental_items`. The table structure is based on a course assignment database; the film data was rewritten for this portfolio version. Customers, stores, copies and rentals are synthetic.

The pages use joins, subqueries, filters, aggregates (such as `STRING_AGG` for the cast list) and availability checks. All values are passed to queries as parameters rather than joined into the SQL text.

To try the database, create a new empty PostgreSQL database and run `database/movie_rental_portfolio.sql`.

## Running the app

The pages need the course starter project (layout, configuration and a database connection named `movierental`), which is not included here, so the app can't be run from this repository alone. The screenshots and demo video show it working.

## Notes

- Movie posters are used for demonstration only and are not included in this repository.
- Part of a university course project at Adelaide University. The starter code was provided by the course.

## Author

Ayesha Siddiqa, Bachelor of Data Analytics, Adelaide University
[LinkedIn](https://www.linkedin.com/in/ayesha-siddiqa-148064327/) · [GitHub](https://github.com/Ayesha-1095)
