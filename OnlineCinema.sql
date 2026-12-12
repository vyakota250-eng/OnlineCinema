
CREATE TABLE users (
    user_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    registration_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE TABLE genres (
    genre_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE movies (
    movie_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    release_year INT NOT NULL CHECK (release_year >= 1888),
    description TEXT,
    duration INT NOT NULL CHECK (duration > 0)
);

CREATE TABLE movie_genres (
    movie_id INT NOT NULL REFERENCES movies(movie_id),
    genre_id INT NOT NULL REFERENCES genres(genre_id),
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE reviews (
    review_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id),
    movie_id INT NOT NULL REFERENCES movies(movie_id),
    rating NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 1 AND 10),
    review_text TEXT,
    review_date DATE NOT NULL DEFAULT CURRENT_DATE,
    UNIQUE (user_id, movie_id)
);

CREATE TABLE subscriptions (
    subscription_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id),
    plan_name VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    CHECK (end_date IS NULL OR end_date >= start_date)
);

CREATE TABLE watch_history (
    history_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id),
    movie_id INT NOT NULL REFERENCES movies(movie_id),
    watched_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    watch_duration INT NOT NULL CHECK (watch_duration >= 0)
);

CREATE INDEX idx_movies_title ON movies(title);
CREATE INDEX idx_reviews_movie_rating ON reviews(movie_id, rating);
CREATE INDEX idx_watch_history_user_movie ON watch_history(user_id, movie_id);

INSERT INTO users (username, email) VALUES
('Alex', 'alex@mail.com'),
('John', 'john@mail.com'),
('Maria', 'maria@mail.com');

INSERT INTO genres (name) VALUES
('Action'),
('Comedy'),
('Sci-Fi'),
('Drama');

INSERT INTO movies (title, release_year, description, duration) VALUES
('Interstellar', 2014, 'Space exploration movie', 169),
('The Matrix', 1999, 'Virtual reality action movie', 136),
('The Mask', 1994, 'Comedy about a magical mask', 101),
('Inception', 2010, 'A movie about dreams', 148),
('The Shawshank Redemption', 1994, 'Drama about friendship and hope', 142);

INSERT INTO movie_genres (movie_id, genre_id) VALUES
(1, 3),
(1, 4),
(2, 1),
(2, 3),
(3, 2),
(4, 1),
(4, 3),
(5, 4);

INSERT INTO reviews (user_id, movie_id, rating, review_text) VALUES
(1, 1, 9.5, 'Amazing movie'),
(2, 1, 9.0, 'Great story'),
(3, 2, 9.2, 'Excellent film'),
(1, 3, 8.0, 'Very funny'),
(2, 4, 8.8, 'Interesting plot'),
(3, 5, 9.7, 'Wonderful drama');

INSERT INTO subscriptions (user_id, plan_name, start_date, end_date) VALUES
(1, 'Premium', '2026-01-01', '2027-01-01'),
(2, 'Standard', '2026-02-01', '2027-02-01'),
(3, 'Premium', '2026-03-01', '2027-03-01');

INSERT INTO watch_history (user_id, movie_id, watch_duration) VALUES
(1, 1, 169),
(1, 2, 100),
(2, 3, 101),
(3, 5, 142);

SELECT m.title, g.name AS genre
FROM movies m
JOIN movie_genres mg ON m.movie_id = mg.movie_id
JOIN genres g ON mg.genre_id = g.genre_id
WHERE g.name = 'Sci-Fi';

SELECT m.title, ROUND(AVG(r.rating), 2) AS average_rating
FROM movies m
JOIN reviews r ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title
HAVING AVG(r.rating) >= 8.5
ORDER BY average_rating DESC;
