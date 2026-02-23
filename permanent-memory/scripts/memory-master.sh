#!/bin/bash
# =============================================================================
# 记忆系统主控制脚本 - Memory System Master Controller
# 功能:
#   1. 一键执行所有维护任务
#   2. 系统状态检查
#   3. 备份、归档、提交一体化
# =============================================================================

set -e

WORKSPACE_DIR="/Users/sky/.openclaw/workspace"
SCRIPTS_DIR="$WORKSPACE_DIR/scripts"
MEMORY_DIR="$WORKSPACE_DIR/memory"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 使用说明
usage() {
    echo "🎩 贾维斯记忆系统 - 主控制脚本"
    echo ""
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  status       查看系统状态"
    echo "  backup       执行完整备份"
    echo "  archive      执行月度归档"
    echo "  commit       执行Git提交"
    echo "  summary      生成AI月度总结"
    echo "  monitor      运行性能监控"
    echo "  setup        一键设置所有功能"
    echo "  all          执行所有维护任务"
    echo "  help         显示帮助"
    echo ""
    echo "Examples:"
    echo "  $0 status    # 查看系统状态"
    echo "  $0 all       # 执行完整维护"
    echo ""
}

# 检查脚本是否存在
check_script() {
    local script="$1"
    if [ ! -f "$SCRIPTS_DIR/$script" ]; then
        echo -e "${RED}❌ 错误: 未找到脚本 $script${NC}"
        return 1
    fi
    return 0
}

# 显示状态
cmd_status() {
    echo -e "${BLUE}🎩 贾维斯记忆系统状态${NC}"
    echo "=========================="
    echo ""
    
    # 检查目录结构
    echo "📁 目录结构:"
    for dir in current recent yearly archive; do
        if [ -d "$MEMORY_DIR/$dir" ]; then
            count=$(find "$MEMORY_DIR/$dir" -type f 2>/dev/null | wc -l)
            echo -e "  ${GREEN}✅${NC} $dir/ ($count 个文件)"
        else
            echo -e "  ${RED}❌${NC} $dir/ (不存在)"
        fi
    done
    echo ""
    
    # 检查脚本
    echo "🔧 脚本状态:"
    for script in archive-monthly.sh archive-quarterly.sh memory-search.sh memory-monitor.sh backup-all.sh; do
        if [ -f "$SCRIPTS_DIR/$script" ]; then
            echo -e "  ${GREEN}✅${NC} $script"
        else
            echo -e "  ${RED}❌${NC} $script"
        fi
    done
    echo ""
    
    # 检查Git
    echo "📦 Git状态:"
    if [ -d "$WORKSPACE_DIR/.git" ]; then
        cd "$WORKSPACE_DIR"
        COMMIT_COUNT=$(git rev-list --count HEAD 2>/dev/null || echo "0")
        LAST_COMMIT=$(git log -1 --format=%cd --date=short 2>/dev/null || echo "无")
        echo -e "  ${GREEN}✅${NC} 已初始化 ($COMMIT_COUNT 次提交)"
        echo "     最后提交: $LAST_COMMIT"
    else
        echo -e "  ${YELLOW}⚠️${NC} 未初始化"
    fi
    echo ""
    
    # 检查备份
    echo "💾 备份状态:"
    if [ -d "$HOME/.openclaw/backups" ]; then
        BACKUP_COUNT=$(find "$HOME/.openclaw/backups" -maxdepth 1 -type d -name "backup_*" | wc -l)
        echo -e "  ${GREEN}✅${NC} $BACKUP_COUNT 个备份"
    else
        echo -e "  ${YELLOW}⚠️${NC} 无备份目录"
    fi
    echo ""
    
    echo "=========================="
}

# 执行备份
cmd_backup() {
    echo -e "${BLUE}执行完整备份...${NC}"
    check_script "backup-all.sh" || return 1
    "$SCRIPTS_DIR/backup-all.sh"
}

