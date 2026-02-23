#!/bin/bash
# =============================================================================
# 性能监控脚本 - Memory System Performance Monitor
# 功能:
#   1. 监控记忆系统存储使用情况
#   2. 检查索引健康状态
#   3. 生成性能报告
#   4. 告警异常状态
# =============================================================================

set -e

# 配置
MEMORY_DIR="/Users/sky/.openclaw/workspace/memory"
CRITICAL_DIR="/Users/sky/.openclaw/workspace"
REPORT_FILE="$MEMORY_DIR/performance-report.json"
LOG_FILE="$MEMORY_DIR/performance.log"
ALERT_THRESHOLD_SIZE=104857600  # 100MB 告警阈值
ALERT_THRESHOLD_FILES=100       # 100个文件告警阈值

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🎩 贾维斯记忆系统性能监控${NC}"
echo "=========================="
echo ""

# =============================================================================
# 收集统计数据
# =============================================================================

echo "📊 正在收集统计数据..."

# 时间戳
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

# 各目录统计
collect_stats() {
    local dir="$1"
    local name="$2"
    
    if [ ! -d "$dir" ]; then
        echo "{\"name\":\"$name\",\"exists\":false}"
        return
    fi
    
    local file_count=$(find "$dir" -type f -name "*.md" 2>/dev/null | wc -l)
    local total_size=$(find "$dir" -type f -name "*.md" -exec stat -f%z {} + 2>/dev/null | awk '{sum+=$1} END {print sum}' || echo "0")
    local last_modified=$(find "$dir" -type f -name "*.md" -printf '%T@\n' 2>/dev/null | sort -n | tail -1 | cut -d. -f1 || echo "0")
    
    if [ "$last_modified" = "0" ]; then
        last_modified="null"
    else
        last_modified="\"$(date -r "$last_modified" -u +"%Y-%m-%dT%H:%M:%SZ" 2>/dev/null || date -d "@$last_modified" -u +"%Y-%m-%dT%H:%M:%SZ")\""
    fi
    
    echo "{\"name\":\"$name\",\"exists\":true,\"fileCount\":$file_count,\"totalSize\":$total_size,\"lastModified\":$last_modified}"
}

# 收集各层级统计
CRITICAL_STATS=$(collect_stats "$CRITICAL_DIR" "critical")
CURRENT_STATS=$(collect_stats "$MEMORY_DIR/current" "current")
RECENT_STATS=$(collect_stats "$MEMORY_DIR/recent" "recent")
YEARLY_STATS=$(collect_stats "$MEMORY_DIR/yearly" "yearly")
ARCHIVE_STATS=$(collect_stats "$MEMORY_DIR/archive" "archive")

# SQLite索引统计
SQLITE_SIZE=0
SQLITE_FILES=0
if [ -f "$HOME/.openclaw/memory/main.sqlite" ]; then
    SQLITE_SIZE=$(stat -f%z "$HOME/.openclaw/memory/main.sqlite" 2>/dev/null || stat -c%s "$HOME/.openclaw/memory/main.sqlite" 2>/dev/null || echo "0")
    SQLITE_FILES=$(sqlite3 "$HOME/.openclaw/memory/main.sqlite" "SELECT COUNT(*) FROM files;" 2>/dev/null || echo "0")
fi

# =============================================================================
# 健康检查
# =============================================================================

echo "🏥 正在执行健康检查..."

ALERTS=""
HEALTH_STATUS="healthy"

# 检查索引状态
if [ "$SQLITE_FILES" -eq 0 ]; then
    ALERTS="${ALERTS}警告: 记忆索引为空 (0 files); "
    HEALTH_STATUS="warning"
fi

# 检查current目录大小
CURRENT_SIZE=$(echo "$CURRENT_STATS" | grep -o '"totalSize":[0-9]*' | cut -d: -f2)
if [ "${CURRENT_SIZE:-0}" -gt "$ALERT_THRESHOLD_SIZE" ]; then
    ALERTS="${ALERTS}警告: current/ 目录超过100MB; "
    HEALTH_STATUS="warning"
fi

# 检查current目录文件数
CURRENT_COUNT=$(echo "$CURRENT_STATS" | grep -o '"fileCount":[0-9]*' | cut -d: -f2)
if [ "${CURRENT_COUNT:-0}" -gt "$ALERT_THRESHOLD_FILES" ]; then
    ALERTS="${ALERTS}警告: current/ 文件数超过100个，需要归档; "
    HEALTH_STATUS="warning"
fi

# 检查归档目录是否存在
if [ ! -d "$MEMORY_DIR/archive" ]; then
    ALERTS="${ALERTS}错误: archive/ 目录不存在; "
    HEALTH_STATUS="error"
fi

# 如果没有告警，显示正常
if [ -z "$ALERTS" ]; then
    ALERTS="系统运行正常"
fi

# =============================================================================
# 生成JSON报告
# =============================================================================

echo "📝 正在生成报告..."

