# Cloud-Native DevOps Showcase

A modern **Java 21 + Spring Boot 3.4** web application displaying a responsive dark-mode cloud-native dashboard with live JVM/container telemetry, REST API output, and Prometheus observability.

## Tech Stack
- **Java 21 LTS**
- **Spring Boot 3.4.5** (Web + Actuator)
- **Micrometer Prometheus** (`/actuator/prometheus`)
- **Docker** (`eclipse-temurin:21-jre-alpine`, non-root user)
- **Kubernetes (EKS)**, **Terraform**, **Ansible**, **Jenkins**, **SonarQube**, **Trivy**

## Endpoints
| Path | Description |
| --- | --- |
| `/` | Interactive modern DevOps dashboard |
| `/api/info` | Live JSON runtime metadata (hostname, IP, Java/Spring version, CPU, heap, uptime) |
| `/actuator/health` | Application health status |
| `/actuator/info` | Application metadata |
| `/actuator/prometheus` | Prometheus metrics scrape endpoint |

## Build & Run

```bash
cd Application
mvn clean package
java -jar target/mcapp-1.0.jar
```

Open http://localhost:8080/

## Docker Build & Run

```bash
docker build -t mcapp:1.0 -f Dockerfile .
docker run -d -p 8080:8080 mcapp:1.0
```
