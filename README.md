<p align="center">
  <img src="docs/images/hero-banner.jpg" alt="AWS DevSecOps CI/CD Pipeline on Amazon EKS" width="100%" />
</p>

<h1 align="center">End-to-End AWS DevSecOps CI/CD Pipeline on Amazon EKS</h1>

<p align="center">
  <a href="https://github.com/someshtarra/ansible-real-time-project">
    <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=20&duration=2800&pause=900&color=38BDF8&center=true&vCenter=true&width=760&lines=Terraform+IaC+%E2%86%92+AWS+VPC+%26+EC2+Automation;Jenkins+CI%2FCD+%2B+SonarQube+%2B+Trivy+DevSecOps;Hardened+Non-Root+Docker+%2B+Spring+Boot+3.4.5;Ansible+GitOps+Rollout+to+Amazon+EKS" alt="Dynamic Project Summary" />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/github/last-commit/someshtarra/ansible-real-time-project?style=flat-square&color=38bdf8&label=last%20commit" alt="Last Commit" />
  <img src="https://img.shields.io/github/repo-size/someshtarra/ansible-real-time-project?style=flat-square&color=818cf8&label=repo%20size" alt="Repo Size" />
  <img src="https://img.shields.io/github/stars/someshtarra/ansible-real-time-project?style=flat-square&color=34d399" alt="GitHub Stars" />
  <img src="https://img.shields.io/github/languages/top/someshtarra/ansible-real-time-project?style=flat-square&color=fbbf24" alt="Top Language" />
</p>

<p align="center">
  <a href="https://aws.amazon.com/"><img src="https://img.shields.io/badge/AWS-VPC%20%7C%20EC2%20%7C%20EKS-FF9900?logo=amazonwebservices&logoColor=white" alt="AWS" /></a>
  <a href="https://www.terraform.io/"><img src="https://img.shields.io/badge/Terraform-IaC-7B42BC?logo=terraform&logoColor=white" alt="Terraform" /></a>
  <a href="https://www.jenkins.io/"><img src="https://img.shields.io/badge/Jenkins-CI%2FCD-D24939?logo=jenkins&logoColor=white" alt="Jenkins" /></a>
  <a href="https://www.ansible.com/"><img src="https://img.shields.io/badge/Ansible-CD%20Automation-EE0000?logo=ansible&logoColor=white" alt="Ansible" /></a>
  <a href="https://www.docker.com/"><img src="https://img.shields.io/badge/Docker-Non--Root%20Alpine-2496ED?logo=docker&logoColor=white" alt="Docker" /></a>
  <a href="https://kubernetes.io/"><img src="https://img.shields.io/badge/Kubernetes-Amazon%20EKS-326CE5?logo=kubernetes&logoColor=white" alt="Kubernetes" /></a>
  <a href="https://spring.io/projects/spring-boot"><img src="https://img.shields.io/badge/Spring%20Boot-3.4.5-6DB33F?logo=springboot&logoColor=white" alt="Spring Boot" /></a>
</p>

An end-to-end, production-style **AWS DevSecOps automation project** that provisions cloud infrastructure with **Terraform**, runs a multi-stage **Jenkins CI/CD pipeline** with **SonarQube** static analysis and **Trivy** container scanning, builds a hardened non-root **Docker** image for a **Spring Boot 3.4** microservice, and performs automated GitOps-style deployments to **Amazon EKS** via **Ansible**.

> **Portfolio Focus:** Built and debugged end-to-end to demonstrate practical **2–4 years of AWS/DevOps engineering** experience across Infrastructure as Code, CI/CD orchestration, container hardening, Kubernetes delivery, and real-world incident troubleshooting.

---

## Architecture & Pipeline Flow

<p align="center">
  <img src="docs/images/architecture-diagram.png" alt="AWS DevSecOps CI/CD Pipeline Architecture Diagram" width="100%" />
</p>

<p align="center">
  <img src="docs/images/pipeline-animated.svg" alt="Animated AWS DevSecOps CI/CD Pipeline Flow" width="100%" />
</p>

