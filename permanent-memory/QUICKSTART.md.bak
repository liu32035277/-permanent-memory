# Permanent Memory Skill - 快速参考

## 🎯 一句话描述
自动管理AI助手记忆的分层归档系统，确保重要信息永久保存。

---

## 🚀 5分钟上手

### 1. 安装
```bash
cd ~/.openclaw/workspace/skills/permanent-memory
./install.sh
```

### 2. 查看状态
```bash
./scripts/memory-master.sh status
```

### 3. 搜索记忆
```bash
./scripts/memory-search.sh "关键词"
```

### 4. 设置自动任务
```bash
./scripts/setup-memory-cron.sh
./scripts/setup-git.sh
```

---

## 📂 文件组织规则

```
重要信息（API密钥、核心身份）
  └── CRITICAL/*.md

日常对话
  └── memory/current/YYYY-MM-DD.md
    ↓（每月自动归档）
  └── memory/recent/YYYY-MM/
    ↓（每季度自动压缩）
  └── memory/archive/YYYY-QN.zip

年度总结
  └── memory/yearly/YYYY-summary.md
```

---

## 🔧 常用命令速查

| 任务 | 命令 |
|-----|------|
| 查看状态 | `./scripts/memory-master.sh status` |
| 搜索记忆 | `./scripts/memory-search.sh "关键词"` |
| 月度归档 | `./scripts/archive-monthly.sh` |
| 生成总结 | `./scripts/generate-ai-summary.sh` |
| 完整备份 | `./scripts/backup-all.sh` |
| 性能监控 | `./scripts/memory-monitor.sh` |
| 一键维护 | `./scripts/memory-master.sh all` |

---

## 🎓 何时写入什么位置

| 内容类型 | 写入位置 | 示例 |
|---------|---------|------|
| API密钥、密码 | CRITICAL/ | `OPENAI_API_KEY=xxx` |
| 用户偏好 | CRITICAL/ | 主人喜欢被称呼为"先生" |
| 系统规则 | CRITICAL/ | AGENTS.md 更新 |
| 重要指令 | CRITICAL/ + current/ | "记住永远要..." |
| 日常对话 | current/ | "今天天气如何" |
| 错误教训 | CRITICAL/ | "上次出错是因为..." |

---

## 🆘 故障排查

### 搜索不到内容
```bash
# 检查文件是否存在
ls memory/current/

# 直接读取
memory_get path="memory/current/2026-02-23.md"
```

**注意**：如果 `openclaw memory status` 显示 "0/16 files"，这是正常状态！
本系统使用纯文件系统搜索，不依赖OpenClaw索引，搜索功能依然正常工作。

### 归档失败
```bash
# 检查日志
tail -f memory/archive.log

# 手动执行
./scripts/archive-monthly.sh
```

### Git提交失败
```bash
# 检查状态
cd ~/.openclaw/workspace
git status

# 手动提交
git add . && git commit -m "更新"
```

---

## 📊 性能指标

- **活跃文件**: 始终 < 50个
- **读取延迟**: < 200ms
- **存储增长**: 压缩后线性增长，可控

---

**更多详情**: 查看 `SKILL.md`
