# Mini-SIEM: Beginner's Guide

A lightweight Security Information and Event Management (SIEM) system built with Docker, Elasticsearch, Kibana, Logstash, and Filebeat.

## 📋 What This Project Does

This Mini-SIEM demonstrates how logs flow through a real security monitoring pipeline:

1. **Filebeat** collects log files from your system
2. **Logstash** processes and parses the logs
3. **Elasticsearch** stores and indexes the data
4. **Kibana** provides a web interface to search and visualize logs

```
Logs → Filebeat → Logstash → Elasticsearch ← Kibana (Web UI)
```

## 🚀 Quick Start (No Errors!)

### Prerequisites

- **Docker** and **Docker Compose** installed on your computer
- **Git Bash** or **WSL** (on Windows) for running bash scripts
- About 2-3 GB of disk space

### Step 1: Start All Services

Open PowerShell in your project directory and run:

```powershell
docker-compose down --volumes
docker-compose up -d
```

**What this does:**
- `down --volumes`: Removes any old containers and cleans up
- `up -d`: Starts all services (Elasticsearch, Kibana, Logstash, Filebeat) in the background

Wait 15-20 seconds for all services to start.

### Step 2: Verify All Services Are Running

```powershell
docker ps
```

You should see 4 running containers:
```
CONTAINER ID   IMAGE                                      STATUS
xxxxx          elasticsearch:8.15.0                       Up X seconds
xxxxx          kibana:8.15.0                              Up X seconds
xxxxx          logstash:8.15.0                            Up X seconds
xxxxx          mini-siem-filebeat:8.15.0                  Up X seconds
```

If any container shows "Exited", check its logs:
```powershell
docker logs <CONTAINER_ID>
```

### Step 3: Generate Test Logs

Open PowerShell and run the log generator:

```powershell
powershell -ExecutionPolicy Bypass -Command ". .\scripts\copy_sample_to_volume.ps1"
```

This creates 10 fake "failed login" logs like:
```
2025-11-16T14:23:45Z Failed login from 192.168.1.142
2025-11-16T14:23:46Z Failed login from 192.168.1.089
...
```

### Step 4: View Logs in Kibana

1. Open your browser and go to: **http://localhost:5601**

2. When Kibana loads, you may see a message about setting up an index pattern
   - If so, click the **Explore on my own** button

3. Go to **Menu → Discover** (or click the compass icon)

4. In the dropdown at the top, look for and select **logs-***
   - If you don't see it, wait 30 seconds and refresh

5. You should see your failed login attempts displayed!

### Step 5: Verify Log Pipeline (Optional)

Check if logs are flowing through each stage:

**Elasticsearch has received logs:**
```powershell
curl http://localhost:9200/_cat/indices
```
You should see an index like `logs-2025.11.16`

**Logstash is parsing logs:**
```powershell
docker logs --tail 50 logstash
```
Look for output showing your logs being processed

**Filebeat is sending logs:**
```powershell
docker logs --tail 50 filebeat
```
Should show lines like "Successfully connected to Logstash"

## 📁 Project Structure

```
MINI-SIEM/
├── docker-compose.yml          # Main configuration file
├── filebeat/
│   ├── Dockerfile              # Custom Filebeat image
│   ├── filebeat.yml            # Filebeat config (reads logs)
│   └── logs/                   # Your log files go here
├── logstash/
│   └── logstash.conf           # Pipeline config (processes logs)
├── scripts/
│   ├── gen_failed_logins.sh    # Bash version of log generator
│   └── copy_sample_to_volume.ps1 # PowerShell log generator
└── README.md                   # This file
```

## 🔧 Common Commands

### Start Everything
```powershell
docker-compose up -d
```

### Stop Everything
```powershell
docker-compose down
```

### Stop & Remove All Data
```powershell
docker-compose down --volumes
```

### View Logs
```powershell
# All services
docker-compose logs -f

# Specific service
docker logs --tail 100 -f filebeat
docker logs --tail 100 -f logstash
docker logs --tail 100 -f elasticsearch
docker logs --tail 100 -f kibana
```

### Rebuild Filebeat Image
If you modify `filebeat/filebeat.yml` or `filebeat/Dockerfile`:
```powershell
docker-compose build filebeat
docker-compose up -d filebeat
```

