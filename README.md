# Piazza API

The Piazza application is a backend discussion platform developed as part of the Advanced Cloud Computing coursework.

Users can register, log in, create posts, react to other users' posts and leave comments. Posts can belong to different topics and have an expiry time. The application also identifies the most-active live post in each topic.

## Technologies

- Python
- FastAPI – for building the REST API
- SQLAlchemy – for working with the database
- SQLite – for storing users, posts, topics, reactions and comments
- Pydantic – for validating request data
- JWT – for user authentication
- Argon2 – for password hashing
- pytest – for automated testing
- FastAPI TestClient – for testing API requests

## Local Setup

### 1. Clone the repository

```
git clone https://github.com/kdalid01/ACC-Piazza-Coursework.git
cd ACC-Piazza-Coursework
```

### 2. Create a virtual environment

```
python -m venv .venv
```

Activate it on Windows PowerShell:

```
.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```
python -m pip install -r requirements.txt
```

### 4. Configure JWT authentication

The application needs a `JWT_SECRET` environment variable to sign and verify authentication tokens.

Generate a random secret using Python:

```
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

Set the environment variable in PowerShell, replacing the example with the generated value:

```
$env:JWT_SECRET = "paste-your-generated-secret-here"
```

Use the same secret when restarting the application so previously issued tokens can still be verified until they expire. Keep the secret secure - do not commit it or `.env` files to GitHub.

## Run the API

From the project folder, with the virtual environment activated and `JWT_SECRET` configured:

```
python -m uvicorn main:app --reload
```

API documentation:

[http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)

Health endpoint:

[http://127.0.0.1:8000/health](http://127.0.0.1:8000/health)

The health endpoint returns:

```
{
  "status": "healthy"
}
```

## Authentication

Users must register and log in before accessing the main application endpoints.

The application uses Argon2 to hash passwords before storing them in SQLite. Password hashes are not returned in API responses.

After logging in, users receive a JWT access token, which expires after 30 minutes. Protected requests must include the token in the Authorization header:

```
Authorization: Bearer <access_token>
```

The API documentation at `/docs` can be used to try the endpoints. Register a user, log in, then use the **Authorize** option to provide the token.

## API Endpoints

|Method|Endpoint|Description|
|---|---|---|
|GET|`/health`|Check that the API is running|
|POST|`/auth/register`|Register a user|
|POST|`/auth/login`|Log in and receive a JWT|
|GET|`/posts`|Browse posts, optionally filtering by topic and status|
|GET|`/posts/{post_id}`|Retrieve a post|
|POST|`/posts`|Create a post|
|PUT|`/posts/{post_id}/reaction`|Like or dislike a post|
|POST|`/posts/{post_id}/comments`|Add a comment|
|GET|`/topics/{topic}/most-active`|Find the most-active live post in a topic|
The supported topics are Politics, Health, Sport and Tech. A post can belong to more than one topic.

Posts must have a title, body, at least one topic and a future expiry timestamp with timezone information.

A post is Live before its expiry time and Expired at or after that time. Expired posts can still be read, but users cannot add new reactions or comment on them.

Users cannot react to their own posts, but they can comment on them.

Each user can have one reaction per post. Repeating a reaction does not increase the count, and changing it updates the existing reaction.

The most-active post is selected using the total number of likes and dislikes. If posts have equal scores, the newer post is shown. If their creation times are also equal, the post with the lowest ID is shown. Expired posts are excluded.

## Database

The application uses SQLAlchemy with a local SQLite database stored in `piazza.db`.

The database contains models for:
- Users
- Posts
- Topics
- Reactions
- Comments

Posts and topics have a many-to-many relationship.

I included a uniqueness constraint in reaction model to ensure that each user can only have one reaction to each post. I also enabled foreign-key checks in SQLite to make sure the relationships between the tables are valid.

I added the database file to `.gitignore` because it contains local data and should not be uploaded to GitHub.

## Automated Testing

I used pytest for unit tests and FastAPI TestClient for API integration tests.

The unit tests check application rules directly, including expiry boundaries, reaction counts and UTC timestamp conversion.

The API tests check successful and rejected requests, covering authentication, post creation and retrieval, validation, reactions, comments, expiry, filtering, ranking and database persistence.

The coursework's TC01–TC20 scenario is covered by a separate integration test.

### Run all tests

```
python -m pytest -v
```

### Run the unit tests

```
python -m pytest tests/test_rules.py -v
```

### Run the API tests

```
python -m pytest tests/test_api.py tests/test_piazza_scenario.py -v
```

### Run the coursework scenario

```
python -m pytest tests/test_piazza_scenario.py -v
```

### Test results

Final test run: **24 November 2026**

|Test group|Passed|Failed|Skipped|
|---|---|---|---|
|Unit tests|8|0|0|
|API tests|39|0|0|
|Coursework scenario|1|0|0|
|**Total**|**48**|**0**|**0**|

All 48 tests passed. The full suite completed in 10.18 seconds. Information about the test cases and expected results are recorded in [test-matrix.md](test-matrix.md).

## Project Structure

```text
ACC-Piazza-Coursework/
├── routers/
│   ├── __init__.py
│   └── auth.py
├── tests/
│   ├── conftest.py
│   ├── test_api.py
│   ├── test_piazza_scenario.py
│   └── test_rules.py
├── .gitignore
├── application.py
├── database.py
├── development-log.md
├── main.py
├── models.py
├── README.md
├── requirements.txt
├── rules.py
├── schemas.py
├── security.py
├── seed.py
└── test-matrix.md
```

- `main.py` – starts the FastAPI application.
- `application.py` – contains the main API endpoints.
- `database.py` – sets up the SQLite database connection.
- `models.py` – defines the database tables and their relationships.
- `schemas.py` – validates the data sent to and returned by the API.
- `rules.py` – contains functions for checking post expiry and handling UTC timestamps.
- `security.py` – handles password hashing and JWT authentication.
- `routers/auth.py` – contains registration and login endpoints.
- `seed.py` – adds sample data to the database.
- `tests/` – contains the fixtures, unit tests, API tests and TC01–TC20 coursework scenario.
- `test-matrix.md` – shows which coursework requirements are covered by my tests.
- `development-log.md` – records my progress, problems and fixes.

## Development Status

### Milestone 1 – Initial Setup

Created the GitHub repository, configured the Python environment and implemented the initial FastAPI application with a health endpoint.

### Milestone 2 – Piazza Application

Implemented the database models, API endpoints, authentication, input validation, topics, reactions, comments, post expiry and most-active post selection.

### Milestone 3 – Automated Testing

Completed the TC01–TC20 integration scenario, additional API tests and direct unit tests. 
All 48 tests passed on 24 November 2026.

### Milestone 4 – Docker and GCP VM

Not yet completed.

### Milestone 5 – Kubernetes

Not yet completed.

## Limitations

The automated tests use a local SQLite database and do not demonstrate that the application works in Docker or Kubernetes. This will be tested during deployment at later stages.

The persistence test checks application restarts using the same database file, but does not test recovery from database or storage failure.

## Development Log

The implementation steps, testing progress, problems encountered and fixes are recorded in [development-log.md](development-log.md).

The project was developed using the Advanced Cloud Computing coursework specification and the module's lab materials. I also used ChatGPT to help explain new concepts, troubleshoot errors and review my testing approach.