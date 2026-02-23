#!/bin/bash
# =============================================================================
# 完整备份脚本 - Complete Backup Script
# 功能:
#   1. 备份所有记忆文件
#   2. 备份OpenClaw配置
#   3. 备份脚本和工具
#   4. 生成备份报告
#   5. 支持本地和云端备份
# =============================================================================

set -e

# 配置
WORKSPACE_DIR="/Users/sky/.openclaw/workspace"
OPENCLAW_DIR="/Users/sky/.openclaw"
BACKUP_BASE_DIR="${OPENCLAW_DIR}/backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_DIR="${BACKUP_BASE_DIR}/backup_${DATE}"
LOG_FILE="${BACKUP_DIR}/backup.log"

# 云端备份配置（可选）
CLOUD_BACKUP=false
CLOUD_DIR=""

# 解析参数
while [[ $# -gt 0 ]]; do
    case $1 in
        --cloud)
            CLOUD_BACKUP=true
            CLOUD_DIR="$2"
            shift 2
            ;;
        --help)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  --cloud DIR    同时备份到云端目录"
            echo "  --help         显示帮助"
            echo ""
            exit 0
            ;;
        *)
            echo "未知参数: $1"
            exit 1
            ;;
    esac
done

echo "🎩 贾维斯记忆系统 - 完整备份"
echo "=============================="
echo ""

# 创建备份目录
mkdir -p "$BACKUP_DIR"

echo "📦 备份目录: $BACKUP_DIR"
echo "🕐 开始时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "" >> "$LOG_FILE"

# =============================================================================
# 步骤1: 备份记忆文件
# =============================================================================

echo "[步骤1] 备份记忆文件..."
mkdir -p "$BACKUP_DIR/memory"

if [ -d "$WORKSPACE_DIR/memory" ]; then
    cp -R "$WORKSPACE_DIR/memory/"* "$BACKUP_DIR/memory/" 2>/dev/null || true
    FILE_COUNT=$(find "$BACKUP_DIR/memory" -type f | wc -l)
    echo "   ✅ 已备份 $FILE_COUNT 个记忆文件"
    echo "备份记忆文件: $FILE_COUNT 个" >> "$LOG_FILE"
else
    echo "   ⚠️  记忆目录不存在"
fi

# =============================================================================
# 步骤2: 备份核心配置文件
# =============================================================================

echo ""
echo "[步骤2] 备份核心配置文件..."
mkdir -p "$BACKUP_DIR/config"

# 备份关键配置文件
CONFIG_FILES=(
    "SOUL.md"
    "USER.md"
    "AGENTS.md"
    "TOOLS.md"
    "IDENTITY.md"
    "HEARTBEAT.md"
    "MEMORY.md"
)

for file in "${CONFIG_FILES[@]}"; do
    if [ -f "$WORKSPACE_DIR/$file" ]; then
        cp "$WORKSPACE_DIR/$file" "$BACKUP_DIR/config/"
        echo "   ✅ $file"
    fi
done

echo "备份核心配置: ${#CONFIG_FILES[@]} 个文件" >> "$LOG_FILE"

# =============================================================================
# 步骤3: 备份OpenClaw配置
# =============================================================================

echo ""
echo "[步骤3] 备份OpenClaw配置..."
mkdir -p "$BACKUP_DIR/openclaw"

# 备份配置
if [ -f "$OPENCLAW_DIR/openclaw.json" ]; then
    cp "$OPENCLAW_DIR/openclaw.json" "$BACKUP_DIR/openclaw/"
    echo "   ✅ openclaw.json"
fi

# 备份会话（可选，可能很大）
# cp -R "$OPENCLAW_DIR/agents" "$BACKUP_DIR/openclaw/" 2>/dev/null || true

echo "备份OpenClaw配置" >> "$LOG_FILE"

# =============================================================================
# 步骤4: 备份脚本
# =============================================================================

echo ""
echo "[步骤4] 备份自动化脚本..."
mkdir -p "$BACKUP_DIR/scripts"

if [ -d "$WORKSPACE_DIR/scripts" ]; then
    cp -R "$WORKSPACE_DIR/scripts/"* "$BACKUP_DIR/scripts/" 2>/dev/null || true
    SCRIPT_COUNT=$(find "$BACKUP_DIR/scripts" -type f -name "*.sh" | wc -l)
    echo "   ✅ 已备份 $SCRIPT_COUNT 个脚本"
    echo "备份脚本: $SCRIPT_COUNT 个" >> "$LOG_FILE"
