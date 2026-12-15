
from flask import Flask, render_template, request
import psycopg2
import os
from dotenv import load_dotenv

load_dotenv()

app = Flask(__name__)

def get_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        database=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        port=os.getenv("DB_PORT", "5432")
    )

@app.route("/")
def index():
    conn = get_connection()
    cur = conn.cursor()

    cur.execute("""
        SELECT m.movie_id, m.title, m.release_year,
               ROUND(AVG(r.rating), 1) AS rating
        FROM movies m
        LEFT JOIN reviews r ON m.movie_id = r.movie_id
        GROUP BY m.movie_id, m.title, m.release_year
        ORDER BY m.title
    """)

    movies = cur.fetchall()

    cur.close()
    conn.close()

    return render_template("index.html", movies=movies)

@app.route("/movie/<int:movie_id>")
def movie(movie_id):
    conn = get_connection()
    cur = conn.cursor()

    cur.execute("""
        SELECT m.movie_id, m.title, m.release_year,
               m.description, m.duration,
               ROUND(AVG(r.rating), 1) AS rating
        FROM movies m
        LEFT JOIN reviews r ON m.movie_id = r.movie_id
        WHERE m.movie_id = %s
        GROUP BY m.movie_id
    """, (movie_id,))

    movie_data = cur.fetchone()

    cur.execute("""
        SELECT g.name
        FROM genres g
        JOIN movie_genres mg ON g.genre_id = mg.genre_id
        WHERE mg.movie_id = %s
    """, (movie_id,))

    genres = cur.fetchall()

    cur.close()
    conn.close()

    return render_template("movie.html", movie=movie_data, genres=genres)

if __name__ == "__main__":
    app.run(debug=True)