<p align="center">
  <img src="docs/images/devops-pipeline-3d.jpg" alt="Isometric 3D Cloud-Native DevSecOps Pipeline Visualization" width="100%" />
</p>

```mermaid
flowchart LR
    subgraph IaC["Infrastructure Layer (Terraform)"]
        TF["Terraform (main.tf)"] --> VPC["AWS VPC 10.10.0.0/16 + Public Subnet + IGW"]
        VPC --> JEC2["Jenkins EC2 (t2.large, 30GB gp3)"]
        VPC --> AEC2["App/Jump EC2 (t2.micro, kubectl + eksctl)"]
    end

    subgraph CI["CI / DevSecOps Pipeline (Jenkins)"]
        GH["GitHub (main)"] --> CHK["1. Checkout Code"]
        CHK --> MVN["2. Maven Build & Unit Tests"]
        MVN --> SQ["3. SonarQube Code Scan"]
        SQ --> QG["4. Sonar Quality Gate"]
        QG --> DKR["5. Docker Build (Alpine JRE 21)"]
        DKR --> TRV["6. Trivy Image Scan"]
        TRV --> DH["7. Push to Docker Hub"]
        DH --> GITOPS["8. Update k8s_deployment.yaml & Push"]
    end

    subgraph CD["CD & Runtime (Ansible + EKS)"]
        GITOPS --> ANS["9. Ansible Playbook"]
        ANS --> AEC2
        AEC2 --> EKS["Amazon EKS (2 Replicas)"]
        EKS --> SVC["AWS LoadBalancer Service (:80 -> :8080)"]
    end
```

---

## Key Highlights & Engineering Decisions

- **Infrastructure as Code (Terraform):** Automates a dedicated VPC (`10.10.0.0/16`), public subnet, Internet Gateway, route table, security groups, SSH key pair, and two EC2 nodes (`jenkins_server` and `uitil_server` with `kubectl` SHA-256 verification and `eksctl`).
- **Modernized Java Application (Spring Boot 3.4.5):**
  - Upgraded from legacy Spring Boot `2.0.5` to `3.4.5` with Java 17 bytecode target (runs on Java 21 JRE container).
  - Replaces static text output with a responsive dark-mode **Cloud-Native DevOps Showcase** UI backed by a REST API (`GET /api/info`) reporting live pod hostname, container IP, Java/Spring versions, CPU cores, JVM heap utilization, and uptime.
  - Exposes scoped observability endpoints via Spring Boot Actuator + Micrometer Prometheus (`/actuator/health`, `/actuator/info`, `/actuator/prometheus`).
- **Container Security & Optimization:**
  - Lightweight `eclipse-temurin:21-jre-alpine` runtime image (no build tools in prod image).
  - Dedicated **numeric non-root UID/GID (`10001:10001`)** for Kubernetes `runAsNonRoot` compatibility.
  - Single-layer `COPY --chown=10001:10001` (avoids duplicating the JAR layer).
  - Minimal `.dockerignore` sending only `target/mcapp-1.0.jar` in the Docker build context.
  - Exec-form `ENTRYPOINT` for proper `SIGTERM` graceful shutdown.
- **Automated DevSecOps Gates:** Integrates `WebMvcTest` unit testing, SonarQube Maven plugin (`5.9.0.7382`) authenticated via Jenkins Credentials (`-Dsonar.token`), a dedicated **SonarQube Quality Gate** stage (polling `report-task.txt` API without webhooks, 5-minute timeout), and Trivy vulnerability scanning (`--severity HIGH,CRITICAL --ignore-unfixed`) before pushing to Docker Hub.
- **Idempotent Kubernetes Rollout (Ansible):** Copies the versioned manifest, validates `kubeconfig` availability before acting, and runs `kubectl apply` as `ec2-user` (`become: no`) with explicit `KUBECONFIG` targeting.

---

## Roles & Responsibilities

*Delivered end-to-end as an AWS DevOps / DevSecOps Engineer (2–4 years experience level):*

