# OpsDesk – IT Incident Management Platform

## 1. Project Overview

OpsDesk is a container-based IT Incident Management Platform designed to help an organization's IT support team record, manage, and track technical problems reported by employees.

In a company, employees regularly face technical problems such as:

- Laptop or desktop not working.
- Internet or network connection problems.
- Applications not opening.
- Server or website downtime.
- Login and account access problems.
- Software installation issues.

Without a proper system, IT teams may receive these complaints through emails, phone calls, or messages. Tracking every complaint and knowing its current status becomes difficult.

OpsDesk provides one central application where employees can report their IT problems and the IT support team can track and manage them.

The main purpose of this project is to build and deploy a working application using containers while learning how real applications are packaged, connected, secured, and operated.

---

## 2. Main Project Goals

The project has two main goals.

### Application Goal

Build a working incident management application that allows users to:

1. Create an IT incident.
2. View all reported incidents.
3. Check incident details.
4. View incident priority.
5. Track incident status.
6. See when an incident has been processed.

### DevOps Learning Goal

Build and deploy the application using Podman and Containerfiles.

The project will help us understand:

- How to write Containerfiles independently.
- How to build container images.
- How to run multiple containers.
- How containers communicate with each other.
- How to connect frontend and backend services.
- How to connect an application to a database.
- How to use Redis for background tasks.
- How to store data permanently.
- How to manage application settings.
- How to run containers securely.
- How to check container health and logs.
- How to troubleshoot application and container failures.
- How to reduce container image size.
- How to document and maintain a DevOps project.

---

## 3. Project Architecture – Five Tiers

OpsDesk will contain five main tiers.

Each tier has a separate responsibility.

### Tier 1 – Frontend (NGINX)

**Technology:** HTML, CSS, JavaScript and NGINX.

The frontend is the part of the application that employees see and use.

Responsibilities:

- Display the incident management dashboard.
- Provide a form to report new incidents.
- Display the list of reported incidents.
- Show incident priority and status.
- Communicate with the backend API.
- Forward API requests to the backend using NGINX.

The frontend will run inside an NGINX container.

### Tier 2 – Backend API (Python FastAPI)

**Technology:** Python and FastAPI.

The backend handles the application's main operations.

Responsibilities:

- Receive requests from the frontend.
- Validate incident information.
- Create new incidents.
- Retrieve incident records.
- Update incident status.
- Communicate with PostgreSQL.
- Send background processing jobs to Redis.
- Provide application health information.

The backend will run inside its own container.

### Tier 3 – Background Worker

**Technology:** Python.

Some tasks do not need to be completed during the employee's original request.

The background worker will handle these tasks separately.

Responsibilities:

- Receive background jobs from Redis.
- Process incident-related tasks.
- Update processing information.
- Update incident status in PostgreSQL.
- Handle failed jobs safely.

For example, after an employee creates an incident, the backend can place a processing job in Redis. The worker will receive that job and process it separately.

The worker will run inside its own container.

### Tier 4 – Redis

**Technology:** Redis.

Redis will be used as a temporary job queue and cache.

Responsibilities:

- Receive background jobs from the backend.
- Store jobs until the worker processes them.
- Allow the worker to retrieve pending jobs.
- Support communication between the backend and worker.

Redis will run inside its own container.

Redis is not the main database for incident records. PostgreSQL will store the permanent application data.

### Tier 5 – PostgreSQL Database

**Technology:** PostgreSQL.

PostgreSQL will store the application's permanent data.

Responsibilities:

- Store incident records.
- Store incident descriptions.
- Store incident priorities.
- Store incident categories.
- Store incident status.
- Store processing results and timestamps.

The database will run inside its own container.

A persistent volume will be used so that application data is not lost when the database container is removed and recreated.

---

## 4. How All Five Tiers Work Together

The following example explains the complete application workflow.

### Example: An employee reports a network problem.

**Step 1 – Employee**

The employee opens the OpsDesk website and submits an incident:

- Title: Office Network Not Working
- Category: Network
- Priority: High
- Description: Unable to connect to the office network.

**Step 2 – Frontend**

The frontend sends the incident information to the backend API.

**Step 3 – Backend API**

The API checks the submitted information.

If the information is valid:

- It saves the incident in PostgreSQL.
- It creates a background processing job.
- It sends the job to Redis.

**Step 4 – Redis**

Redis holds the job until the background worker retrieves it.

**Step 5 – Background Worker**

The worker retrieves the job from Redis and performs the assigned processing task.

It then updates the processing result in PostgreSQL.

**Step 6 – Database**

PostgreSQL stores the incident and its updated information.

**Step 7 – Frontend**

The employee can refresh the dashboard and see the latest incident information.

This completes the main application workflow.

---

## 5. Application Communication

Every tier must communicate with the correct service.

