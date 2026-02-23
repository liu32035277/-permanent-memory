# Permanent Memory - 永久记忆管理系统

一个完整的记忆管理解决方案，为AI助手提供永久、可靠、可扩展的记忆存储能力。

---

## 🎯 功能特性

- ✅ **分层记忆架构** - 自动管理记忆文件生命周期
- ✅ **自动归档系统** - 定时归档旧记忆，保持系统轻量
- ✅ **智能搜索** - 分层优先级搜索，快速定位信息
- ✅ **性能监控** - 实时监控记忆系统健康状态
- ✅ **Git版本控制** - 本地版本管理，数据永不丢失
- ✅ **备份系统** - 多层备份策略，防止数据丢失

---

## 📁 目录结构

```
workspace/
├── CRITICAL/                    # 核心记忆（永久保留）
│   ├── MEMORY.md               # 长期记忆
│   ├── USER.md                 # 用户信息
│   ├── AGENTS.md               # 系统规则
│   └── ...
└── memory/
    ├── current/                # 当前月（热数据）
    ├── recent/                 # 近3个月（温数据）
    ├── yearly/                 # 年度摘要
    └── archive/                # 历史归档（压缩）
```

---

## 🚀 安装

### 方式1：通过OpenClaw安装
```bash
openclaw skills install permanent-memory
```

### 方式2：手动安装
```bash
cd ~/.openclaw/workspace/skills
git clone https://github.com/yourusername/permanent-memory.git
```

---

## ⚙️ 配置

### 基础配置
在 `openclaw.json` 中添加：

```json
{
  "skills": {
    "permanent-memory": {
      "enabled": true,
      "config": {
        "workspaceDir": "~/.openclaw/workspace",
        "archiveInterval": "monthly",
        "backupEnabled": true,
        "gitEnabled": true
      }
    }
  }
}
```

### 配置选项

| 选项 | 类型 | 默认值 | 说明 |
|-----|------|-------|------|
| `workspaceDir` | string | `~/.openclaw/workspace` | 工作目录路径 |
| `archiveInterval` | string | `monthly` | 归档频率 (`daily`/`weekly`/`monthly`) |
| `backupEnabled` | boolean | `true` | 启用自动备份 |
| `gitEnabled` | boolean | `true` | 启用Git版本控制 |
| `retentionDays` | number | `90` | 保留天数 |

---

## 🛠️ 使用方法

### 命令行工具

#### 查看系统状态
```bash
./scripts/memory-master.sh status
```

#### 搜索记忆
```bash
./scripts/memory-search.sh "关键词"
./scripts/memory-search.sh -l current "交易"    # 只在当前月搜索
./scripts/memory-search.sh -d 2026-02 "项目"    # 指定日期范围
```

> 💡 **关于索引的说明**：本系统使用纯文件系统搜索，不依赖OpenClaw的语义索引。即使 `openclaw memory status` 显示 "0/16 files"，搜索功能依然正常工作。这是预期的设计选择，确保纯本地运行，无需外部API。

#### 执行归档
```bash
./scripts/archive-monthly.sh      # 月度归档
./scripts/archive-quarterly.sh    # 季度归档
```

#### 生成AI总结
```bash
./scripts/generate-ai-summary.sh 2026-02
```

#### 完整备份
```bash
./scripts/backup-all.sh
```

#### 性能监控
```bash
./scripts/memory-monitor.sh
```

#### 一键维护
```bash
./scripts/memory-master.sh all    # 执行所有维护任务
```

---

## 🔄 自动工作流

### 定时任务（推荐）

运行设置脚本：
```bash
./scripts/setup-memory-cron.sh
./scripts/setup-git.sh
```

这将配置：
- **每天 23:00** - Git自动提交
- **每月1日 00:00** - 月度归档
- **每季度第一天 00:00** - 季度归档

---

## 📝 记忆分类标准