- **Infrastructure as Code (Terraform):** Designed and provisioned an isolated AWS VPC (`10.10.0.0/16`), public subnet, Internet Gateway, route table, security groups, SSH key pair, and EC2 nodes (`jenkins_server` on `t2.large` with 30 GB `gp3` storage and `uitil_server` on `t2.micro`).
- **Automated Server Bootstrapping:** Authored `remote-exec` provisioners to install Java, Jenkins, Maven, Git, Ansible, Docker, SonarQube, and Trivy on the CI server, and checksum-verified `kubectl` plus `eksctl` on the jump/app server (with `/usr/bin` symlinks for `sudo`/Ansible compatibility).
- **Application Modernization:** Upgraded a legacy Spring Boot `2.0.5` application to **Spring Boot `3.4.5`**, added a live REST telemetry endpoint (`/api/info`), a self-contained dashboard UI, `MockMvc` unit tests, and scoped Actuator + Prometheus endpoints (`/actuator/health`, `/actuator/info`, `/actuator/prometheus`).
- **CI/CD & DevSecOps Orchestration (Jenkins):** Built a **9-stage Declarative Pipeline** covering Git checkout, Maven build & tests, SonarQube SAST scanning, automated **SonarQube Quality Gate** enforcement, Docker image build, Trivy CVE scanning, Docker Hub push, GitOps manifest tag updates, and Ansible EKS deployment.
- **Container & Secret Hardening:** Replaced hardcoded tokens with Jenkins Credentials Binding (`-Dsonar.token`), removed deprecated `-Dsonar.login`, hardened the runtime image with `eclipse-temurin:21-jre-alpine`, numeric non-root UID/GID (`10001:10001`), single-layer `COPY --chown`, and a minimal `.dockerignore`, and added a root `.gitignore` protecting `.tfstate`, `.terraform/`, and build outputs.
- **Kubernetes Delivery (Ansible & EKS):** Automated deployment of a 2-replica EKS `Deployment` fronted by an AWS `LoadBalancer` Service (`:80 -> :8080`), validating `kubeconfig` and running `kubectl apply` with `become: no` so AWS CLI authentication uses `ec2-user` credentials cleanly.
- **Troubleshooting & RCA:** Diagnosed and resolved real-world provisioning, compiler, plugin, GitOps, and EKS authentication failures (documented below with Symptom → Root Cause → Resolution).
- **Technical Documentation:** Created architecture diagrams, a diagnostic cheat sheet, RCA write-ups, and a production-hardening roadmap covering IAM Roles/IRSA, S3/DynamoDB remote state, CIDR lockdown, and Kubernetes probes/resource limits.

<details>
<summary><b>Click to expand: 2-Minute Architecture & Project Walkthrough</b></summary>

> I built an end-to-end **AWS DevSecOps CI/CD pipeline** that deploys a containerized **Spring Boot 3.4.5** microservice to **Amazon EKS**. Terraform provisions the VPC (`10.10.0.0/16`), networking, security groups, Jenkins EC2 (`t2.large`, 30 GB `gp3`), and app/jump EC2 (`t2.micro` with `kubectl` and `eksctl`). On code updates, the 9-stage Jenkins pipeline compiles and unit-tests the app with Maven, runs SonarQube analysis, enforces a **Quality Gate** via the SonarQube CE task API, builds a non-root Alpine JRE 21 Docker image (UID `10001`), scans it with Trivy for fixable `HIGH`/`CRITICAL` CVEs, pushes the tagged image to Docker Hub, updates `Ansible/k8s_deployment.yaml`, and invokes Ansible to apply the manifest to a 2-replica EKS Deployment behind an AWS LoadBalancer Service. Along the way, I resolved real-world issues including Terraform SSH timeouts, an invalid security group protocol, Amazon Linux Java 21/17 Maven compiler mismatch, missing `sonar-maven-plugin` resolution, and an Ansible `become: yes` mismatch breaking `aws eks get-token`.

</details>

---

## Technology Stack