| Source | Destination | Purpose | Internal Port |
|---|---|---|---|
| Employee browser | NGINX | Open the website | 80 |
| NGINX | FastAPI | Forward API requests | 8000 |
| FastAPI | PostgreSQL | Save and retrieve incidents | 5432 |
| FastAPI | Redis | Send background jobs | 6379 |
| Worker | Redis | Receive background jobs | 6379 |
| Worker | PostgreSQL | Update processing results | 5432 |

### Important Networking Rules

All five containers will connect to a custom Podman network named:

`opsdesk-network`

The containers will communicate using their service or container names.

For example:

- Backend connects to PostgreSQL using its database service name.
- Backend connects to Redis using its Redis service name.
- Worker connects to Redis and PostgreSQL using their service names.
- NGINX connects to the backend using its service name.

The application will not use `localhost` to communicate with other containers.

Inside a container, `localhost` refers to that same container.

Only the NGINX web port will be published to the host for normal browser access.

PostgreSQL and Redis will remain available through the internal application network rather than being directly exposed to the host.

---

## 6. Planned Project Directory Structure

The final project will follow this structure:

```text
opsdesk-platform/
│
├── frontend/
│   ├── Containerfile
│   ├── nginx.conf
│   ├── .containerignore
│   └── src/
│       ├── index.html
│       ├── style.css
│       └── script.js
│
├── api/
│   ├── Containerfile
│   ├── requirements.txt
│   ├── .containerignore
│   └── app/
│       ├── main.py
│       ├── database.py
│       ├── models.py
│       ├── schemas.py
│       └── routes/
│
├── worker/
│   ├── Containerfile
│   ├── requirements.txt
│   ├── .containerignore
│   └── app/
│       └── worker.py
│
├── database/
│   └── init/
│
├── redis/
│   └── redis.conf
│
├── deployment/
│   ├── configuration/
│   └── secrets/
│
├── README.md
└── .gitignore
```

The exact files may change as the application develops.

Each application component will have its own Containerfile where required.

PostgreSQL and Redis will initially use official images. We will configure them without creating unnecessary custom images.

---

## 7. Containerfile Requirements

Writing and understanding Containerfiles is one of the most important parts of this project.

We will independently write the Containerfiles for the frontend, API, and worker.

The Containerfiles should demonstrate:

- Appropriate base image selection.
- Correct working directory.
- Required package installation.
- Copying application files.
- Environment variable configuration.
- Build-time arguments where required.
- Correct application startup command.
- Appropriate exposed ports.
- Non-root user where supported.
- Healthcheck configuration.
- Multi-stage builds where useful.
- Image size reduction.
- Proper file permissions.

The goal is not just to make the image build successfully. The goal is to understand every instruction and why it is required.

---

## 8. Storage and Data Management

The application will use persistent storage for PostgreSQL.

This is important because container filesystems are not a reliable place for permanent database records.

We will:

1. Create a named Podman volume.
2. Attach it to the PostgreSQL data directory.
3. Create an incident.
4. Remove and recreate the database container.
5. Verify that the incident still exists.

Redis will be used for temporary jobs and cache data. Its persistence settings will be selected according to the needs of the project.

---

## 9. Security Requirements

Security will be included during the build and deployment process.

We will implement:

- Non-root users for application containers where practical.
- No hardcoded passwords in Containerfiles.
- No secrets committed to GitHub.
- Environment variables for normal application settings.
- Separate secret files for sensitive values.
- Restricted access to PostgreSQL and Redis.
- Only necessary ports exposed.
- Appropriate file permissions.
- Small and trusted base images.
- Regular container and image inspection.

This project is a learning environment, so production security controls such as a dedicated secrets manager, TLS certificate management, and centralized identity management are outside the initial implementation.

---

## 10. Health Checks and Troubleshooting

Every application component should have a way to verify whether it is working.

We will test:

- Whether the NGINX server is responding.
- Whether the backend API is available.
- Whether PostgreSQL accepts database connections.
- Whether Redis responds to health checks.
- Whether the worker can receive and process jobs.
- Whether the frontend can reach the backend.
- Whether the application continues working after container restarts.

We will also practise:

- Reading container logs.
- Inspecting containers.
- Inspecting images.
- Checking network connections.
- Checking port mappings.
- Checking volume mounts.
- Troubleshooting failed builds.
- Troubleshooting unhealthy containers.
- Troubleshooting application connection errors.

---

## 11. Project Development and Deployment Phases

The project will be completed in the following order.

### Phase 1 – Environment Preparation

- Start a fresh Killercoda Podman lab.
- Verify Podman installation.
- Create the project directory.
- Create the custom application network when needed.
- Prepare the project repository.

### Phase 2 – Frontend Development

