# Piazza API

The Piazza application is a backend discussion platform developed as part of the Advanced Cloud Computing coursework.

Users can register, log in, create posts, react to other users' posts and leave comments. Authors can delete their own posts at any time. Associated comments and reactions are also deleted. Users cannot delete posts belonging to another author. Posts can belong to different topics and have an expiry time. The application also identifies the most-active live post in each topic.

## Technologies

- Python 3.14
- FastAPI – for building the REST API
- SQLAlchemy – for working with the database
- SQLite – for storing users, posts, topics, reactions and comments
- Pydantic – for validating request data
- JWT – for user authentication
- Argon2 – for password hashing
- pytest – for automated testing
- FastAPI TestClient – for testing API requests
- Docker – for containerising the application
- Docker Hub – for storing versioned Docker images
- Google Cloud Platform – for deploying the application on a VM
- Kubernetes and Google Kubernetes Engine (GKE) – for deploying and managing the containerised application

## Local Setup

### 1. Clone the repository

```bash
git clone https://github.com/kdalid01/ACC-Piazza-Coursework.git
cd ACC-Piazza-Coursework
```

### 2. Create a virtual environment

```powershell
python -m venv .venv
```

Activate it on Windows PowerShell:

```powershell
.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```powershell
python -m pip install -r requirements.txt
```

### 4. Configure JWT authentication

The application needs a `JWT_SECRET` environment variable to sign and verify authentication tokens.

Generate a random secret using Python:

```powershell
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

Set the environment variable in PowerShell, replacing the example with the generated value:

```powershell
$env:JWT_SECRET = "paste-your-generated-secret-here"
```

The secret must be at least 32 characters long.

Use the same secret when restarting the application so previously issued tokens can still be verified until they expire. Keep the secret secure - do not commit it or private `.env` files to GitHub.

## Run the API

From the project folder, with the virtual environment activated and `JWT_SECRET` configured:

```powershell
python -m uvicorn main:app --reload
```

API documentation:

http://127.0.0.1:8000/docs

Health endpoint:

http://127.0.0.1:8000/health

The health endpoint in version 1.1 returns:

```json
{
  "status": "healthy",
  "version": "1.1"
}
```

## Authentication

Users must register and log in before accessing the main application endpoints.

The application uses Argon2 to hash passwords before storing them in SQLite. Password hashes are not returned in API responses.

After logging in, users receive a JWT access token, which expires after 30 minutes. Protected requests must include the token in the Authorization header:

```text
Authorization: Bearer <access_token>
```

The API documentation at `/docs` can be used to try the endpoints. Register a user, log in, then use the **Authorize** option to provide the token.

## API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/health` | Check that the API is running |
| POST | `/auth/register` | Register a user |
| POST | `/auth/login` | Log in and receive a JWT |
| GET | `/posts` | Browse posts, optionally filtering by topic and status |
| GET | `/posts/{post_id}` | Retrieve a post |
| POST | `/posts` | Create a post |
| DELETE | `/posts/{post_id}` | Delete own post |
| PUT | `/posts/{post_id}/reaction` | Like or dislike a post |
| POST | `/posts/{post_id}/comments` | Add a comment |
| GET | `/topics/{topic}/most-active` | Find the most-active live post in a topic |

The supported topics are Politics, Health, Sport and Tech. A post can belong to more than one topic.

Posts must have a title, body, at least one topic and a future expiry timestamp with timezone information.

A post is Live before its expiry time and Expired at or after that time. Expired posts can still be read, but users cannot add new reactions or comment on them.

Users cannot react to their own posts, but they can comment on them.

Each user can have one reaction per post. Repeating a reaction does not increase the count, and changing it updates the existing reaction.

The most-active post is selected using the total number of likes and dislikes. If posts have equal scores, the newer post is shown. If their creation times are also equal, the post with the lowest ID is shown. Expired posts are excluded.

## Database

The application uses SQLAlchemy with SQLite. For local development, the database is stored in `piazza.db` by default.