| Layer | Tools & Technologies |
| --- | --- |
| **Cloud & Networking** | AWS VPC, Public Subnet, IGW, Route Tables, Security Groups, EC2, EKS, Classic/ELB LoadBalancer |
| **IaC & Provisioning** | Terraform (`aws` provider), `remote-exec` provisioners, `kubectl`, `eksctl` |
| **CI/CD Orchestration** | Jenkins Declarative Pipeline, GitHub, Docker Hub |
| **Code Quality & Security** | SonarQube (`sonar-maven-plugin:5.9.0.7382`), Trivy, Jenkins Credentials Binding |
| **Config Management & Deploy** | Ansible (`ansible-playbook`), Kubernetes Deployments & Services |
| **Application & Runtime** | Java 17/21, Spring Boot `3.4.5`, Maven, JUnit 5 / MockMvc, Docker (`eclipse-temurin:21-jre-alpine`) |
| **Observability** | Spring Boot Actuator, Micrometer Prometheus Registry |

---

## Repository Structure

```text
.
├── Ansible/
│   ├── ansible_k8s_deploy_playbook.yml   # Copies manifest, verifies kubeconfig, deploys to EKS
│   ├── deploy_docker.yaml                # Alternative standalone Docker deployment playbook
│   └── k8s_deployment.yaml               # Kubernetes Deployment (2 replicas) & LoadBalancer Service
├── Application/
│   ├── Dockerfile                        # Non-root Alpine JRE 21 image with COPY --chown
│   ├── .dockerignore                     # Whitelists only target/mcapp-1.0.jar for fast builds
│   ├── jenkinsfile                       # 9-stage Jenkins declarative CI/CD pipeline + Quality Gate
│   ├── pom.xml                           # Spring Boot 3.4.5, Actuator, Prometheus, Sonar plugin
│   └── src/
│       ├── main/java/example/smallest/   # Application entrypoint & WelcomeController (/api/info)
│       ├── main/resources/               # application.properties & static/index.html dashboard
│       └── test/java/example/smallest/   # MockMvc unit test (WelcomeControllerTest)
└── terraform/
    ├── .terraform.lock.hcl               # Locked provider versions for reproducible plans
    └── main.tf                           # VPC, networking, security groups, Jenkins & App EC2 nodes
```

---

## Application Endpoints

The container listens on port **`8080`**, exposed externally by the EKS `LoadBalancer` Service on port **`80`**:

| Endpoint | Purpose |
| --- | --- |
| `/` | Interactive dark-mode DevOps dashboard (auto-refreshes every 5s) |
| `/api/info` | Live JSON payload with pod hostname, IP, Java/Spring versions, CPU, heap, uptime |
| `/actuator/health` | Readiness/liveness health check endpoint (`{"status":"UP"}`) |
| `/actuator/info` | Application metadata (`name`, `version`, `stack`) |
| `/actuator/prometheus` | Prometheus metrics scrape endpoint |

---

## Setup & Deployment Guide

### 1. Prerequisites
- AWS account with CLI configured locally and an SSH key pair (`~/.ssh/id_rsa` and `.pub`)
- Terraform CLI installed
- Docker Hub account & GitHub Personal Access Token (PAT)
- An Amazon EKS cluster created from the app/jump host (via `eksctl` or AWS Console)

### 2. Provision AWS Infrastructure
```bash
cd terraform
terraform init
terraform validate
terraform plan
terraform apply
```
Terraform provisions:
- **`jenkins_server` (`t2.large`, 30 GB `gp3`):** Java, Jenkins (`:8080`), Git, Maven, Ansible, Docker, SonarQube (`:9000`), and Trivy.
- **`uitil_server` (`t2.micro`):** `kubectl` (checksum-verified) and `eksctl`, symlinked into `/usr/bin` for both `ec2-user` and `sudo`/Ansible access.

### 3. Configure Jenkins & Ansible Prerequisites
On **`jenkins_server`**:
1. Install required plugins: **Pipeline**, **Git**, **Ansible**, **Credentials Binding**.
2. Under **Manage Jenkins → Tools**, add an Ansible installation named **`ansible`**.
3. Under **Manage Jenkins → Credentials**, create:
   | Credential ID | Type | Purpose |
   | --- | --- | --- |
   | `sonarqube` | Secret text | SonarQube authentication token |
   | `dockerhub` | Secret text | Docker Hub access token |
   | `github` | Secret text | GitHub PAT for pushing updated image tags |
   | `ssh` | SSH Username with private key | `ec2-user` key to connect to `appserver` |
