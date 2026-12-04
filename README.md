  # Webmin 1.890 — Unauthenticated Remote Code Execution (RCE)

<p align="center">
  <img src="images/webmin-lab.png" alt="Webmin 1.890 Vulnerable Lab" width="850">
</p>

<p align="center">
  <strong>Intentionally Vulnerable Webmin Environment</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Webmin-1.890-red?style=for-the-badge">
  <img src="https://img.shields.io/badge/CVE-2019--15107-critical?style=for-the-badge">
  <img src="https://img.shields.io/badge/Vulnerability-RCE-darkred?style=for-the-badge">
  <img src="https://img.shields.io/badge/Docker-Lab-blue?style=for-the-badge&logo=docker">
</p>

<p align="center">
  <strong>Educational Cybersecurity Lab | Linux | Docker | Web Exploitation</strong>
</p>

---

## Overview

This repository provides a deliberately vulnerable environment running **Webmin 1.890**, designed for cybersecurity research, vulnerability analysis, and practical exploitation training.

The environment reproduces **CVE-2019-15107**, a critical unauthenticated Remote Code Execution (RCE) vulnerability affecting Webmin.

The vulnerability allows a remote attacker to execute arbitrary operating system commands without valid authentication, potentially gaining root-level access to the target system.

The lab is containerized using Docker to make deployment, testing, and cleanup easier.

> **Disclaimer:** This environment is intentionally vulnerable. It is designed exclusively for authorized security testing and educational purposes. Never expose this container to public networks or production environments.

## Vulnerability Information

| Attribute | Details |
|---|---|
| Software | Webmin |
| Version | 1.890 |
| CVE | CVE-2019-15107 |
| Vulnerability Type | OS Command Injection |
| Impact | Remote Code Execution |
| Authentication | Not required |
| Privileges | Root |
| Affected Endpoint | `/password_change.cgi` |
| Default Port | `10000` |
| Severity | Critical |
| CVSS | 9.8 |

## How Does the Vulnerability Work?

### 1. Root Cause

CVE-2019-15107 originated from a malicious modification to the Webmin source code distributed through SourceForge.

The compromised code introduced an unsafe command execution mechanism into the password-changing functionality.

The affected endpoint is:

`/password_change.cgi`

The vulnerable implementation improperly handled user-controlled input and passed it into a shell command.

In Webmin 1.890, the vulnerable parameter was `expired`.

This allowed specially crafted HTTP requests to reach the vulnerable command execution logic without requiring an authenticated session.

### 2. Why Does It Result in RCE?

The vulnerability is a form of OS Command Injection.

The underlying problem is that user-controlled input was incorporated into a command executed by the server without appropriate validation and neutralization.

The exploitation chain can be summarized as follows:

1. An attacker sends an HTTP POST request to `/password_change.cgi`.
2. The vulnerable CGI script processes the supplied parameters.
3. The maliciously modified code passes attacker-controlled input into a shell execution context.
4. Shell metacharacters can alter the intended command execution.
5. The operating system executes the injected command under the privileges of the Webmin service.

Because Webmin normally runs with root privileges, successful exploitation can result in root-level command execution.

### 3. Why Is Webmin 1.890 Particularly Vulnerable?

According to the official Webmin security advisory:

- Version 1.890 was affected in its default installation.
- Versions 1.900 through 1.920 contained a related backdoor.
- Those later versions required the expired-password functionality to be enabled.
- The issue was addressed in Webmin 1.930.

The malicious modification was associated with a compromise of the Webmin development build server.

This makes the vulnerability an important example of a software supply-chain compromise.

## Affected HTTP Request

The following request was captured while interacting with the vulnerable endpoint.

**Endpoint:**

`POST /password_change.cgi`

**HTTP Request:**

```http
POST /password_change.cgi HTTP/1.1
Host: 127.0.0.1:10000
User-Agent: Mozilla/5.0 (X11; Linux x86_64; rv:161.0) Gecko/20100101 Firefox/161.0
Accept: text/plain, */*; q=0.01
Accept-Language: en-US,en;q=0.9
Accept-Encoding: gzip, deflate, br, zstd
X-Requested-With: XMLHttpRequest
Content-Type: multipart/form-data; boundary=----geckoformboundaryc0c4fb3dfbc41103823fe570b0daf6bd
Origin: https://127.0.0.1:10000
Connection: keep-alive
Referer: https://127.0.0.1:10000/sysinfo.cgi?xnavigation=1
Cookie: redirect=1; testing=1; sid=<SESSION_ID>
Sec-Fetch-Dest: empty
Sec-Fetch-Mode: cors
Sec-Fetch-Site: same-origin
Priority: u=0

expired=id
```

