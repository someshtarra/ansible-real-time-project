package example.smallest.controllers;

import org.springframework.boot.SpringBootVersion;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.lang.management.ManagementFactory;
import java.net.InetAddress;
import java.net.UnknownHostException;
import java.time.Instant;
import java.util.List;

@RestController
@RequestMapping("/api")
public class WelcomeController {

    public record RuntimeInfo(
            String appName,
            String status,
            String hostname,
            String ipAddress,
            String javaVersion,
            String javaVendor,
            String springBootVersion,
            String osName,
            String osArch,
            int cpuCores,
            long heapUsedMb,
            long heapMaxMb,
            long uptimeSeconds,
            String timestamp,
            List<String> techStack
    ) {}

    @GetMapping("/info")
    public RuntimeInfo getRuntimeInfo() {
        String hostname = "unknown";
        String ipAddress = "unknown";
        try {
            InetAddress localHost = InetAddress.getLocalHost();
            hostname = localHost.getHostName();
            ipAddress = localHost.getHostAddress();
        } catch (UnknownHostException ignored) {
            // Fall back to default values when DNS resolution is unavailable
        }

        Runtime runtime = Runtime.getRuntime();
        long bytesPerMb = 1024L * 1024L;
        long heapUsedMb = (runtime.totalMemory() - runtime.freeMemory()) / bytesPerMb;
        long heapMaxMb = runtime.maxMemory() / bytesPerMb;
        long uptimeSeconds = ManagementFactory.getRuntimeMXBean().getUptime() / 1000L;

        return new RuntimeInfo(
                "Cloud-Native DevOps Showcase",
                "UP",
                hostname,
                ipAddress,
                System.getProperty("java.version"),
                System.getProperty("java.vendor"),
                SpringBootVersion.getVersion(),
                System.getProperty("os.name"),
                System.getProperty("os.arch"),
                runtime.availableProcessors(),
                heapUsedMb,
                heapMaxMb,
                uptimeSeconds,
                Instant.now().toString(),
                List.of(
                        "Java 21 LTS",
                        "Spring Boot 3.4",
                        "Docker",
                        "Kubernetes (EKS)",
                        "Terraform",
                        "Ansible",
                        "Jenkins",
                        "SonarQube",
                        "Trivy",
                        "Prometheus"
                )
        );
    }
}
