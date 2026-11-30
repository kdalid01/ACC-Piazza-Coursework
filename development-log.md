# Piazza Development Log

**Repository:** [ACC-Piazza-Coursework](https://github.com/kdalid01/ACC-Piazza-Coursework)

---

## Milestone 1 — Initial Setup

### 4 November 2026 — Project Setup

- Created and cloned my GitHub repository.

- Set up Python, FastAPI and the virtual environment.

- Created and tested the `/health` endpoint.

- Added `README.md`, `requirements.txt` and `.gitignore`.

**Sources:** Week 1 labs.

**Milestone 1 — Initial Setup:** Completed the initial project setup and health endpoint.

---

## Milestone 2 — Application Development

### 13 November 2026 — Database Setup

- Set up SQLite and SQLAlchemy using the Week 3 examples.

- Created the User model and `seed.py`.

- Created the database and checked the table.

- Kept the database code in separate files, as shown in the labs.

**Sources:** Week 3, Part 1.

### 13 November 2026 — FastAPI and Pydantic

- Added `get_db()` to connect FastAPI to the database.
    
- Created a temporary `/users` endpoint.
    
- Added `schemas.py` to control what user data is returned.
    
- Excluded password hashes from API responses.
    

**Sources:** Week 3, Parts 2–3.

### 13 November 2026 — Post API and Automated Testing

- Added the Post model, Pydantic schemas and endpoints for creating and retrieving posts.
    
- Moved the FastAPI routes into `application.py` to make testing easier.
    
- Added three unit test cases for post expiry boundaries.
    
- Added five API tests covering creation, retrieval, validation, missing posts and database persistence.
    
- Used temporary SQLite databases to keep tests independent.
    
- Fixed an import error in `application.py`.
    

**Testing:** `python -m pytest -v` — 8 passed (3 unit cases and 5 API tests).

**Sources:** Week 3, Parts 2–3 and Weekend Activity. I used ChatGPT to explain testing and troubleshoot errors. The explanations helped me understand why errors occurred and how to fix them independently.

### 15 November 2026 — User Authentication and Post Authors

- Added user registration and login using password hashing and JWT authentication.
    
- Created `security.py` and an authentication router.
    
- Protected the post endpoints so users must log in before accessing them.
    
- Linked posts to their authors using a foreign key.
    
- Updated the Pydantic schemas for registration, login and authentication.
    
- Used environment variables to keep the JWT secret out of the source code.
    

**Sources:** Week 4 labs and Piazza coursework specification. I used ChatGPT to help understand JWT authentication, password hashing and troubleshoot errors.

### 16 November 2026 — Post Topics, Expiry and Testing

- Added the four coursework topics: Politics, Health, Sport and Tech.
    
- Created a many-to-many relationship so posts can belong to multiple topics.
    
- Added filtering to retrieve posts by topic.
    
- Added validation for post titles, bodies and expiry timestamps.
    
- Implemented Live and Expired post status, including the exact expiry boundary.
    
- Added filtering to retrieve posts by status.
    
- Updated the API tests to use authentication tokens and the new post structure.
    
- Added tests checking that unauthenticated users cannot access posts and that `/health` remains public.
    
- Fixed indentation, import and variable errors while updating the application.
    

**Testing:** `python -m pytest -v` — 10 passed (3 expiry boundary tests and 7 API tests), 1 warning.

**Sources:** Week 3 and Week 4 labs, and the Piazza coursework specification. I used ChatGPT to help understand pytest fixtures, explain error messages, and help with debugging issues in my tests code (AI was used as a learning and troubleshooting aid).

### 17 November 2026 — Reactions and Comments

- Implemented a Reaction model to store likes and dislikes and link them to users and posts.
    
- Created an endpoint for adding or changing reactions.
    
- Made sure each user can only have one reaction per post. If they change their mind, the existing reaction is updated rather than adding another one.
    
- Implemented checks to stop users from liking or disliking their own posts, or reacting to expired posts.
    
- Created the Comment model and an endpoint for adding comments.
    
- Users can leave multiple comments, including on their own posts, but not once a post has expired.
    
- Updated the post responses to show comments alongside the like and dislike counts.
    

**Sources:** Piazza coursework specification and Week 3–4 labs. I used ChatGPT to help understand SQLAlchemy relationships, reaction logic, response schemas and debug my code.

### 18 November 2026 — Most-Active Posts and Automated Testing

- Implemented the `GET /topics/{topic}/most-active` endpoint to find the most-active live post in a topic.
    
- Added ranking rules using the total number of likes and dislikes. If posts have the same score, the newer post wins, followed by the lowest post ID if the timestamps are also the same.
    
- Ensured expired posts are ignored and the endpoint returns an empty list if there are no live posts.
    
- Added automated tests for reactions, comments, expiry restrictions and most-active ranking.
    
- Tested repeated and changing reactions, commenting on expired posts, invalid login details and JWT tokens.
    
- Added tests for ranking ties and checked that expired posts cannot win.
    
- Added tests for duplicate registration, incorrect passwords, invalid JWTs and expired JWTs.
    
- Fixed a FastAPI response validation error caused by the ranking endpoint returning `None` instead of a list.
    

**Sources:** Piazza coursework specification and Week 3–4 labs. I used ChatGPT to understand pytest assertions and help debug failed tests.

### 19 November 2026 — Database Integrity and Final Application Improvements

- Added a `CheckConstraint` to the Reaction model so the database only accepts like or dislike.
    
- Enabled foreign-key checks in SQLite to make sure the relationships between records are valid.
    
- Made comments store and return UTC timestamps consistent with posts.
    
- Updated `.gitignore` to exclude `.env` so I don't accidentally upload secrets to GitHub.
    
- Went through the coursework requirements to check that I had implemented all the main application features.
    
- Reviewed what still needed testing before moving on to Docker.
    

**Testing:** `python -m pytest --collect-only -q` — pytest collected 34 tests (28 API tests and 6 unit test cases), 1 warning.

**Database limitation note:** The new database constraints apply to newly created tables. Existing tables would need to be updated separately.

**Sources:** Piazza coursework specification, Week 3–4 labs and SQLAlchemy/SQLite concepts from the module. I used ChatGPT for troubleshooting errors.

**Milestone 2 — Application Development:** Completed implementation of the required Piazza endpoints and main rules. Full automated testing to be covered in Milestone 3.

---

## Milestone 3 — Automated Testing

### 20-24 November 2026 — Final Testing and Test Matrix

- Completed the TC01–TC20 coursework scenario using Olga, Nick, Mary and Nestor.
    
- Added `test_piazza_scenario.py` to check the complete scenario, including registration, login, posts, reactions, comments, expiry and most-active ranking.
    
- Used pytest's `monkeypatch` fixture to control the application clock and test expiry before, at and after the exact expiry time.
    
- Added further API tests for invalid input, authentication, reactions, comments, topic and status filtering, and ranking rules.
    
- Added unit tests for reaction counts and UTC timestamp conversion, alongside the existing expiry tests.
    
- Used parameterisation to test different invalid post fields and authentication requirements without repeating the same code.
    
- Reviewed the tests and updated some with repeated checks already covered by the main scenario.
    
- Fixed test collection errors caused by accidentally removing a functions while combining the validation tests.
    
- Created `test-matrix.md` to document which tests cover which coursework requirements.
    
- Updated `README.md` with the project structure, setup instructions, API endpoints and testing instructions.
    

**Testing:**

Ran the tests separately and then ran the complete suite.

- `python -m pytest tests/test_rules.py -v` — 8 passed.
    
- `python -m pytest tests/test_api.py tests/test_piazza_scenario.py -v` — 40 passed.
    
- `python -m pytest -v` — 48 passed, 0 failed, 0 skipped, 1 warning in 10.18 seconds.
    

All tests passed on 24 November 2026.

**Limitations:**

The API tests use a local temporary SQLite database, so they do not prove that the application works in Docker or Kubernetes. These will be tested separately during deployment.

The persistence test checks that data survives restarting the application while using the same database file. It does not test recovery after a database or storage failure.

**Sources:** Piazza coursework specification, Week 3–4 labs and pytest documentation. I used ChatGPT to help understand pytest fixtures and parameterisation, and help with debugging my code. 

**Milestone 3 — Automated Testing:** Completed the TC01–TC20 scenario, additional API tests and unit tests. All 48 tests passed.

---

## Milestone 4 — Docker Containerisation and GCP VM

### 29 November 2026 - Preparing the Application for Docker

- Updated `database.py` to allow the database location to be configured using the `DATABASE_PATH` environment variable, while keeping the original database location for local development.
- Created `.env.example` to document the required environment variables without including real secrets.
- Updated `.gitignore` to exclude private configuration files, database files and temporary files.
- Created `.dockerignore` to exclude unnecessary and sensitive files from the Docker build context.
- Created a Dockerfile based on the Week 6 lab example, adapting it to include the different Python files and authentication router used in Piazza.
- Used the Python 3.14 slim image instead of Python 3.12 from the lab example, as I had developed and tested my application using Python 3.14.8.

**Testing:** `python -m pytest -v` — 48 passed, 1 warning in 9.95 seconds.

All existing tests still passed after changing the database configuration.

### 29 November 2026 — Building and Publishing the Docker Image

- Committed and pushed the Docker configuration and database changes to GitHub.
- Reused the `lab-5` GCP VM from the module labs.
- Cloned my coursework repository onto the VM.
- Built the Docker image using the Dockerfile and the dependencies in `requirements.txt`.
- Published the image to Docker Hub using the version tag `1.0`.
- Recorded the source commit SHA, image ID and registry digest.

**Build command:** `docker build -t kdalid01/piazza:1.0 .`

**Build result:** All nine Dockerfile instructions completed successfully.

**Docker Hub image:** `kdalid01/piazza:1.0`

**Registry digest:**

`sha256:adc4a89aa06116e913b09763d9f268c7f3060133efef6d5915eb90f5fb359fda`

**Problem encountered:** I misspelled director name when saving the Docker push output with `tee`. Although the image was successfully published, the evidence was not saved. I repeated the push using the correct directory and checked that both attempts returned the same registry digest. This helped me understand how Linux pipelines and exit statuses work.

### 29 November 2026 — Running Piazza on the GCP VM

- Created a private `.env` file and generated a JWT secret on the VM.
- Created a Docker named volume called `piazza-data` and mounted it at `/data` inside the container.
- Pulled the published image from Docker Hub and checked its registry digest.
- Started the Piazza container using the environment configuration and named volume.
- Mapped port 80 on the VM to port 8000 inside the container, following the Week 6 lab example.
- Checked that the container was running and that the SQLite database had been created inside the mounted directory.
- Tested the health endpoint from the VM and received HTTP 200 OK.

### 29 November 2026 — External API Testing

Tested the application from my computer using Swagger and the external IP address of the GCP VM.

| Request | Result |
|---|---|
| GET /health | 200 OK |
| POST /auth/register | 201 Created |
| POST /auth/login | 200 OK |
| POST /posts | 201 Created |
| GET /posts/{post_id} | 200 OK |

I successfully registered a user, logged in, created a post and retrieved it. I checked that the retrieved post matched the original post. This confirmed that the application works inside Docker and can store and retrieve data using the mounted SQLite database.

### 30 November 2026 — Documentation

- Updated `README.md` with the instructions for building, publishing and running the Docker image.
- Documented the environment configuration, named volume, image version, registry digest and deployment testing.
- Collected the containerisation and VM deployment evidence for the coursework report.

**Limitations:**

Although I checked that the database was stored in the mounted volume, I have not yet tested whether records survive container replacement. This will be tested in the next stage.

**Collected evidence:**

- EV05 — Docker image build.
- EV06 — Docker Hub image and registry digest.
- EV07 — Running container and persistent storage.
- EV08 — External API verification.

**Related commit:**

[Docker configuration and database changes – 3cc47e8](https://github.com/kdalid01/ACC-Piazza-Coursework/commit/3cc47e84bd7c28eae8711e943a62d191d34de2df)

**Sources:** Piazza coursework specification, Week 5–6 labs and the Docker Hub tutorial. I used ChatGPT to help understand Docker images, containers, and organise evidence for the report.

**Milestone 4 — Docker Containerisation:** Successfully built and published version 1.0 of the Piazza Docker image, deployed it on the GCP VM and tested the API from my computer.


### 30 November 2026 — Application update (version 1.1)

- Added the application version to the health endpoint to verify the Kubernetes update.
- Added a DELETE endpoint allowing authenticated users to delete their own live or expired posts.
- Added an ownership check to prevent users from deleting other users' posts.
- Configured SQLAlchemy cascade deletion to remove associated comments and reactions.
- Added seven API tests covering deletion, authentication, authorisation and related database records.
- Updated the README and test_matrix.

**Testing:** Ran `python -m pytest -v` — all passed successfuly.

**Design decision:** Authors can delete their posts even after expiry. The changes did not require a database schema migration, allowing the updated application to use the existing database.

**AI assistance:** Used ChatGPT to help understand ORM cascade deletion and help with debuging additional API tests.


**Next steps:**

- Publish and deploy a new version of the application.