**Important technical note:**

This is the captured request containing the `expired` parameter. The value `id` alone is not an injected shell command and does not establish successful RCE.

The vulnerable behavior depends on how the compromised CGI code processes attacker-controlled input. A complete exploitation demonstration must separately establish command execution, for example through controlled evidence from the lab.

Session identifiers are intentionally represented by placeholders because they are temporary and environment-specific.

## Installation & Setup

### Requirements

Make sure the following tools are installed:

- Docker Engine
- Docker CLI
- Git (optional, for cloning the repository)

### 1. Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPOSITORY.git
```

Navigate into the project directory:

```bash
cd YOUR_REPOSITORY
```

### 2. Build the Docker Image

Build the image using the provided Dockerfile:

```bash
docker build -t webmin-1.890 .
```

Docker will download the required base image, install the dependencies, and configure Webmin 1.890.

### 3. Run the Container

Start the vulnerable environment:

```bash
docker run -d \
  --name webmin \
  -p 10000:10000 \
  webmin-1.890
```

### 4. Verify the Container

Check whether the container is running:

```bash
docker ps
```

View container logs:

```bash
docker logs webmin
```

### 5. Access Webmin

Open the following URL in your browser:

```text
https://127.0.0.1:10000
```

Default credentials:

| Username | Password |
|---|---|
| root | labpass |

Your browser may display a certificate warning because the lab uses a local Webmin HTTPS service.

## Managing Credentials

### Change the Root Password

You can change the Webmin root password directly from inside the running container.

Execute:

```bash
docker exec -it webmin \
  /usr/share/webmin/changepass.pl \
  /etc/webmin root NEW_PASSWORD
```

Replace `NEW_PASSWORD` with your desired password.

Example:

```bash
docker exec -it webmin \
  /usr/share/webmin/changepass.pl \
  /etc/webmin root StrongPassword123
```

This changes the Webmin password for the `root` account.

### Change the Username

The `changepass.pl` utility changes passwords; it does not rename usernames.

To use a different administrative username:

1. Create a separate Linux account inside the container.
2. Configure that account as a Webmin user.
3. Grant it the required Webmin module permissions.
4. Verify that the new account can log in before removing or disabling the old account.

For an isolated lab, the simplest approach is to manage Webmin users through its user-access configuration.

## Docker Management

Stop the container:

```bash
docker stop webmin
```

Start it again:

```bash
docker start webmin
```

Restart the container:

```bash
docker restart webmin
```

Remove the container:

```bash
docker rm -f webmin
```

Remove the Docker image:

```bash
docker rmi webmin-1.890
```

## Learning Objectives

This lab is useful for understanding:

- HTTP request analysis and parameter manipulation.
- OS Command Injection vulnerabilities.
- Unauthenticated Remote Code Execution.
- CGI application security.
- Linux root privileges and service execution contexts.
- Software supply-chain attacks.
- Vulnerability reproduction using Docker.
- Security testing with tools such as Burp Suite and Caido.

## Mitigation & Security Recommendations

To protect real Webmin installations:

1. Upgrade vulnerable installations to Webmin 1.930 or later.
2. Use trusted installation sources.
3. Restrict access to the Webmin management interface.
4. Avoid exposing port 10000 directly to the Internet.
5. Monitor requests to `password_change.cgi`.
6. Review unexpected commands executed by Webmin processes.

## References

- [Official Webmin Security Advisory](https://webmin.com/security/)
- [CVE-2019-15107 — Debian Security Tracker](https://security-tracker.debian.org/tracker/CVE-2019-15107)
- [Qualys — Webmin Remote Code Execution Vulnerability](https://threatprotect.qualys.com/2019/08/20/webmin-remote-code-execution-vulnerability/)
- [Nuclei Detection Template — CVE-2019-15107](https://github.com/projectdiscovery/nuclei-templates/blob/main/http/cves/2019/CVE-2019-15107.yaml)

---

<p align="center">
  <strong>Built for Learning. Designed for Research.</strong>
</p>

<p align="center">
  <sub>Use responsibly. Only test systems you own or have explicit authorization to assess.</sub>
</p>
