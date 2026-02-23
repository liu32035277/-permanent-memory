#!/bin/bash
# =============================================================================
# 记忆系统设置脚本 - Memory System Setup
# 功能: 设置定时任务，配置自动归档
# =============================================================================

set -e

SCRIPTS_DIR="/Users/sky/.openclaw/workspace/scripts"
LOG_FILE="/Users/sky/.openclaw/workspace/memory/setup.log"

echo "🎩 贾维斯记忆系统设置"
echo "========================"
echo ""

# 检查脚本是否存在
if [ ! -f "$SCRIPTS_DIR/archive-monthly.sh" ]; then
    echo "❌ 错误: 未找到 archive-monthly.sh"
    exit 1
fi

if [ ! -f "$SCRIPTS_DIR/archive-quarterly.sh" ]; then
    echo "❌ 错误: 未找到 archive-quarterly.sh"
    exit 1
fi

echo "✅ 脚本文件检查通过"
echo ""

# =============================================================================
# 显示当前 cron 任务
# =============================================================================
echo "📋 当前定时任务:"
crontab -l 2>/dev/null || echo "   (暂无定时任务)"
echo ""

# =============================================================================
# 询问用户确认
# =============================================================================
echo "📝 将要添加以下定时任务:"
echo ""
echo "   1. 月度归档 (每月1日 00:00)"
echo "      $SCRIPTS_DIR/archive-monthly.sh"
echo ""
echo "   2. 季度归档 (每季度第一天 00:00)"
echo "      $SCRIPTS_DIR/archive-quarterly.sh"
echo ""
echo "   3. 每日日志清理 (每天 01:00)"
echo "      清理超过30天的日志文件"
echo ""

read -p "是否添加这些定时任务? (y/n): " confirm

if [[ $confirm != [yY] ]]; then
    echo "已取消"
    exit 0
fi

# =============================================================================
# 创建临时 cron 文件
# =============================================================================
TEMP_CRON=$(mktemp)

# 导出当前 cron 任务（如果有）
crontab -l > "$TEMP_CRON" 2>/dev/null || echo "# 新建 cron 文件" > "$TEMP_CRON"

# 添加注释
cat >> "$TEMP_CRON" << EOF

# ============================================
# 贾维斯记忆系统自动归档任务
# 创建时间: $(date '+%Y-%m-%d %H:%M:%S')
# ============================================

EOF

# 添加月度归档任务（每月1日 00:00）
echo "# 月度归档: 每月1日执行" >> "$TEMP_CRON"
echo "0 0 1 * * $SCRIPTS_DIR/archive-monthly.sh >> /Users/sky/.openclaw/workspace/memory/archive.log 2>&1" >> "$TEMP_CRON"
echo "" >> "$TEMP_CRON"

# 添加季度归档任务（每季度第一天 00:00）
echo "# 季度归档: 1月1日, 4月1日, 7月1日, 10月1日" >> "$TEMP_CRON"
echo "0 0 1 1,4,7,10 * $SCRIPTS_DIR/archive-quarterly.sh >> /Users/sky/.openclaw/workspace/memory/archive.log 2>&1" >> "$TEMP_CRON"
echo "" >> "$TEMP_CRON"

# 添加日志清理任务（每天 01:00）
echo "# 日志清理: 每天清理30天前的日志" >> "$TEMP_CRON"
echo "0 1 * * * find /Users/sky/.openclaw/workspace/memory -name '*.log' -mtime +30 -delete" >> "$TEMP_CRON"
echo "" >> "$TEMP_CRON"

# =============================================================================
# 安装新的 cron 任务
# =============================================================================
echo "🔄 正在安装定时任务..."
crontab "$TEMP_CRON"
rm "$TEMP_CRON"

echo "✅ 定时任务安装成功!"
echo ""

# =============================================================================
# 显示新的 cron 任务
# =============================================================================
echo "📋 当前定时任务列表:"
echo "------------------------"
crontab -l | tail -20
echo "------------------------"
echo ""

# =============================================================================
# 测试脚本
# =============================================================================
echo "🧪 测试脚本执行..."
echo ""

read -p "是否现在测试月度归档脚本? (y/n): " test_confirm

if [[ $test_confirm == [yY] ]]; then
    echo ""
    echo "执行: archive-monthly.sh"
    echo "------------------------"
    "$SCRIPTS_DIR/archive-monthly.sh"
    echo "------------------------"
    echo ""
fi

# =============================================================================
# 完成
# =============================================================================
echo "🎉 记忆系统设置完成!"
echo ""
echo "📊 系统概览:"
echo "   • 当前月文件: memory/current/"
echo "   • 近3个月文件: memory/recent/"
echo "   • 年度摘要: memory/yearly/"
echo "   • 历史归档: memory/archive/"
echo ""
echo "🔍 搜索工具:"
echo "   $SCRIPTS_DIR/memory-search.sh <关键词>"
echo ""
echo "📜 查看日志:"
echo "   tail -f /Users/sky/.openclaw/workspace/memory/archive.log"
echo ""
echo "_设置时间: $(date '+%Y-%m-%d %H:%M:%S')_"