cat > "$REPORT_FILE" << EOF
{
  "timestamp": "$TIMESTAMP",
  "healthStatus": "$HEALTH_STATUS",
  "alerts": "$ALERTS",
  "directories": {
    "critical": $CRITICAL_STATS,
    "current": $CURRENT_STATS,
    "recent": $RECENT_STATS,
    "yearly": $YEARLY_STATS,
    "archive": $ARCHIVE_STATS
  },
  "index": {
    "sqliteSize": $SQLITE_SIZE,
    "indexedFiles": $SQLITE_FILES,
    "indexHealthy": $(if [ "$SQLITE_FILES" -gt 0 ]; then echo "true"; else echo "false"; fi)
  },
  "recommendations": []
}
EOF

# 添加建议
RECOMMENDATIONS=""

if [ "$SQLITE_FILES" -eq 0 ]; then
    RECOMMENDATIONS="$RECOMMENDATIONS,\"重建记忆索引: openclaw memory index --force\""
fi

if [ "${CURRENT_COUNT:-0}" -gt 30 ]; then
    RECOMMENDATIONS="$RECOMMENDATIONS,\"建议执行月度归档: ./scripts/archive-monthly.sh\""
fi

if [ -n "$RECOMMENDATIONS" ]; then
    # 移除开头的逗号
    RECOMMENDATIONS="${RECOMMENDATIONS#,}"
    # 更新JSON
    python3 -c "
import json
with open('$REPORT_FILE', 'r') as f:
    data = json.load(f)
data['recommendations'] = [$RECOMMENDATIONS]
with open('$REPORT_FILE', 'w') as f:
    json.dump(data, f, indent=2)
" 2>/dev/null || echo "提示: 安装python3以获得更好的JSON处理"
fi

# =============================================================================
# 记录日志
# =============================================================================

echo "$(date '+%Y-%m-%d %H:%M:%S') - Health: $HEALTH_STATUS - $ALERTS" >> "$LOG_FILE"

# =============================================================================
# 输出报告
# =============================================================================

echo ""
echo "=========================="
echo ""

# 健康状态颜色
case $HEALTH_STATUS in
    healthy)
        echo -e "${GREEN}✅ 健康状态: 正常${NC}"
        ;;
    warning)
        echo -e "${YELLOW}⚠️  健康状态: 警告${NC}"
        ;;
    error)
        echo -e "${RED}❌ 健康状态: 错误${NC}"
        ;;
esac

echo ""
echo "📊 存储统计:"
echo "------------------------------"

# 解析并显示统计
show_stats() {
    local stats="$1"
    local name="$2"
    local exists=$(echo "$stats" | grep -o '"exists":[^,}]*' | cut -d: -f2)
    
    if [ "$exists" = "true" ]; then
        local count=$(echo "$stats" | grep -o '"fileCount":[0-9]*' | cut -d: -f2)
        local size=$(echo "$stats" | grep -o '"totalSize":[0-9]*' | cut -d: -f2)
        # 修复：处理空值或0值
        if [ -z "$size" ] || [ "$size" = "0" ]; then
            size=0
            local size_mb="0.00"
        else
            local size_mb=$(echo "scale=2; $size / 1024 / 1024" | bc 2>/dev/null || echo "0.00")
        fi
        printf "  %-10s: %3d 个文件, %6s MB\n" "$name" "$count" "$size_mb"
    else
        echo "  $name: 目录不存在"
    fi
}

show_stats "$CRITICAL_STATS" "CRITICAL"
show_stats "$CURRENT_STATS" "CURRENT"
show_stats "$RECENT_STATS" "RECENT"
show_stats "$YEARLY_STATS" "YEARLY"
show_stats "$ARCHIVE_STATS" "ARCHIVE"

echo ""
echo "🔍 索引状态:"
echo "------------------------------"
echo "  SQLite大小: $(echo "scale=2; $SQLITE_SIZE / 1024" | bc 2>/dev/null || echo "$(($SQLITE_SIZE / 1024))") KB"
echo "  索引文件数: $SQLITE_FILES"
if [ "$SQLITE_FILES" -gt 0 ]; then
    echo -e "  ${GREEN}索引状态: 正常${NC}"
else
    echo -e "  ${YELLOW}索引状态: 空 (需要重建)${NC}"
fi

echo ""
echo "🚨 告警信息:"
echo "------------------------------"
echo "  $ALERTS"

echo ""
echo "💡 建议操作:"
echo "------------------------------"
if [ -n "$RECOMMENDATIONS" ]; then
    echo "$RECOMMENDATIONS" | tr ',' '\n' | sed 's/"//g' | sed 's/^/  • /'
else
    echo "  • 系统运行良好，无需特别操作"
    echo "  • 建议每周运行一次性能检查"
fi

echo ""
echo "📄 详细报告: $REPORT_FILE"
echo "📝 日志文件: $LOG_FILE"
echo ""
echo "=========================="
