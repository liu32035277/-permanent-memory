#!/bin/bash
# =============================================================================
# 智能搜索脚本 - Memory Smart Search Script
# 功能:
#   1. 按优先级搜索记忆文件
#   2. 支持关键词和时间范围
#   3. 自动解压 archive/ 中的文件进行搜索
#   4. 生成搜索结果摘要
# =============================================================================

# 配置
MEMORY_DIR="/Users/sky/.openclaw/workspace/memory"
CRITICAL_DIR="/Users/sky/.openclaw/workspace"
CURRENT_DIR="$MEMORY_DIR/current"
RECENT_DIR="$MEMORY_DIR/recent"
YEARLY_DIR="$MEMORY_DIR/yearly"
ARCHIVE_DIR="$MEMORY_DIR/archive"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 使用说明
usage() {
    echo "Usage: $0 [OPTIONS] <keyword>"
    echo ""
    echo "Options:"
    echo "  -h, --help          显示帮助"
    echo "  -l, --level LEVEL   搜索层级 (all|critical|current|recent|yearly|archive)"
    echo "  -d, --date DATE     指定日期范围 (YYYY-MM 或 YYYY-MM-DD)"
    echo "  -m, --max N         最大结果数量 (默认: 20)"
    echo ""
    echo "示例:"
    echo "  $0 交易              # 搜索所有层级中包含'交易'的内容"
    echo "  $0 -l current 交易   # 只在 current/ 中搜索"
    echo "  $0 -d 2026-02 交易   # 搜索2026年2月的内容"
    echo ""
}

# 默认参数
SEARCH_LEVEL="all"
SEARCH_DATE=""
MAX_RESULTS=20
KEYWORD=""

# 解析参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            usage
            exit 0
            ;;
        -l|--level)
            SEARCH_LEVEL="$2"
            shift 2
            ;;
        -d|--date)
            SEARCH_DATE="$2"
            shift 2
            ;;
        -m|--max)
            MAX_RESULTS="$2"
            shift 2
            ;;
        *)
            KEYWORD="$1"
            shift
            ;;
    esac
done

# 检查关键词
if [ -z "$KEYWORD" ]; then
    echo -e "${RED}错误: 请提供搜索关键词${NC}"
    usage
    exit 1
fi

echo -e "${BLUE}🔍 搜索: '$KEYWORD'${NC}"
echo -e "${BLUE}   层级: $SEARCH_LEVEL${NC}"
[ -n "$SEARCH_DATE" ] && echo -e "${BLUE}   日期: $SEARCH_DATE${NC}"
echo ""

# 搜索结果计数
TOTAL_RESULTS=0

# =============================================================================
# 搜索函数
# =============================================================================

search_directory() {
    local dir="$1"
    local label="$2"
    local color="$3"
    local max="$4"
    
    if [ ! -d "$dir" ]; then
        return
    fi
    
    local count=0
    local results=""
    
    # 根据日期过滤
    if [ -n "$SEARCH_DATE" ]; then
        results=$(grep -r -l "$KEYWORD" "$dir" --include="*.md" 2>/dev/null | grep "$SEARCH_DATE" | head -n "$max")
    else
        results=$(grep -r -l "$KEYWORD" "$dir" --include="*.md" 2>/dev/null | head -n "$max")
    fi
    
    if [ -n "$results" ]; then
        echo -e "${color}📁 $label${NC}"
        while IFS= read -r file; do
            if [ -f "$file" ]; then
                filename=$(basename "$file")
                echo "   📄 $filename"
                # 显示匹配内容的上下文
                grep -n -C 2 "$KEYWORD" "$file" 2>/dev/null | head -6 | sed 's/^/      /'
                echo ""
                ((count++))
                ((TOTAL_RESULTS++))
            fi
        done <<< "$results"
        
        echo -e "   ${GREEN}找到 $count 个结果${NC}"
        echo ""
    fi
}

# =============================================================================
# 按优先级搜索
# =============================================================================

# 第1层: CRITICAL (最重要)
if [[ "$SEARCH_LEVEL" == "all" || "$SEARCH_LEVEL" == "critical" ]]; then
    search_directory "$CRITICAL_DIR" "核心记忆 (CRITICAL)" "$RED" "$MAX_RESULTS"
fi

# 第2层: CURRENT (当前月)
if [[ "$SEARCH_LEVEL" == "all" || "$SEARCH_LEVEL" == "current" ]]; then
    search_directory "$CURRENT_DIR" "当前月 (CURRENT)" "$YELLOW" "$MAX_RESULTS"
fi

# 第3层: RECENT (近3个月)
if [[ "$SEARCH_LEVEL" == "all" || "$SEARCH_LEVEL" == "recent" ]]; then
    if [ -d "$RECENT_DIR" ]; then
        echo -e "${YELLOW}📁 近3个月 (RECENT)${NC}"
        for month_dir in "$RECENT_DIR"/[0-9][0-9][0-9][0-9]-[0-9][0-9]; do
            if [ -d "$month_dir" ]; then
                month_name=$(basename "$month_dir")
                search_directory "$month_dir" "  └─ $month_name" "$YELLOW" "$MAX_RESULTS"
            fi
        done
    fi
fi

# 第4层: YEARLY (年度摘要)
if [[ "$SEARCH_LEVEL" == "all" || "$SEARCH_LEVEL" == "yearly" ]]; then
    search_directory "$YEARLY_DIR" "年度摘要 (YEARLY)" "$BLUE" "$MAX_RESULTS"
fi

# 第5层: ARCHIVE (历史归档) - 需要解压
if [[ "$SEARCH_LEVEL" == "all" || "$SEARCH_LEVEL" == "archive" ]]; then
    if [ -d "$ARCHIVE_DIR" ]; then
        echo -e "${BLUE}📁 历史归档 (ARCHIVE)${NC}"
        echo -e "   ${YELLOW}⚠️  注意: 归档文件需要解压后搜索${NC}"
        
        # 列出可能包含关键词的归档文件
        for zipfile in "$ARCHIVE_DIR"/*.zip; do
            if [ -f "$zipfile" ]; then
                filename=$(basename "$zipfile")
                # 检查zip文件名是否匹配日期
                if [ -z "$SEARCH_DATE" ] || [[ "$filename" == *"$SEARCH_DATE"* ]]; then
                    echo "   📦 $filename"
                    echo "      使用: unzip -l \"$zipfile\" | grep \"$SEARCH_DATE\""
                fi
            fi
        done
        echo ""
    fi
fi

# =============================================================================
# 总结
# =============================================================================

echo -e "${BLUE}========================================${NC}"
if [ $TOTAL_RESULTS -eq 0 ]; then
    echo -e "${YELLOW}⚠️  未找到包含 '$KEYWORD' 的结果${NC}"
else
    echo -e "${GREEN}✅ 共找到 $TOTAL_RESULTS 个结果${NC}"
fi
echo -e "${BLUE}========================================${NC}"