4. Create `/etc/ansible/inventory` on Jenkins:
   ```ini
   [appserver]
   <APPSERVER_PRIVATE_IP> ansible_user=ec2-user
   ```

On **`uitil_server` (`appserver`)**:
1. Configure AWS credentials as `ec2-user` (`aws configure` or attach an IAM Role with EKS permissions).
2. Generate `kubeconfig` for your EKS cluster:
   ```bash
   aws eks update-kubeconfig --region us-east-1 --name <EKS_CLUSTER_NAME>
   ```

### 4. Run the Pipeline & Verify EKS Rollout
Trigger the Jenkins pipeline pointing to `Application/jenkinsfile`. Once complete, verify on `appserver`:
```bash
kubectl get deployments,pods,svc -o wide
```
Open `http://<LOADBALANCER_EXTERNAL_IP>` in a browser. Refreshing the page lets you observe the **Pod / Hostname** card alternating across the 2 EKS replicas behind the LoadBalancer.

### 5. Local Development & Testing
```bash
cd Application
mvn clean package
java -jar target/mcapp-1.0.jar
# Open http://localhost:8080/
```

---

## Real-World Troubleshooting & Root Cause Analysis (RCA)

Every issue below was encountered and resolved while building and running this pipeline end-to-end:

### 1. Terraform `remote-exec` Hung for 5 Minutes & Timed Out
- **Symptom:** `aws_instance.jenkins_server` stayed in `Still creating...` before failing with an SSH timeout.
- **Root Cause:** `aws_security_group.jenkins_sg` allowed ports `8080`, `9000`, and ICMP, but lacked **TCP port `22`** ingress; `aws_security_group.app_sg` also contained an invalid protocol typo (`protocol = "-a"` instead of `"-1"`), which `terraform validate` didn't catch client-side.
- **Resolution:** Added TCP `22` ingress to `jenkins_sg`, fixed `protocol = "-1"` in `app_sg`, and attached a **30 GB `gp3` `root_block_device`** to avoid slow I/O and disk exhaustion from Jenkins, Maven cache, Docker, and SonarQube.

### 2. Maven Compilation Failed: `error: release version 21 not supported`
- **Symptom:** Jenkins `Build Jar` stage failed immediately during `maven-compiler-plugin:compile`.
- **Root Cause:** On Amazon Linux 2023, `java-21-amazon-corretto` installed only the JRE (without `javac`), while `yum install maven` pulled in an older JDK (`17`) as the default compiler.
- **Resolution:** Aligned `<java.version>` in `Application/pom.xml` to **`17`** (verified locally with `mvn clean package`, producing bytecode compatible with the `eclipse-temurin:21-jre-alpine` container). For pure Java 21 builds on Amazon Linux, install `java-21-amazon-corretto-devel` and update `alternatives --config javac`.

### 3. SonarQube Stage Failed: `No plugin found for prefix 'sonar'`
- **Symptom:** `mvn sonar:sonar` failed before contacting SonarQube.
- **Root Cause:** Maven only resolves short plugin prefixes automatically for `org.apache.maven.plugins` and `org.codehaus.mojo`. SonarQube's scanner belongs to `org.sonarsource.scanner.maven` and wasn't declared in `pom.xml`.
- **Resolution:** Declared `org.sonarsource.scanner.maven:sonar-maven-plugin:5.9.0.7382` in `Application/pom.xml` and invoked it cleanly with `-Dsonar.token="${SONAR_TOKEN}"` (replacing deprecated `-Dsonar.login`).

