#!/bin/bash
# =============================================================================
# 月度归档脚本 - Memory Monthly Archive Script
# 执行时间: 每月1日 00:00 (通过 cron 设置)
# 功能: 
#   1. 将上月的文件从 current/ 移动到 recent/YYYY-MM/
#   2. 生成月度摘要
#   3. 更新年度总结
#   4. 清理超过3个月的 recent/ 文件到 archive/
# =============================================================================

set -e  # 遇到错误立即退出

# 配置
MEMORY_DIR="/Users/sky/.openclaw/workspace/memory"
YEARLY_DIR="$MEMORY_DIR/yearly"
CURRENT_DIR="$MEMORY_DIR/current"
RECENT_DIR="$MEMORY_DIR/recent"
ARCHIVE_DIR="$MEMORY_DIR/archive"
LOG_FILE="$MEMORY_DIR/archive.log"

# 获取当前和上月的日期信息
CURRENT_YEAR=$(date +%Y)
CURRENT_MONTH=$(date +%m)
LAST_MONTH=$(date -v-1m +%m 2>/dev/null || date -d "last month" +%m)
LAST_MONTH_YEAR=$(date -v-1m +%Y 2>/dev/null || date -d "last month" +%Y)

echo "========================================" >> "$LOG_FILE"
echo "归档开始: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
echo "处理月份: ${LAST_MONTH_YEAR}-${LAST_MONTH}" >> "$LOG_FILE"

# =============================================================================
# 步骤1: 移动上月文件从 current/ 到 recent/
# =============================================================================
echo "[步骤1] 移动上月文件..." >> "$LOG_FILE"

LAST_MONTH_DIR="$RECENT_DIR/${LAST_MONTH_YEAR}-${LAST_MONTH}"
mkdir -p "$LAST_MONTH_DIR"

# 查找上月的所有文件 (格式: YYYY-MM-*.md)
FILES_MOVED=0
for file in "$CURRENT_DIR"/"${LAST_MONTH_YEAR}-${LAST_MONTH}"-*.md; do
    if [ -f "$file" ]; then
        filename=$(basename "$file")
        mv "$file" "$LAST_MONTH_DIR/"
        echo "  移动: $filename -> recent/${LAST_MONTH_YEAR}-${LAST_MONTH}/" >> "$LOG_FILE"
        ((FILES_MOVED++))
    fi
done

echo "  共移动 $FILES_MOVED 个文件" >> "$LOG_FILE"

# =============================================================================
# 步骤2: 生成月度摘要
# =============================================================================
echo "[步骤2] 生成月度摘要..." >> "$LOG_FILE"

MONTHLY_SUMMARY="$LAST_MONTH_DIR/${LAST_MONTH_YEAR}-${LAST_MONTH}-summary.md"

cat > "$MONTHLY_SUMMARY" << EOF
# ${LAST_MONTH_YEAR}年${LAST_MONTH}月 记忆摘要

**生成时间**: $(date '+%Y-%m-%d %H:%M:%S')  
**文件数量**: $FILES_MOVED

## 📁 本月文件列表

EOF

# 列出本月所有文件
for file in "$LAST_MONTH_DIR"/"${LAST_MONTH_YEAR}-${LAST_MONTH}"-*.md; do
    if [ -f "$file" ] && [[ ! "$file" == *"-summary.md" ]]; then
        filename=$(basename "$file")
        filesize=$(du -h "$file" | cut -f1)
        echo "- $filename ($filesize)" >> "$MONTHLY_SUMMARY"
    fi
done

echo "" >> "$MONTHLY_SUMMARY"
echo "---" >> "$MONTHLY_SUMMARY"
echo "_自动生成 by 贾维斯_" >> "$MONTHLY_SUMMARY"

echo "  月度摘要已生成: $MONTHLY_SUMMARY" >> "$LOG_FILE"

# =============================================================================
# 步骤3: 更新年度总结 (追加本月要点)
# =============================================================================
echo "[步骤3] 更新年度总结..." >> "$LOG_FILE"

YEARLY_FILE="$YEARLY_DIR/${LAST_MONTH_YEAR}-summary.md"

# 如果年度总结文件存在，追加本月要点
if [ -f "$YEARLY_FILE" ]; then
    echo "" >> "$YEARLY_FILE"
    echo "### ${LAST_MONTH_YEAR}年${LAST_MONTH}月" >> "$YEARLY_FILE"
    echo "- 记录文件: $FILES_MOVED 个" >> "$YEARLY_FILE"
    echo "- 归档目录: recent/${LAST_MONTH_YEAR}-${LAST_MONTH}/" >> "$YEARLY_FILE"
    echo "- [月度详情](recent/${LAST_MONTH_YEAR}-${LAST_MONTH}/${LAST_MONTH_YEAR}-${LAST_MONTH}-summary.md)" >> "$YEARLY_FILE"
    echo "  年度总结已更新" >> "$LOG_FILE"
fi

# =============================================================================
# 步骤4: 清理超过3个月的 recent/ 文件
# =============================================================================
echo "[步骤4] 清理超过3个月的文件..." >> "$LOG_FILE"

# 计算3个月前的日期
THREE_MONTHS_AGO=$(date -v-3m +%Y-%m 2>/dev/null || date -d "3 months ago" +%Y-%m)

cleaned_count=0
for dir in "$RECENT_DIR"/[0-9][0-9][0-9][0-9]-[0-9][0-9]; do
    if [ -d "$dir" ]; then
        dirname=$(basename "$dir")
        # 如果目录日期早于3个月前
        if [[ "$dirname" < "$THREE_MONTHS_AGO" ]]; then
            # 压缩到 archive/
            archive_name="${dirname}.zip"
            cd "$RECENT_DIR"
            zip -r "$ARCHIVE_DIR/$archive_name" "$dirname" >> "$LOG_FILE" 2>&1
            rm -rf "$dir"
            echo "  归档并删除: $dirname -> archive/$archive_name" >> "$LOG_FILE"
            ((cleaned_count++))
        fi
    fi
done

echo "  共清理 $cleaned_count 个旧目录" >> "$LOG_FILE"

# =============================================================================
# 完成
# =============================================================================
echo "归档完成: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# 输出简洁报告
echo "✅ 月度归档完成"
echo "   - 移动文件: $FILES_MOVED"
echo "   - 清理旧目录: $cleaned_count"
echo "   - 日志: $LOG_FILE"
