# 🚀 Quick Start Guide - AI System Optimization

## এক নজরে সবকিছু (Everything at a Glance)

### ⚡ দ্রুত সেটআপ (Quick Setup)

```bash
# সবকিছু একসাথে সেটআপ করুন
./setup_all.sh
```

### 📋 ধাপে ধাপে সেটআপ (Step by Step)

#### 1. সিস্টেম অপ্টিমাইজেশন (System Optimization)
```bash
sudo ./system_optimize.sh
```
**কি করে:**
- RAM swappiness 10 এ সেট করে (swap কম ব্যবহার)
- CPU performance mode এ সেট করে
- SSD/NVMe এর জন্য I/O scheduler optimize করে

#### 2. AI পারফরম্যান্স টিউনিং (AI Performance Tuning)
```bash
./ai_performance_tune.sh
source ai_env_config.sh
```
**কি করে:**
- Multi-threading environment variables set করে
- GPU configuration ready করে
- Python optimization settings apply করে

#### 3. AI মডেল চালানো (Run AI Models)
```bash
# Environment load করুন
source ai_env_config.sh

# AI model run করুন
python3 run_ai_model.py \
    --model your_model.pth \
    --input input.txt \
    --output output.txt \
    --batch_size 16 \
    --max_memory 30
```

#### 4. অটোমেশন (Automation)
```bash
# নির্দিষ্ট interval এ AI task চালান
./ai_automation.sh ai_script.py input.txt output.txt 3600
```

#### 5. Docker Setup (ঐচ্ছিক)
```bash
./setup_docker_ai.sh
./run_docker_ai.sh build
```

#### 6. Cron Job (ঐচ্ছিক)
```bash
./setup_cron_ai.sh
```

---

## 📊 গুরুত্বপূর্ণ কমান্ড (Important Commands)

### System Status Check
```bash
# Swappiness check
cat /proc/sys/vm/swappiness  # Should be 10

# CPU governor check
cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor  # Should be "performance"

# Environment variables check
env | grep OMP_NUM_THREADS
```

### Resource Monitoring
```bash
# CPU and Memory usage
htop

# Or
top

# Memory details
free -h

# CPU info
lscpu
```

### Logs
```bash
# Automation logs
tail -f automation.log

# Cron logs
tail -f ~/logs/ai_cron_*.log

# Docker logs
docker logs -f ai-model-container
```

---

## 🎯 Use Cases

### Case 1: ChatGPT/LLM চালানো
```bash
# 1. Environment setup
source ai_env_config.sh

# 2. Run your LLM script
python3 your_llm_script.py --input prompt.txt
```

### Case 2: Batch Processing
```bash
# Automation script ব্যবহার করুন
./ai_automation.sh batch_process.py data/ output/ 1800
# (30 minutes interval)
```

### Case 3: Scheduled Tasks
```bash
# Cron setup করুন
./setup_cron_ai.sh
# Select option 2 (Every day at 2 AM)
```

### Case 4: Docker Environment
```bash
# Docker এ AI model run করুন
./setup_docker_ai.sh
docker-compose -f docker-compose.ai.yml up -d
```

---

## ⚙️ Configuration Files

| File | Purpose |
|------|---------|
| `ai_env_config.sh` | AI environment variables |
| `config/neuroquantum.conf` | System configuration |
| `docker-compose.ai.yml` | Docker configuration |
| `requirements-ai.txt` | Python dependencies |

---

## 🔧 Troubleshooting

### Problem: "swappiness not changing"
**Solution:**
```bash
sudo sysctl -w vm.swappiness=10
echo "vm.swappiness=10" | sudo tee -a /etc/sysctl.conf
```

### Problem: "CPU governor not changing"
**Solution:**
```bash
sudo apt install linux-cpupower
sudo cpupower frequency-set --governor performance
```

### Problem: "Docker permission denied"
**Solution:**
```bash
sudo usermod -aG docker $USER
newgrp docker
```

### Problem: "Environment variables not loading"
**Solution:**
```bash
# Manual load
source ai_env_config.sh

# Or add to ~/.bashrc
echo "source $(pwd)/ai_env_config.sh" >> ~/.bashrc
source ~/.bashrc
```

---

## 📚 Documentation

- **Complete Guide:** `SYSTEM_OPTIMIZATION_GUIDE.md`
- **README:** `README.md`

---

## ✅ Verification Checklist

- [ ] System optimization completed (`sudo ./system_optimize.sh`)
- [ ] AI performance tuning done (`./ai_performance_tune.sh`)
- [ ] Environment variables loaded (`source ai_env_config.sh`)
- [ ] Swappiness = 10 (`cat /proc/sys/vm/swappiness`)
- [ ] CPU governor = performance
- [ ] AI model test run successful
- [ ] (Optional) Docker setup completed
- [ ] (Optional) Cron jobs configured

---

**Last Updated:** $(date)
