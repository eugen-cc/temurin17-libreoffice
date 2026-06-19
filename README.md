# Eclipse Temurin 17 JRE with LibreOffice Headless (UBI 10 Minimal)

A minimal, secure, and production-ready base image containing **Eclipse Temurin 17 JRE** and **LibreOffice** (headless), built on top of **Red Hat Universal Base Image (UBI) 10 Minimal**.

This image is designed specifically to serve as a base image for Java/Spring Boot applications that interact with LibreOffice (e.g., to perform document conversions, PDF generation, or spreadsheet processing).

---

## How to Use as a Base Image

You can configure your Spring Boot application's `Dockerfile` to use this image as its parent:

```dockerfile
FROM stplf/temurin17-libreoffice:latest

# Copy your packaged Spring Boot JAR application
COPY target/my-springboot-app.jar /app/app.jar

# Set the execution context
WORKDIR /app
EXPOSE 8080

# Run the Spring Boot application
ENTRYPOINT ["java", "-jar", "app.jar"]
```

---

## Path Reference

When executing commands from your Java application (e.g., using `ProcessBuilder` to invoke LibreOffice), the environment is configured with:

- **Java Runtime (`java`)**: Available in system `PATH`
- **LibreOffice (`libreoffice` / `soffice`)**: Symlinked to `/usr/bin/libreoffice` (points to `/opt/libreoffice*/program/soffice`)

---

## Building the Image

A script [`build.sh`](file:///Users/eugen/libre/build.sh) is provided to simplify building and publishing the Docker image. It uses `docker buildx` under the hood.

### Building Locally

To build and load a single-architecture (`linux/amd64`) image locally into your Docker daemon:

```bash
./build.sh
```

### Building and Pushing Multi-Arch Images

To build and push multi-architecture images (`linux/amd64` and `linux/arm64`) to Docker Hub:

```bash
./build.sh --push
```

### Available Options

You can customize the build using command-line arguments:

```bash
./build.sh [options]

Options:
  -v, --version <ver>  Set LibreOffice version to build (default: 26.2.4)
  -t, --tag <tag>      Set the Docker image tag (default: 1.0.0)
  -a, --author <name>  Set the image author metadata (default: Eugen Gross <info@stplf.de>)
  -p, --push           Push the built images to Docker Hub
  -h, --help           Show this help message
```

---

## Java Invocation Example

You can invoke LibreOffice headless conversion from your Java/Spring Boot code using `ProcessBuilder`:

```java
import java.io.File;
import java.io.IOException;
import java.util.List;

public class DocumentConverter {

    public void convertToPdf(File inputFile, File outputDir) throws IOException, InterruptedException {
        List<String> command = List.of(
            "libreoffice",
            "--headless",
            "--convert-to", "pdf",
            "--outdir", outputDir.getAbsolutePath(),
            inputFile.getAbsolutePath()
        );

        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        Process process = pb.start();

        // Consume process output stream to prevent blocking
        try (var is = process.getInputStream()) {
            is.transferTo(System.out);
        }

        int exitCode = process.waitFor();
        if (exitCode != 0) {
            throw new RuntimeException("LibreOffice exited with code: " + exitCode);
        }
    }
}
```

---


## Licensing

The code in this repository (the `Dockerfile`, build scripts, and configuration) is licensed under the [MIT License](LICENSE).

### Component Licensing

This image bundles several open-source components with their respective licenses:
- **Base OS (UBI)**: Red Hat UBI EULA
- **Java Runtime (Temurin)**: GPL-2.0 with Classpath Exception
- **LibreOffice**: Mozilla Public License v2.0 (MPL-2.0)
