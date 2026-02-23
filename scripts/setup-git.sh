#!/bin/bash
# =============================================================================
# Git版本控制设置脚本 - Git Version Control Setup
# 功能:
#   1. 初始化git仓库（如果不存在）
#   2. 配置.gitignore
#   3. 设置自动提交脚本
#   4. 配置远程仓库（可选）
# =============================================================================

set -e

WORKSPACE_DIR="/Users/sky/.openclaw/workspace"
MEMORY_DIR="$WORKSPACE_DIR/memory"
LOG_FILE="$MEMORY_DIR/git-setup.log"

echo "🎩 贾维斯记忆系统 - Git版本控制设置"
echo "====================================="
echo ""

# =============================================================================
# 步骤1: 检查git是否安装
# =============================================================================

echo "[步骤1] 检查Git安装..."

if ! command -v git &> /dev/null; then
    echo "❌ 错误: Git未安装"
    echo "请安装Git: brew install git"
    exit 1
fi

GIT_VERSION=$(git --version)
echo "✅ Git已安装: $GIT_VERSION"

# =============================================================================
# 步骤2: 初始化Git仓库
# =============================================================================

echo ""
echo "[步骤2] 初始化Git仓库..."

cd "$WORKSPACE_DIR"

if [ -d ".git" ]; then
    echo "✅ Git仓库已存在"
    git status --short
else
    echo "🆕 初始化新仓库..."
    git init
    echo "✅ Git仓库初始化完成"
fi

# =============================================================================
# 步骤3: 配置.gitignore
# =============================================================================

echo ""
echo "[步骤3] 配置.gitignore..."

GITIGNORE_FILE="$WORKSPACE_DIR/.gitignore"

if [ -f "$GITIGNORE_FILE" ]; then
    echo "⚠️  .gitignore已存在"
    read -p "是否覆盖? (y/n): " overwrite
    if [[ $overwrite != [yY] ]]; then
        echo "跳过.gitignore配置"
    fi
else
    overwrite="y"
fi

if [[ $overwrite == [yY] ]]; then
    cat > "$GITIGNORE_FILE" << 'EOF'
# =============================================================================
# OpenClaw Workspace - Git Ignore
# =============================================================================

# 敏感信息
*.key
*.pem
*.env
.env.local
.env.production

# API密钥和凭证
credentials/
*.secret
secrets/

# 日志文件
*.log
logs/
log/

# 临时文件
*.tmp
*.temp
temp/
tmp/

# 系统文件
.DS_Store
Thumbs.db

# IDE配置
.vscode/
.idea/
*.swp
*.swo

# Node.js
node_modules/
npm-debug.log*
yarn-debug.log*
yarn-error.log*

# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
venv/
env/

# 大型数据文件（可选）
# archive/*.zip
# 如果archive太大，可以取消注释上行

# 自动生成的报告
performance-report.json

# 备份文件
*.bak
*.backup
EOF

    echo "✅ .gitignore已配置"
fi

# =============================================================================
# 步骤4: 配置Git用户信息
# =============================================================================

echo ""
echo "[步骤4] 配置Git用户信息..."

GIT_NAME=$(git config user.name || echo "")
GIT_EMAIL=$(git config user.email || echo "")

if [ -z "$GIT_NAME" ]; then
    echo "📝 设置Git用户名..."
    git config user.name "贾维斯"
    echo "✅ 用户名设置为: 贾维斯"
else
    echo "✅ 用户名: $GIT_NAME"
fi

if [ -z "$GIT_EMAIL" ]; then
    echo "📝 设置Git邮箱..."
    git config user.email "jarvis@openclaw.local"
    echo "✅ 邮箱设置为: jarvis@openclaw.local"
else
    echo "✅ 邮箱: $GIT_EMAIL"
fi

# =============================================================================
# 步骤5: 首次提交
# =============================================================================

echo ""
echo "[步骤5] 创建首次提交..."

# 添加所有文件
git add .

# 检查是否有变更要提交
if git diff --cached --quiet; then
    echo "⚠️  没有变更需要提交"
else
    git commit -m "🎩 初始化记忆系统 - $(date '+%Y-%m-%d %H:%M:%S')

- 设置Git版本控制
- 配置.gitignore
- 建立记忆系统架构
- 添加自动化脚本

贾维斯敬上"
    echo "✅ 首次提交完成"
fi

# =============================================================================
# 步骤6: 创建自动提交脚本
# =============================================================================

echo ""
echo "[步骤6] 创建自动提交脚本..."

AUTO_COMMIT_SCRIPT="$WORKSPACE_DIR/scripts/auto-git-commit.sh"

cat > "$AUTO_COMMIT_SCRIPT" << 'EOF'
#!/bin/bash
# 自动Git提交脚本
# 功能: 自动提交记忆系统的变更

set -e

WORKSPACE_DIR="/Users/sky/.openclaw/workspace"
LOG_FILE="$WORKSPACE_DIR/memory/git-auto.log"

cd "$WORKSPACE_DIR"

# 检查是否有变更
if git diff --quiet && git diff --cached --quiet; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') - 没有变更需要提交" >> "$LOG_FILE"
    exit 0
fi

# 添加所有变更
git add .

# 生成提交信息
COMMIT_MSG="📝 记忆系统自动更新 - $(date '+%Y-%m-%d %H:%M:%S')

变更内容:
$(git diff --cached --stat | tail -1)

自动提交 by 贾维斯"

# 提交
git commit -m "$COMMIT_MSG" >> "$LOG_FILE" 2>&1

echo "$(date '+%Y-%m-%d %H:%M:%S') - 自动提交完成" >> "$LOG_FILE"
EOF

chmod +x "$AUTO_COMMIT_SCRIPT"
echo "✅ 自动提交脚本已创建: $AUTO_COMMIT_SCRIPT"

# =============================================================================
# 步骤7: 设置定时自动提交
# =============================================================================

echo ""
echo "[步骤7] 设置定时自动提交..."

echo "📝 将要添加以下定时任务:"
echo ""
echo "   每日自动提交 (23:00)"
echo "      $AUTO_COMMIT_SCRIPT"
echo ""

read -p "是否设置定时自动提交? (y/n): " setup_cron

if [[ $setup_cron == [yY] ]]; then
    TEMP_CRON=$(mktemp)
    crontab -l > "$TEMP_CRON" 2>/dev/null || echo "# 新建 cron 文件" > "$TEMP_CRON"
    
    cat >> "$TEMP_CRON" << EOF

# 贾维斯记忆系统自动提交
0 23 * * * $AUTO_COMMIT_SCRIPT
EOF
    
    crontab "$TEMP_CRON"
    rm "$TEMP_CRON"
    echo "✅ 定时自动提交已设置"
else
    echo "⏭️  跳过定时设置"
fi

# =============================================================================
# 完成
# =============================================================================

echo ""
echo "====================================="
echo "🎉 Git版本控制设置完成!"
echo ""
echo "📊 当前状态:"
git log --oneline -3 2>/dev/null || echo "   暂无提交记录"
echo ""
echo "🔧 常用命令:"
echo "   查看状态:   git status"
echo "   查看日志:   git log --oneline"
echo "   手动提交:   git commit -am '消息'"
echo "   查看差异:   git diff"
echo ""
echo "💾 备份位置:"
echo "   本地仓库:   $WORKSPACE_DIR/.git/"
echo ""
echo "====================================="
