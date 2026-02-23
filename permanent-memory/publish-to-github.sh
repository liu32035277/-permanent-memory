#!/bin/bash
# =============================================================================
# GitHub发布助手脚本 - GitHub Publish Helper
# 功能: 自动化创建GitHub仓库并上传代码
# =============================================================================

set -e

SKILL_DIR="/Users/sky/.openclaw/workspace/skills/permanent-memory"
SKILL_NAME="permanent-memory"
VERSION="1.0.0"

echo "🚀 Permanent Memory Skill - GitHub发布助手"
echo "==========================================="
echo ""

# 检查是否配置Git
if ! command -v git &> /dev/null; then
    echo "❌ 请先安装Git: brew install git"
    exit 1
fi

cd "$SKILL_DIR"

# =============================================================================
# 步骤1: 初始化Git仓库
# =============================================================================

echo "[1/5] 初始化Git仓库..."

if [ -d ".git" ]; then
    echo "   ✅ Git仓库已存在"
else
    git init
    echo "   ✅ Git仓库已初始化"
fi

# =============================================================================
# 步骤2: 配置Git（如果不存在）
# =============================================================================

echo ""
echo "[2/5] 检查Git配置..."

if [ -z "$(git config user.name)" ]; then
    echo "   📝 设置Git用户名..."
    git config user.name "贾维斯"
fi

if [ -z "$(git config user.email)" ]; then
    echo "   📝 设置Git邮箱..."
    git config user.email "jarvis@openclaw.local"
fi

echo "   ✅ Git配置完成"

# =============================================================================
# 步骤3: 创建GitHub仓库说明
# =============================================================================

echo ""
echo "[3/5] 准备发布信息..."

cat > TEMP_RELEASE_NOTES.txt << EOF
🎉 Permanent Memory Skill v${VERSION}

✨ 功能特性
- ✅ 分层记忆架构 (current/recent/yearly/archive)
- ✅ 自动归档系统 (月度/季度自动归档)
- ✅ 智能搜索工具 (分层优先级搜索)
- ✅ 性能监控告警
- ✅ Git版本控制集成
- ✅ 多层备份策略

📦 包含内容
- 9个自动化脚本
- 完整的安装流程
- 详细的使用文档
- 配置文件模板

🚀 快速开始
\`\`\`bash
git clone https://github.com/YOUR_USERNAME/permanent-memory.git
cd permanent-memory
./install.sh
\`\`\`

📖 完整文档
详见 SKILL.md
EOF

echo "   ✅ 发布说明已准备 (TEMP_RELEASE_NOTES.txt)"

# =============================================================================
# 步骤4: 添加并提交所有文件
# =============================================================================

echo ""
echo "[4/5] 提交代码..."

# 删除临时文件（如果有）
rm -f TEMP_RELEASE_NOTES.txt

# 添加所有文件
git add .

# 检查是否有变更
if git diff --cached --quiet; then
    echo "   ⚠️  没有新的变更需要提交"
else
    git commit -m "🎉 Release v${VERSION}

- 分层记忆架构 (current/recent/yearly/archive)
- 自动归档系统 (月度/季度)
- 智能搜索工具 (分层优先级)
- 性能监控系统
- Git版本控制集成
- 完整备份策略

完整的永久记忆管理解决方案"
    echo "   ✅ 代码已提交"
fi

# =============================================================================
# 步骤5: 输出后续步骤
# =============================================================================

echo ""
echo "[5/5] 准备就绪！"
echo ""
echo "==========================================="
echo "🎉 本地Git仓库已准备就绪！"
echo ""
echo "📋 接下来请手动执行："
echo ""
echo "1️⃣  在GitHub创建新仓库："
echo "    访问: https://github.com/new"
echo "    仓库名: permanent-memory"
echo "    选择: Public + MIT License"
echo ""
echo "2️⃣  连接并推送代码："
echo "    git remote add origin https://github.com/YOUR_USERNAME/permanent-memory.git"
echo "    git branch -M main"
echo "    git push -u origin main"
echo ""
echo "3️⃣  创建Release："
echo "    访问: https://github.com/YOUR_USERNAME/permanent-memory/releases/new"
echo "    Tag: v${VERSION}"
echo "    Title: v${VERSION} - 初始发布"
echo ""
echo "4️⃣  提交到OpenClaw社区："
echo "    Fork: https://github.com/VoltAgent/awesome-openclaw-skills"
echo "    添加您的Skill到README"
echo "    提交Pull Request"
echo ""
echo "📖 详细指南: PUBLISH_GUIDE.md"
echo "==========================================="