The database location can be changed using the `DATABASE_PATH` environment variable. This allows the same application to run locally or in a Docker container without changing the source code.

The database contains models for:

- Users
- Posts
- Topics
- Reactions
- Comments

Posts and topics have a many-to-many relationship.

I included a uniqueness constraint in the reaction model to ensure that each user can only have one reaction to each post. I also enabled foreign-key checks in SQLite to make sure the relationships between the tables are valid.

I added the database file to `.gitignore` because it contains local data and should not be uploaded to GitHub.

## Automated Testing

I used pytest for unit tests and FastAPI TestClient for API integration tests.

The unit tests check application rules directly, including expiry boundaries, reaction counts and UTC timestamp conversion.

The API tests check successful and rejected requests, covering authentication, post creation and retrieval, validation, reactions, comments, expiry, filtering, ranking and database persistence.

The coursework's TC01–TC20 scenario is covered by a separate integration test.

Make sure the virtual environment is activated and `JWT_SECRET` is configured before running the tests.

### Run all tests

```powershell
python -m pytest -v
```

### Run the unit tests

```powershell
python -m pytest tests/test_rules.py -v
```

### Run the API tests

```powershell
python -m pytest tests/test_api.py tests/test_piazza_scenario.py -v
```

### Run the coursework scenario

```powershell
python -m pytest tests/test_piazza_scenario.py -v
```

### Test results

Milestone 3 test run: **24 November 2026**

| Test group | Passed | Failed | Skipped |
|---|---:|---:|---:|
| Unit tests | 8 | 0 | 0 |
| API tests | 39 | 0 | 0 |
| Coursework scenario | 1 | 0 | 0 |
| **Total** | **48** | **0** | **0** |

All 48 tests passed. The full suite completed in 10.18 seconds.

I ran all the tests again on 29 November 2026 after making the database location configurable for Docker.

Result: 48 passed, 1 warning in 9.95 seconds.

Information about the test cases and expected results is recorded in [test_matrix.md](test_matrix.md).

I added new tests API integration tests after the functionality update for the version 1.1 of the Piazza app: 

Test category	| Version 1.0	| Version 1.1
Unit tests |	8	| 8
API integration tests |	40 |	46
Total	| 48 |	54

## Docker and GCP VM Deployment

I containerised Piazza using the official `python:3.14-slim` base image and the dependencies listed in `requirements.txt`.

The `.dockerignore` file excludes local database files, private configuration, virtual environments and other unnecessary files from the build context.

I built and ran the image on the existing `lab-5` GCP VM used in the module labs.

### 1. Build the image

The following commands are run from the project directory on a Linux VM with Docker installed.

```bash
docker build -t kdalid01/piazza:1.0 .
docker images kdalid01/piazza
```

### 2. Publish to Docker Hub

To publish the image using the repository owner's Docker Hub account:

```bash
docker login -u kdalid01
docker push kdalid01/piazza:1.0
```

Docker Hub repository:

https://hub.docker.com/r/kdalid01/piazza

Image: `kdalid01/piazza:1.0`

Registry digest:

```text
sha256:adc4a89aa06116e913b09763d9f268c7f3060133efef6d5915eb90f5fb359fda
```

Source commit:

```text
3cc47e84bd7c28eae8711e943a62d191d34de2df
```

### 3. Configure the environment

The `.env.example` file contains placeholders for the runtime configuration.

| Variable | Purpose |
|---|---|
| `JWT_SECRET` | Secret used for signing and verifying JWTs |
| `DATABASE_PATH` | SQLite database location |

On the VM, create a private `.env` file if one does not already exist:

```bash
cp .env.example .env
chmod 600 .env
```

Generate and save the JWT secret and database location:

```bash
JWT_SECRET=$(python3 -c "import secrets; print(secrets.token_hex(32))")
printf 'JWT_SECRET=%s\nDATABASE_PATH=/data/piazza.db\n' "$JWT_SECRET" > .env
unset JWT_SECRET
```

Keep the same `.env` file when replacing the container. The real secret is not included in the Docker image or Git repository.

### 4. Pull and run the image