### 4. Ansible `kubectl apply` Failed: `Unable to locate credentials (NoCredentials)`
- **Symptom:** Ansible copied `k8s_deployment.yaml` and verified `/home/ec2-user/.kube/config`, then failed on `kubectl apply` with `exec: executable aws failed with exit code 253`.
- **Root Cause:** Playbook-level `become: yes` executed `kubectl` as **`root`**. When `kubectl` invoked `aws eks get-token`, the AWS CLI looked in `/root/.aws/credentials` (missing) instead of `/home/ec2-user/.aws/credentials`.
- **Resolution:** Added **`become: no`** to the `Apply Kubernetes deployment` task in `Ansible/ansible_k8s_deploy_playbook.yml` while keeping `KUBECONFIG: /home/ec2-user/.kube/config`.

### 5. `kubectl` / `eksctl` Not Found Under `sudo` / Ansible `become`
- **Symptom:** Commands worked interactively as `ec2-user`, but failed under non-interactive `sudo` automation.
- **Root Cause:** Amazon Linux's default `sudoers` `secure_path` omits `/usr/local/bin`.
- **Resolution:** Symlinked `/usr/local/bin/kubectl` and `/usr/local/bin/eksctl` into `/usr/bin/` during Terraform provisioning.

### 6. GitOps Manifest Divergence & Unintended Artifact Commits
- **Symptom:** Jenkins pushed `image: devopshubg333/k8s:6` instead of `someshtarra/k8s:*` and accidentally committed `Application/.sonar/spring-context-model.json`.
- **Root Cause:** The `sed` replacement pattern matched only `k8s:.*` (preserving the old repository namespace), and `git add .` staged generated scan artifacts.
- **Resolution:** Corrected the base image namespace in `Ansible/k8s_deployment.yaml` to `someshtarra/k8s`. *(Recommended follow-up: stage only `Ansible/k8s_deployment.yaml`, add `.sonar/` to `.gitignore`, and append `[skip ci]` to prevent webhook loops.)*

---

## Diagnostic Cheat Sheet

```bash
# Check Java / Maven version used by Jenkins
java -version && javac -version && mvn -version

# Inspect Jenkins & SonarQube service health
sudo systemctl status jenkins docker
sudo docker ps -a && sudo docker logs --tail 50 sonarct

# Test Ansible connectivity & playbook syntax before running Jenkins
ansible-playbook --syntax-check -i /etc/ansible/inventory Ansible/ansible_k8s_deploy_playbook.yml
ansible appserver -i /etc/ansible/inventory -m ping

# Verify AWS identity, kubeconfig, and EKS rollout on appserver
aws sts get-caller-identity
kubectl config current-context
kubectl get pods,svc,events --sort-by='.lastTimestamp'
kubectl describe deployment mc-app
kubectl logs -l app=mc-app --tail=50
```

---

## Security & Production Hardening Roadmap

As a next step to take this setup from lab/demo to enterprise production standards:
- **Secrets & IAM:** Rotate any tokens ever used in scripts/logs; use **AWS IAM Roles for EC2** / **IRSA** (IAM Roles for Service Accounts) instead of static AWS keys on `appserver`, and keep all CI secrets in Jenkins Credentials or AWS Secrets Manager.
- **Network Security:** Replace `0.0.0.0/0` rules on ports `22`, `8080`, and `9000` with corporate VPN/bastion CIDRs; place Jenkins/SonarQube behind an ALB with HTTPS and move worker nodes to private subnets.
- **Terraform State:** Migrate local state to an encrypted **S3 backend with DynamoDB state locking** and add `required_providers` / variable validation.
- **Jenkins & Supply Chain:** Pin Trivy and SonarQube versions (avoid `v0.18.3` / unpinned `latest`), avoid `chmod 666 /var/run/docker.sock` (restart Jenkins after `usermod -aG docker jenkins`), replace `git add .` with `git add Ansible/k8s_deployment.yaml`, add `[skip ci]`, and add a `post` block for `docker logout` and image cleanup.
- **Kubernetes Resilience:** Add `livenessProbe` / `readinessProbe` pointing to `/actuator/health`, CPU/memory `requests` and `limits`, and `securityContext.runAsNonRoot: true` (already supported by UID `10001` in the `Dockerfile`).