- Prepare the frontend source files.
- Write the NGINX configuration.
- Write the frontend Containerfile independently.
- Build the frontend image.
- Run the NGINX container.
- Verify the website using curl.
- Later connect NGINX to the backend API.

### Phase 3 – Backend Development

- Prepare the FastAPI application.
- Define incident APIs.
- Add input validation.
- Configure PostgreSQL connection settings.
- Configure Redis connection settings.
- Write the backend Containerfile.
- Build and test the API container.

### Phase 4 – Background Worker

- Prepare the Python worker application.
- Configure Redis job consumption.
- Configure PostgreSQL updates.
- Write the worker Containerfile.
- Build and test the worker.

### Phase 5 – Redis Deployment

- Configure Redis.
- Run the Redis container.
- Connect it to the application network.
- Test communication from the backend and worker.

### Phase 6 – PostgreSQL Deployment

- Configure PostgreSQL.
- Create the database and application user.
- Configure credentials securely.
- Create a persistent volume.
- Run the database container.
- Test database connectivity.

### Phase 7 – Complete Application Integration

- Connect NGINX to FastAPI.
- Connect FastAPI to PostgreSQL.
- Connect FastAPI to Redis.
- Connect the worker to Redis.
- Connect the worker to PostgreSQL.
- Verify the complete incident processing workflow.

### Phase 8 – Security and Optimization

- Review user permissions.
- Improve image size.
- Use multi-stage builds where useful.
- Review image layers and build cache.
- Add health checks.
- Review environment variables and secrets.
- Check unnecessary exposed ports.

### Phase 9 – Final Testing

- Create multiple incidents.
- Test different priorities.
- Test incident status updates.
- Verify background processing.
- Restart containers.
- Verify persistent database records.
- Test failure and recovery scenarios.

### Phase 10 – Documentation and GitHub

- Maintain README files.
- Document Containerfile instructions.
- Document deployment commands.
- Document network and storage configuration.
- Add troubleshooting examples.
- Commit and push the completed project to GitHub.

---

## 12. What Is Included in This Project?

The initial version will include:

- A working incident management dashboard.
- Incident creation and listing.
- Incident details and status.
- Priority and category selection.
- FastAPI backend.
- Background processing through Redis.
- PostgreSQL storage.
- Five separate application tiers.
- Container image building using Podman.
- Custom container networking.
- Persistent database storage.
- Health checks.
- Container security improvements.
- Troubleshooting and documentation.

## 13. What Is Not Included in the Initial Version?

To keep the project focused, the following features will not be part of the first version:

- Full employee registration and login system.
- Role-based access control.
- Email and SMS notifications.
- File attachments.
- Integration with external ticketing systems.
- AI-based incident classification.
- Automatic server repair.
- Kubernetes deployment.
- High availability across multiple servers.
- Production-scale load balancing.
- Full enterprise monitoring infrastructure.

These can be considered future improvements.

The initial deployment will run on a single Killercoda lab environment. It will demonstrate practical container deployment and communication, but it will not be described as a highly available production system.

---

## 14. Final Project Success Criteria

The project will be considered complete when:

1. All five tiers are running in their own containers.
2. The employee can open the OpsDesk website.
3. The frontend can communicate with the backend.
4. The backend can save incident records in PostgreSQL.
5. The backend can send jobs to Redis.
6. The worker can retrieve and process jobs.
7. The worker can update PostgreSQL records.
8. The employee can see updated incident information.
9. PostgreSQL data survives container recreation.
10. Health checks and logs help identify failures.
11. The application can be rebuilt and deployed using documented commands.
12. All important project files are committed to GitHub.

---

## 15. Learning Rules and Working Method

This project is designed as a practical DevOps engineering exercise.

The learner will write the Containerfiles and execute the deployment commands independently.

For every tier:

1. Understand the purpose of the component.
2. Understand its required files.
3. Understand its connections to other components.
4. Receive requirements and hints.
5. Write the Containerfile independently.
6. Build the image.
7. Run the container.
8. Verify its behavior.
9. Troubleshoot errors.
10. Document the completed work.

Solutions will not be given immediately during practical assessments. Hints and explanations will be provided so the learner can solve the task independently.

No tier will be marked complete until its expected behavior has been tested.

---

## 16. Final Outcome

At the end of this project, OpsDesk will be a working five-tier incident management application packaged and deployed using Podman.

The completed repository will demonstrate practical knowledge of Containerfiles, image building, container networking, persistent storage, application deployment, security, troubleshooting, and documentation.

The most important goal is to understand how all components work together, not simply to run five containers.

**Project Name:** OpsDesk – IT Incident Management Platform

**Primary Focus:** Containerfile Engineering and DevOps

**Container Runtime:** Podman

**Deployment Environment:** Killercoda Linux Lab

**Project Type:** Practical, multi-container application deployment