# 执行归档
cmd_archive() {
    echo -e "${BLUE}执行月度归档...${NC}"
    check_script "archive-monthly.sh" || return 1
    "$SCRIPTS_DIR/archive-monthly.sh"
}

# 执行Git提交
cmd_commit() {
    echo -e "${BLUE}执行Git提交...${NC}"
    cd "$WORKSPACE_DIR"
    
    if [ ! -d ".git" ]; then
        echo -e "${RED}❌ Git未初始化${NC}"
        return 1
    fi
    
    if git diff --quiet && git diff --cached --quiet; then
        echo -e "${YELLOW}⚠️ 没有变更需要提交${NC}"
        return 0
    fi
    
    git add .
    git commit -m "📝 记忆系统更新 - $(date '+%Y-%m-%d %H:%M:%S')"
    echo -e "${GREEN}✅ Git提交完成${NC}"
}

# 生成总结
cmd_summary() {
    echo -e "${BLUE}生成AI月度总结...${NC}"
    check_script "generate-ai-summary.sh" || return 1
    "$SCRIPTS_DIR/generate-ai-summary.sh"
}

# 运行监控
cmd_monitor() {
    echo -e "${BLUE}运行性能监控...${NC}"
    check_script "memory-monitor.sh" || return 1
    "$SCRIPTS_DIR/memory-monitor.sh"
}

# 一键设置
cmd_setup() {
    echo -e "${BLUE}🎩 开始一键设置...${NC}"
    echo ""
    
    # 设置Git
    if [ ! -d "$WORKSPACE_DIR/.git" ]; then
        echo "[1/3] 设置Git版本控制..."
        check_script "setup-git.sh" || return 1
        "$SCRIPTS_DIR/setup-git.sh"
    else
        echo "[1/3] Git已设置，跳过"
    fi
    
    # 设置定时任务
    echo ""
    echo "[2/3] 设置定时任务..."
    check_script "setup-memory-cron.sh" || return 1
    read -p "是否设置定时归档任务? (y/n): " confirm
    if [[ $confirm == [yY] ]]; then
        "$SCRIPTS_DIR/setup-memory-cron.sh"
    fi
    
    # 首次备份
    echo ""
    echo "[3/3] 执行首次备份..."
    check_script "backup-all.sh" || return 1
    "$SCRIPTS_DIR/backup-all.sh"
    
    echo ""
    echo -e "${GREEN}🎉 一键设置完成!${NC}"
}

# 执行所有任务
cmd_all() {
    echo -e "${BLUE}🎩 执行完整维护流程...${NC}"
    echo ""
    
    cmd_status
    echo ""
    
    read -p "确认执行所有维护任务? (y/n): " confirm
    if [[ $confirm != [yY] ]]; then
        echo "已取消"
        return 0
    fi
    
    echo ""
    echo "=========================="
    
    echo "[1/5] 归档..."
    cmd_archive
    echo ""
    
    echo "[2/5] 生成总结..."
    cmd_summary
    echo ""
    
    echo "[3/5] Git提交..."
    cmd_commit
    echo ""
    
    echo "[4/5] 备份..."
    cmd_backup
    echo ""
    
    echo "[5/5] 监控检查..."
    cmd_monitor
    
    echo ""
    echo "=========================="
    echo -e "${GREEN}🎉 所有维护任务完成!${NC}"
}

# 主命令处理
case "${1:-status}" in
    status)
        cmd_status
        ;;
    backup)
        cmd_backup
        ;;
    archive)
        cmd_archive
        ;;
    commit)
        cmd_commit
        ;;
    summary)
        cmd_summary
        ;;
    monitor)
        cmd_monitor
        ;;
    setup)
        cmd_setup
        ;;
    all)
        cmd_all
        ;;
    help|--help|-h)
        usage
        ;;
    *)
        echo -e "${RED}未知命令: $1${NC}"
        usage
        exit 1
        ;;
esac