fi

# =============================================================================
# 步骤5: 创建备份清单
# =============================================================================

echo ""
echo "[步骤5] 创建备份清单..."

cat > "$BACKUP_DIR/BACKUP_MANIFEST.md" << EOF
# 备份清单

**备份时间**: $(date '+%Y-%m-%d %H:%M:%S')  
**备份版本**: $DATE  
**备份类型**: 完整备份

## 📁 备份内容

### 1. 记忆文件 (memory/)
- 位置: \`memory/\`
- 内容: 所有记忆记录、归档文件

### 2. 核心配置 (config/)
EOF

# 列出配置文件
for file in "$BACKUP_DIR/config/"*; do
    if [ -f "$file" ]; then
        filename=$(basename "$file")
        size=$(du -h "$file" | cut -f1)
        echo "- $filename ($size)" >> "$BACKUP_DIR/BACKUP_MANIFEST.md"
    fi
done

cat >> "$BACKUP_DIR/BACKUP_MANIFEST.md" << EOF

### 3. OpenClaw配置 (openclaw/)
- openclaw.json

### 4. 自动化脚本 (scripts/)
- 所有 \`.sh\` 脚本

## 📊 统计信息

- 总文件数: $(find "$BACKUP_DIR" -type f | wc -l)
- 总大小: $(du -sh "$BACKUP_DIR" | cut -f1)
- 备份位置: $BACKUP_DIR

## 🔄 恢复说明

如需恢复备份，执行:
\`\`\`bash
# 恢复到工作目录
cp -R "$BACKUP_DIR/memory/"* "$WORKSPACE_DIR/memory/"
cp -R "$BACKUP_DIR/config/"* "$WORKSPACE_DIR/"
cp -R "$BACKUP_DIR/scripts/"* "$WORKSPACE_DIR/scripts/"
\`\`\`

---
_备份由贾维斯自动生成_
EOF

echo "   ✅ 备份清单已创建"

# =============================================================================
# 步骤6: 云端备份（如果启用）
# =============================================================================

if [ "$CLOUD_BACKUP" = true ] && [ -n "$CLOUD_DIR" ]; then
    echo ""
    echo "[步骤6] 执行云端备份..."
    
    if [ -d "$CLOUD_DIR" ]; then
        CLOUD_BACKUP_DIR="${CLOUD_DIR}/backup_${DATE}"
        cp -R "$BACKUP_DIR" "$CLOUD_BACKUP_DIR"
        echo "   ✅ 已备份到云端: $CLOUD_BACKUP_DIR"
        echo "云端备份: $CLOUD_BACKUP_DIR" >> "$LOG_FILE"
    else
        echo "   ❌ 云端目录不存在: $CLOUD_DIR"
    fi
fi

# =============================================================================
# 步骤7: 清理旧备份
# =============================================================================

echo ""
echo "[步骤7] 清理旧备份..."

# 保留最近10个备份
BACKUP_COUNT=$(find "$BACKUP_BASE_DIR" -maxdepth 1 -type d -name "backup_*" | wc -l)

if [ "$BACKUP_COUNT" -gt 10 ]; then
    # 删除最旧的备份（保留最近10个）
    find "$BACKUP_BASE_DIR" -maxdepth 1 -type d -name "backup_*" | sort | head -n -10 | while read old_backup; do
        rm -rf "$old_backup"
        echo "   🗑️  删除旧备份: $(basename "$old_backup")"
    done
    echo "   ✅ 已清理旧备份，保留最近10个"
else
    echo "   ℹ️  备份数量 ($BACKUP_COUNT) 未超过限制"
fi

# =============================================================================
# 完成
# =============================================================================

TOTAL_SIZE=$(du -sh "$BACKUP_DIR" | cut -f1)
TOTAL_FILES=$(find "$BACKUP_DIR" -type f | wc -l)

echo ""
echo "=============================="
echo "🎉 备份完成!"
echo ""
echo "📊 备份统计:"
echo "   总文件数: $TOTAL_FILES"
echo "   总大小: $TOTAL_SIZE"
echo "   备份位置: $BACKUP_DIR"
echo ""
echo "📝 备份清单: $BACKUP_DIR/BACKUP_MANIFEST.md"
echo "🕐 完成时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""
echo "=============================="