```bash
docker pull kdalid01/piazza:1.0
```

Check the registry digest:

```bash
docker image inspect kdalid01/piazza:1.0 --format '{{json .RepoDigests}}'
```

Create a named volume for the SQLite database:

```bash
docker volume create piazza-data
```

Run the container:

```bash
docker run -d --name piazza -p 80:8000 --env-file .env --mount type=volume,source=piazza-data,target=/data kdalid01/piazza:1.0
```

The database is stored at `/data/piazza.db` inside the mounted volume. This means the database is stored separately from the container and is not deleted when the container is removed.

Port 80 on the VM is mapped to port 8000 inside the container.

### 5. Verify the deployment

Check that the container is running and the volume is mounted:

```bash
docker ps
docker logs piazza
docker inspect piazza --format '{{json .Mounts}}'
docker inspect piazza --format '{{.Config.Image}} {{.Image}}'
```

Test the health endpoint from the VM:

```bash
curl -i http://127.0.0.1/health
```

To access Swagger from an external computer, use the VM's current external IP address:

```text
http://<VM_EXTERNAL_IP>/docs
```

The GCP firewall must allow HTTP traffic from the testing client.

I tested the following endpoints from my computer on 29 November 2026:

| Request | Result |
|---|---|
| GET /health | 200 OK |
| POST /auth/register | 201 Created |
| POST /auth/login | 200 OK |
| POST /posts | 201 Created |
| GET /posts/{post_id} | 200 OK |

I checked that the retrieved post matched the post I had created.

### 6. Stop and remove the container

```bash
docker stop piazza
docker rm piazza
```

The container can be recreated using the same `docker run` command, `.env` file and named volume.

Do not remove the `piazza-data` volume unless the stored data is no longer needed.

Stop the VM through the GCP Console when it is not in use to avoid unnecessary compute charges.

## Project Structure

