#!/bin/bash
# =============================================================================
# Permanent Memory Skill - 安装脚本
# =============================================================================

set -e

SKILL_NAME="permanent-memory"
SKILL_VERSION="1.0.0"
WORKSPACE_DIR="${WORKSPACE_DIR:-$HOME/.openclaw/workspace}"
SKILL_DIR="$WORKSPACE_DIR/skills/$SKILL_NAME"

echo "🎩 Permanent Memory Skill 安装"
echo "==============================="
echo ""

# 检查是否在正确的目录
if [ ! -f "$SKILL_DIR/SKILL.md" ]; then
    echo "❌ 错误: 未找到SKILL.md，请确保在正确的目录运行"
    exit 1
fi

echo "📦 Skill信息:"
echo "   名称: $SKILL_NAME"
echo "   版本: $SKILL_VERSION"
echo "   位置: $SKILL_DIR"
echo ""

# =============================================================================
# 步骤1: 创建记忆目录结构
# =============================================================================

echo "[1/5] 创建记忆目录结构..."

mkdir -p "$WORKSPACE_DIR/memory"/{current,recent,yearly,archive}
mkdir -p "$WORKSPACE_DIR/scripts"

echo "   ✅ 目录结构已创建"

# =============================================================================
# 步骤2: 安装脚本到工作目录
# =============================================================================

echo ""
echo "[2/5] 安装脚本..."

for script in "$SKILL_DIR"/scripts/*.sh; do
    if [ -f "$script" ]; then
        script_name=$(basename "$script")
        
        # 如果工作目录中不存在，则复制
        if [ ! -f "$WORKSPACE_DIR/scripts/$script_name" ]; then
            cp "$script" "$WORKSPACE_DIR/scripts/"
            chmod +x "$WORKSPACE_DIR/scripts/$script_name"
            echo "   ✅ 安装: $script_name"
        else
            echo "   ⏭️  已存在: $script_name"
        fi
    fi
done

# =============================================================================
# 步骤3: 创建核心记忆文件（如果不存在）
# =============================================================================

echo ""
echo "[3/5] 检查核心记忆文件..."

CORE_FILES=(
    "SOUL.md:身份与灵魂"
    "USER.md:用户信息"
    "AGENTS.md:系统规则"
    "TOOLS.md:工具配置"
    "HEARTBEAT.md:心跳任务"
    "MEMORY.md:长期记忆"
)

for item in "${CORE_FILES[@]}"; do
    filename="${item%%:*}"
    description="${item##*:}"
    
    if [ ! -f "$WORKSPACE_DIR/$filename" ]; then
        cat > "$WORKSPACE_DIR/$filename" << EOF
# $description

**创建时间**: $(date '+%Y-%m-%d %H:%M:%S')  
**最后更新**: $(date '+%Y-%m-%d %H:%M:%S')

---

_由Permanent Memory Skill自动生成_
EOF
        echo "   ✅ 创建: $filename"
    else
        echo "   ⏭️  已存在: $filename"
    fi
done

# =============================================================================
# 步骤4: 创建年度总结文件
# =============================================================================

echo ""
echo "[4/5] 创建年度总结..."

CURRENT_YEAR=$(date +%Y)
YEARLY_FILE="$WORKSPACE_DIR/memory/yearly/${CURRENT_YEAR}-summary.md"

if [ ! -f "$YEARLY_FILE" ]; then
    cat > "$YEARLY_FILE" << EOF
# ${CURRENT_YEAR}年记忆摘要

**创建时间**: $(date '+%Y-%m-%d %H:%M:%S')  
**记录范围**: ${CURRENT_YEAR}年1月 - 12月

---

## 📅 年度概览

### 关键事件
- [待记录]

### 重要决策
- [待记录]

### 技术成果
- [待记录]

---

## 📝 月度详细记录

EOF
    echo "   ✅ 创建: ${CURRENT_YEAR}-summary.md"
else
    echo "   ⏭️  已存在: ${CURRENT_YEAR}-summary.md"
fi

# =============================================================================
# 步骤5: 创建README文档
# =============================================================================

echo ""
echo "[5/5] 创建说明文档..."

README_FILE="$WORKSPACE_DIR/memory/README-PERMANENT-MEMORY.md"

cat > "$README_FILE" << EOF
# 🧠 Permanent Memory Skill

**安装时间**: $(date '+%Y-%m-%d %H:%M:%S')  
**版本**: $SKILL_VERSION

---

## 🚀 快速开始

### 查看状态
\`\`\`bash
./scripts/memory-master.sh status
\`\`\`

### 搜索记忆
\`\`\`bash
./scripts/memory-search.sh "关键词"
\`\`\`

### 执行维护
\`\`\`bash
./scripts/memory-master.sh all
\`\`\`

---

## 📚 详细文档

请参阅: \`$SKILL_DIR/SKILL.md\`

---

_由Permanent Memory Skill自动生成_
EOF

echo "   ✅ 创建: README-PERMANENT-MEMORY.md"

# =============================================================================
# 完成
# =============================================================================

echo ""
echo "==============================="
echo "🎉 Permanent Memory Skill 安装完成!"
echo ""
echo "📊 安装摘要:"
echo "   • Skill位置: $SKILL_DIR"
echo "   • 脚本位置: $WORKSPACE_DIR/scripts/"
echo "   • 记忆位置: $WORKSPACE_DIR/memory/"
echo ""
echo "🚀 开始使用:"
echo "   cd $WORKSPACE_DIR"
echo "   ./scripts/memory-master.sh status"
echo ""
echo "==============================="
