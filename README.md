# Webmin 1.890 — Unauthenticated Remote Code Execution

## Repository

**GitHub:** https://github.com/the0x-pwn/webmin-v1.890

### Project Structure

```text
webmin-v1.890/
├── Dockerfile
└── README.md
```

## Installation & Setup

### Requirements

- Docker Engine
- Git

### 1. Clone the Repository

```bash
git clone https://github.com/the0x-pwn/webmin-v1.890.git
```

### 2. Enter the Project Directory

```bash
cd webmin-v1.890
```

### 3. Build the Docker Image

The repository contains a file named `Dockerfile`.

Build the image:

```bash
docker build -t webmin-1.890 -f Dockerfile .
```

During the build process, Docker downloads the original Webmin 1.890 Debian package.

**Downloaded package information:**

| Property | Value |
|---|---|
| Package name | `webmin_1.890_all.deb` |
| Download location | SourceForge |
| Temporary filename | `/tmp/webmin.deb` |
| Installation method | `dpkg -i` |

The Dockerfile uses the following download command:

```bash
wget -O /tmp/webmin.deb \
https://prdownloads.sourceforge.net/webadmin/webmin_1.890_all.deb
```

The downloaded package is installed using:

```bash
dpkg -i /tmp/webmin.deb
```

After installation, the temporary Debian package is removed from the image:

```bash
rm -f /tmp/webmin.deb
```

### 4. Run the Container

```bash
docker run -d \
  --name webmin \
  -p 10000:10000 \
  webmin-1.890
```

### 5. Verify the Installation

```bash
docker ps
```

Check the container logs:

```bash
docker logs webmin
```

### 6. Access Webmin

Open:

```text
https://127.0.0.1:10000
```

**Default Credentials**

| Username | Password |
|---|---|
| root | labpass |

## Change the Root Password

To change the Webmin root password after installation:

```bash
docker exec -it webmin \
  /usr/share/webmin/changepass.pl \
  /etc/webmin root NEW_PASSWORD
```

Example:

```bash
docker exec -it webmin \
  /usr/share/webmin/changepass.pl \
  /etc/webmin root StrongPassword123
```

Replace `NEW_PASSWORD` with your preferred password.

**Note:** This command changes the password, not the username. To use another username, create and configure a separate Webmin administrative account.

## Docker Commands

Stop:

```bash
docker stop webmin
```

Start:

```bash
docker start webmin
```

Restart:

```bash
docker restart webmin
```

Remove the container:

```bash
docker rm -f webmin
```

Remove the image:

```bash
docker rmi webmin-1.890
```

---

<p align="center">
  <strong>the0x-pwn | Webmin Vulnerable Lab</strong>
</p>

<p align="center">
  Educational purposes only — Never expose this vulnerable environment to public networks.
</p>
