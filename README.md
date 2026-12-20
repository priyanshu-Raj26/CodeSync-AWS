<div align="center">

# ⚡ CodeSync

### Edit together. See changes and collaborators in real time.

<br/>

[![React](https://img.shields.io/badge/React-19.3.1-61DAFB?style=for-the-badge&logo=react&logoColor=black)](https://react.dev/)
[![Vite](https://img.shields.io/badge/Vite-8.4.0-646CFF?style=for-the-badge&logo=vite&logoColor=white)](https://vite.dev/)
[![Node.js](https://img.shields.io/badge/Node.js-24.x-339933?style=for-the-badge&logo=node.js&logoColor=white)](https://nodejs.org/)
[![Express](https://img.shields.io/badge/Express-5.3.0-000000?style=for-the-badge&logo=express&logoColor=white)](https://expressjs.com/)
[![Yjs](https://img.shields.io/badge/Yjs-13.6.33-F05A28?style=for-the-badge)](https://yjs.dev/)
[![Docker](https://img.shields.io/badge/Docker-Multi--stage-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![AWS ECS](https://img.shields.io/badge/AWS-ECS_Fargate-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com/fargate/)

**A collaborative editor built with React, Monaco, Yjs, and Socket.IO**

</div>

---

## ✨ Features

- 💻 Edit JavaScript in a Monaco editor.
- ⚡ Synchronize editor content between connected users using Yjs over Socket.IO.
- 👥 See connected users in a users list.
- 🏷️ Join by entering a username; the app reads it from and updates the `?username=` query parameter.
- 📝 Start with a shared document initialized to `// Write your code here` when it is empty.
- 💚 Check backend health at `/health`.

---

## 🛠️ Tech stack

| Frontend                                                                                                                                                   | Backend            | Real-time                                                                           | DevOps                                                                          |
| ---------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------ | ----------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| `react` `^19.3.1`, `react-dom` `^19.3.1`, `@monaco-editor/react` `^4.7.0`, `monaco-editor` `^0.50.0`, `tailwindcss` `^4.3.5`, `@tailwindcss/vite` `^4.3.5` | `express` `^5.3.0` | `yjs` `^13.6.33`, `y-monaco` `^0.1.6`, `y-socket.io` `^1.1.3`, `socket.io` `^4.8.4` | Multi-stage Docker build using `node:24-alpine`; ECR and ECS Fargate deployment |

Frontend development dependencies: `@eslint/js` `^10.0.1`, `@types/react` `^19.3.0`, `@types/react-dom` `^19.3.0`, `@vitejs/plugin-react` `^6.3.0`, `eslint` `^10.15.0`, `eslint-plugin-react-hooks` `^7.1.1`, `eslint-plugin-react-refresh` `^0.5.8`, `globals` `^17.14.0`, and `vite` `^8.4.0`.

---

## 🏗️ Architecture

In development, Vite serves the React app and proxies Socket.IO traffic to the backend on port `3000`. In the Docker image, Vite builds the frontend and the Express backend serves those static files from `Backend/public`. The backend also runs Socket.IO and `y-socket.io` to connect clients to the shared Yjs document.

```mermaid
flowchart LR
    B1[Browser: React and Monaco] -->|HTTP assets| E[Express static server]
    B1 <-->|Socket.IO and Yjs updates| S[Express and Socket.IO]
    S --> Y[Yjs shared document]
    Y <-->|updates| B2[Other connected browsers]

    subgraph Docker build
        F[Frontend builder: npm install and npm run build] -->|dist| P[Backend image: copy dist to public]
        P --> R[Express serves frontend on port 3000]
    end
```

---

## 📂 Project structure

```text
.
├── Dockerfile                  # Builds the frontend and packages it with the backend
├── .dockerignore               # Excludes dependencies, build output, environment files, and Git
├── .gitignore                  # Excludes dependencies, build output, logs, and environment files
├── Backend/
│   ├── package.json            # Backend dependencies and npm scripts
│   ├── server.js               # Express, static hosting, health endpoint, and Socket.IO setup
│   └── public/                 # Frontend build output served by Express
├── Frontend/
│   ├── package.json            # Frontend dependencies and npm scripts
│   ├── vite.config.js          # React/Tailwind plugins and development Socket.IO proxy
│   ├── index.html              # HTML entry point for the Vite app
│   └── src/
│       ├── main.jsx            # React application entry point
│       └── app/
│           ├── App.jsx         # Editor, username flow, Yjs binding, and users list
│           └── App.css         # Tailwind CSS import
└── docs/
    └── Screenshot.png          # Existing application screenshot
```

---

## ⚙️ Run locally without Docker

Use two terminals. Install and start the backend first:

```bash
cd Backend
npm install
npm start
```

Then install and start the frontend:

```bash
cd Frontend
npm install
npm run dev
```

Open the Vite URL shown in the frontend terminal and add a username, for example `?username=Priyanshu_Raj`. The Vite configuration proxies Socket.IO requests to `http://localhost:3000`.

---

## 🐳 Run with Docker

From the repository root:

```bash
docker build -t codesync .
docker run -p 3000:3000 codesync
```

Open [http://localhost:3000/?username=Priyanshu_Raj](http://localhost:3000/?username=Priyanshu_Raj).

---

## ☁️ Deploy to AWS

1. Authenticate the AWS CLI for your account. For example, use `aws login` where supported, then verify the identity:

   ```bash
   aws sts get-caller-identity
   ```

2. Create an ECR repository:

   ```bash
   aws ecr create-repository --repository-name codesync --region YOUR-REGION
   ```

3. Log Docker in to ECR:

   ```bash
   aws ecr get-login-password --region YOUR-REGION | docker login --username AWS --password-stdin YOUR-AWS-ACCOUNT-ID.dkr.ecr.YOUR-REGION.amazonaws.com
   ```

4. Build the image from the repository root:

   ```bash
   docker build -t codesync .
   ```

5. Tag and push the image:

   ```bash
   docker tag codesync:latest YOUR-AWS-ACCOUNT-ID.dkr.ecr.YOUR-REGION.amazonaws.com/codesync:latest
   docker push YOUR-AWS-ACCOUNT-ID.dkr.ecr.YOUR-REGION.amazonaws.com/codesync:latest
   ```

6. Create an ECS task definition for Fargate. Set the image to the ECR image above, the operating system to Linux, the CPU architecture to X86_64, and the container port to TCP `3000`. Provide an ECS task execution role ARN so Fargate can pull the image from ECR. For example:

   ```json
   {
     "family": "codesync",
     "networkMode": "awsvpc",
     "requiresCompatibilities": ["FARGATE"],
     "cpu": "256",
     "memory": "512",
     "executionRoleArn": "YOUR-ECS-TASK-EXECUTION-ROLE-ARN",
     "runtimePlatform": {
       "operatingSystemFamily": "LINUX",
       "cpuArchitecture": "X86_64"
     },
     "containerDefinitions": [
       {
         "name": "codesync",
         "image": "YOUR-AWS-ACCOUNT-ID.dkr.ecr.YOUR-REGION.amazonaws.com/codesync:latest",
         "portMappings": [
           {
             "containerPort": 3000,
             "protocol": "tcp"
           }
         ]
       }
     ]
   }
   ```

7. Create an ECS cluster, then create a service using the task definition and the Fargate launch type.
8. Configure the service's security group to allow inbound TCP port `3000` only from your own IP while testing.
9. Find the running task in the ECS console and use its public IP to access the app on port `3000`.

---

## 🔐 Notes on cost and security

- Stop or delete the ECS service after testing to avoid ongoing resource charges.
- Restrict inbound security-group access to your own IP; do not leave port `3000` open to everyone.
- Use HTTP only for testing. Set up HTTPS before exposing the app for regular use.
- The current app has no authentication, and Socket.IO CORS is configured to allow all origins. Do not treat the username as authentication or expose the app publicly without appropriate safeguards.
- Never commit secrets or credentials.

---

## 💡 What I learned

- How a multi-stage Docker build separates frontend compilation from the runtime image.
- How to build, tag, and push a container image to a registry.
- How ECS task definitions, clusters, and services fit together for Fargate deployments.
- How security groups control network access to a running task.

---

## 🚀 Future improvements

- Add HTTPS with a load balancer and a custom domain.
- Add authentication.
- Save documents so they persist beyond the running server process.
- Add CI/CD with GitHub Actions.

---

## 👤 Author

**Priyanshu Raj**

- GitHub: (https://github.com/priyanshu-Raj26)
- LinkedIn: (https://www.linkedin.com/in/priyanshu~raj/)

---

## 📸 Screenshots

### Live collaborative session

The screenshot shows two browser sessions editing the same document while each session's username appears in the users list.

![Live demo](docs/Screenshot.png)