```text
ACC-Piazza-Coursework/
├── kubernetes/
│   ├── configmap.yaml
│   ├── deployment.yaml
│   ├── pvc.yaml
│   └── service.yaml
├── routers/
│   ├── __init__.py
│   └── auth.py
├── tests/
│   ├── conftest.py
│   ├── test_api.py
│   ├── test_piazza_scenario.py
│   └── test_rules.py
├── .dockerignore
├── .env.example
├── .gitignore
├── application.py
├── database.py
├── development-log.md
├── Dockerfile
├── main.py
├── models.py
├── README.md
├── requirements.txt
├── rules.py
├── schemas.py
├── security.py
├── seed.py
└── test_matrix.md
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
- `test_matrix.md` – shows which coursework requirements are covered by my tests.
- `development-log.md` – records my progress, problems and fixes.
- `kubernetes/` – contains the Deployment, Service, ConfigMap and PersistentVolumeClaim manifests.
- `Dockerfile` – contains instructions for building the application image.
- `.dockerignore` – excludes unnecessary and private files from the Docker build.
- `.env.example` – provides an example of the required runtime configuration.

## Development Status

### Milestone 1 – Initial Setup

Created the GitHub repository, configured the Python environment and implemented the initial FastAPI application with a health endpoint.

### Milestone 2 – Piazza Application

Implemented the database models, API endpoints, authentication, input validation, topics, reactions, comments, post expiry and most-active post selection.

### Milestone 3 – Automated Testing

Completed the TC01–TC20 integration scenario, additional API tests and direct unit tests.

All 48 tests passed on 24 November 2026.

### Milestone 4 – Docker and GCP VM

Containerised the application, published version 1.0 to Docker Hub and deployed it on the GCP VM with persistent SQLite storage.

Successfully tested the deployed API using Swagger from my computer.

### Milestone 5 – Kubernetes

Deployed Piazza on GKE, verified persistence after Pod replacement, updated the application to version 1.1 and completed cloud cleanup.

## Kubernetes deployment (GKE)

I deployed Piazza to GKE following the Week 7 lab. I used one replica with the Recreate strategy and a 1 GiB PersistentVolumeClaim to store the SQLite database. The API was exposed through a LoadBalancer Service.

### Deployment

Run in Google Cloud Shell from the project directory:

```bash
gcloud services enable container.googleapis.com
gcloud container clusters create piazza-cluster --zone europe-west2-a --num-nodes 1 --machine-type e2-medium
gcloud container clusters get-credentials piazza-cluster --zone europe-west2-a
```

Generate the JWT secret:

```bash
JWT_SECRET=$(python3 -c "import secrets; print(secrets.token_hex(32))")
kubectl create secret generic piazza-secret --from-literal=JWT_SECRET="$JWT_SECRET"
unset JWT_SECRET
```

Apply the Kubernetes configuration files and check the deployment:

```bash
kubectl apply -f kubernetes/
kubectl rollout status deployment/piazza
kubectl get services
kubectl get pvc
```

Access the API via Swagger UI: http://EXTERNAL_IP/docs.

### Testing persistence

To test persistence, I created a post, deleted the running Pod

and checked that I could still retrieve the same post from the database after Kubernetes created a replacement.

```bash
kubectl get pods
kubectl delete pod POD_NAME
kubectl rollout status deployment/piazza
```

### Updating the application

For version 1.1, I added the version number to the health response and introduced functionality that allows users to delete their own posts.

**Docker Hub image:** `kdalid01/piazza:1.1`

**Registry digest:**

```text
sha256:d6190ad7dfa47665c66448a6f94fa642cd9acda02536ef20ad86e405fe4624a3
```

**Source commit:**

```text
fb76959891dd9062ce992554cca82ea036096b9f
```

I built and published version 1.1 on 30 November 2026. Before deploying it to Kubernetes, I tested the image in a temporary Docker container. The `/health` endpoint returned HTTP 200 OK and confirmed that version 1.1 was running.

The deployment originally used version 1.0. I built and published version 1.1 using the same Docker build and push process, with the tag `1.1`. The version 1.1 registry digest can be checked with `docker pull kdalid01/piazza:1.1` followed by `docker image inspect kdalid01/piazza:1.1 --format '{{json .RepoDigests}}'`.

I updated the deployment using:

```bash
kubectl set image deployment/piazza piazza=kdalid01/piazza:1.1
kubectl rollout status deployment/piazza
```

The database and JWT secret were retained during the update. The ConfigMap supplies `DATABASE_PATH=/data/piazza.db`, and the Kubernetes Secret supplies `JWT_SECRET`.

I checked the health response and retrieved the original post again to test whether the data survived the update.

The deployment configuration now uses version 1.1. To repeat the update test, change the image to version 1.0 before the initial deployment.

### Cleanup

Remove the Kubernetes resources and then delete the cluster using the following commands. Only delete the PVC when the stored data is no longer needed.

```bash
kubectl delete service piazza-service
kubectl delete deployment piazza
kubectl delete pvc piazza-data
kubectl delete configmap piazza-config
kubectl delete secret piazza-secret
gcloud container clusters delete piazza-cluster --zone europe-west2-a
```

Note: deleting the PVC can also delete the underlying persistent disk and stored database, depending on the volume reclaim policy.

I completed the cloud cleanup and kept both Docker Hub image versions.

## Limitations

The automated tests use temporary SQLite databases. I tested the Docker deployment separately on the GCP VM.

The persistence test checks application restarts using the same database file, but does not test recovery from database or storage failure.

Persistence through Pod replacement and the application update was tested in Milestone 5. I did not separately test Docker container replacement on the VM.

The GKE deployment uses one replica and the Recreate strategy because SQLite is file-based. This limits horizontal scaling and concurrent writes, and causes brief downtime during application updates.

The VM deployment uses HTTP for learning purposes. A production deployment would require HTTPS to protect credentials and authentication tokens.

## Development Log

The implementation steps, testing progress, problems encountered and fixes are recorded in [development-log.md](development-log.md).

The project was developed using the Advanced Cloud Computing coursework specification and the module's lab materials. I also used ChatGPT to help explain new concepts, troubleshoot errors and review my testing approach.