## 🎯 Understanding the Log Format

The log generator creates logs in this format:
```
2025-11-16T14:23:45Z Failed login from 192.168.1.142
```

Breaking it down:
- `2025-11-16T14:23:45Z` — Timestamp (ISO 8601 format)
- `Failed login from` — Event description
- `192.168.1.142` — IP address (IPv4 format)

This format is parsed by Logstash using a **Grok pattern** (a regex-like pattern language).

## 🛠️ Customizing the Pipeline

### Add More Log Files

1. Add `.log` files to the `filebeat/logs/` directory
2. Filebeat automatically detects and ships them
3. Make sure the log format matches the Grok pattern in `logstash/logstash.conf`

### Change the Grok Pattern

Edit `logstash/logstash.conf` and modify the `filter` section:

```conf
grok {
  match => { "message" => "%{YOUR_PATTERN_HERE}" }
}
```

Restart Logstash:
```powershell
docker-compose restart logstash
```

### Increase Log Volume

Edit `scripts/copy_sample_to_volume.ps1` and change:
```powershell
for ($i = 1; $i -le 10; $i++) {  # Change 10 to higher number
```

## ❌ Troubleshooting

### Kibana shows "No matching indices"

- **Wait 30 seconds** for logs to flow through the pipeline
- **Refresh Kibana** (press F5)
- **Check Elasticsearch:** `curl http://localhost:9200/_cat/indices`
- **Check Filebeat logs:** `docker logs filebeat`

### Container keeps crashing

Check the logs:
```powershell
docker logs <CONTAINER_NAME>
```

Common issues:
- **Port already in use:** Change ports in `docker-compose.yml`
- **Out of memory:** Increase Docker's memory limit in Docker Desktop settings
- **Permission errors:** Try `docker-compose down --volumes` and restart

### "Filebeat can't read config file"

This usually means a permission error. The Filebeat container is set up to bake the config into the image, which avoids Windows permission issues. If it persists:

```powershell
docker-compose build filebeat
docker-compose up -d --force-recreate filebeat
```

### "Read-only file system" error

The named volume `filebeat-logs` should be writable. If you still see this error:

```powershell
# Remove the volume and recreate
docker volume rm mini-siem_filebeat-logs
docker-compose up -d --force-recreate filebeat
```

## 📚 Learning Resources

- **Elasticsearch:** https://www.elastic.co/guide/en/elasticsearch/reference/8.15/index.html
- **Logstash:** https://www.elastic.co/guide/en/logstash/8.15/index.html
- **Filebeat:** https://www.elastic.co/guide/en/beats/filebeat/8.15/index.html
- **Kibana:** https://www.elastic.co/guide/en/kibana/8.15/index.html
- **Grok Patterns:** https://github.com/elastic/logstash/blob/main/patterns/grok-patterns

## 🎓 Next Steps

1. **Generate more realistic logs** — Modify the log generator to create different log types
2. **Add alerting** — Set up Kibana alerts to notify you of suspicious patterns
3. **Add more parsers** — Create Grok patterns for other log formats (Apache, Nginx, SSH, etc.)
4. **Use real logs** — Point Filebeat to actual application logs on your system
5. **Explore Kibana** — Create dashboards and visualizations of your security events

## 📝 Notes

- All services use **Docker named volumes** to persist data
- The `filebeat.yml` config is baked into the Filebeat image to avoid permission issues on Windows
- Elasticsearch requires at least 512 MB of available memory
- On Windows, logs are stored in a Docker named volume (not on your hard drive)

## ❓ FAQ

**Q: Can I access logs from the host machine (Windows)?**
A: The logs are in a Docker named volume. To access them:
```powershell
docker run --rm -v filebeat-logs:/data -v ${PWD}:/host busybox sh -c "cp -r /data/* /host/filebeat/logs/"
```

**Q: How do I stop just one service?**
A: Use `docker-compose stop <service_name>` or `docker stop <container_name>`

**Q: Can I run this on Mac or Linux?**
A: Yes! The only change might be the log generator script (use `.sh` instead of `.ps1`)

**Q: What version of Elasticsearch is this?**
A: Version 8.15.0 — a stable, recent version with good Docker support

---

**Happy monitoring!** 🔒

For help, check Docker and service logs, or review the configuration files in detail.