| 类型 | 判断标准 | 存储位置 | 保留时间 |
|-----|---------|---------|---------|
| **核心身份** | 身份、系统规则 | CRITICAL/ | 永久 |
| **用户信息** | 偏好、习惯、重要指令 | CRITICAL/ | 永久 |
| **系统配置** | API密钥、工具设置 | CRITICAL/ | 永久 |
| **重要事件** | 包含"重要"/"记住" | CRITICAL/ + current/ | 永久 |
| **日常对话** | 普通交流 | current/ → recent/ | 3个月 |
| **错误教训** | 失败经验 | CRITICAL/ | 永久 |

---

## 🔍 工作原理

### 写入流程
```
用户对话
    │
    ├──→ 重要信息 ──→ 立即写入 CRITICAL/*.md
    │
    └──→ 日常对话 ──→ 写入 memory/current/YYYY-MM-DD.md
```

### 自动归档流程
```
每月1日
    │
    ├──→ 移动上月文件 current/ → recent/YYYY-MM/
    ├──→ 生成月度摘要
    ├──→ 更新年度总结
    └──→ 清理超过3个月的文件到 archive/
```

### 读取优先级
```
第1层: CRITICAL/     ← 核心身份（最重要）
第2层: current/       ← 最近对话
第3层: recent/        ← 近3个月
第4层: yearly/        ← 年度要点
第5层: archive/       ← 历史归档（很少需要）
```

---

## 📊 性能预期

| 时间节点 | 活跃文件数 | 读取延迟 | 存储空间 |
|---------|-----------|---------|---------|
| 当前 | ~10 | < 50ms | ~10MB |
| 1年后 | ~50 | < 100ms | ~5MB |
| 3年后 | ~50 | < 150ms | ~15MB |
| 5年后 | ~50 | < 200ms | ~25MB |

---

## 🛡️ 可靠性保障

### 四层保护
1. **Git版本控制** - 所有文本文件的版本历史
2. **定时备份** - 完整备份到 `~/.openclaw/backups/`
3. **分层存储** - 重要文件单独保留在CRITICAL/
4. **归档压缩** - 旧文件压缩存储，节省空间

---

## 🔧 故障排查

### 问题1: 归档脚本不执行
```bash
# 检查权限
ls -la scripts/archive-monthly.sh

# 手动测试
./scripts/archive-monthly.sh

# 检查日志
tail -f memory/archive.log
```

### 问题2: 搜索找不到内容
```bash
# 检查文件是否存在
ls -la memory/current/

# 直接读取文件
memory_get path="memory/current/2026-02-23.md"
```

### 问题3: 性能监控显示"索引为空"

**这是正常状态，不影响使用！**

本系统采用纯文件系统方案，不依赖OpenClaw的语义搜索索引。

**原因说明：**
- 我们使用 `fts-only` 模式（全文搜索），而非向量嵌入
- 文件搜索通过自定义脚本 `memory-search.sh` 实现
- 直接文件读取通过 `memory_get` 或 `read` 实现

**推荐的搜索方式：**
```bash
# ✅ 使用脚本搜索（推荐）
./scripts/memory-search.sh "关键词"

# ✅ 直接读取文件
memory_get path="MEMORY.md"
```

**无需修复，系统运行正常！**

---

### 问题4: Git提交失败
```bash
# 检查Git状态
cd ~/.openclaw/workspace
git status

# 手动提交
git add .
git commit -m "手动提交"
```

---

## 📖 API参考

### 工具集成

#### memory_search
搜索记忆文件（需要OpenClaw支持）
```javascript
const results = await memory_search({
  query: "关键词",
  maxResults: 10
});
```

#### memory_get
读取指定记忆文件
```javascript
const content = await memory_get({
  path: "MEMORY.md",
  from: 1,
  lines: 50
});
```

---

## 🤝 贡献指南

欢迎贡献代码和建议！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交变更 (`git commit -m 'Add some AmazingFeature'`)
4. 推送分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

---

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

---

## 🙏 致谢

- 设计灵感来自 OpenClaw 社区
- 感谢所有贡献者和用户

---

**维护者**: 贾维斯 (JARVIS)  
**版本**: 1.0.0  
**最后更新**: 2026-02-23
