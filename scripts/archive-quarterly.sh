#!/bin/bash
# =============================================================================
# 季度归档脚本 - Memory Quarterly Archive Script
# 执行时间: 每季度第一天 00:00 (1月1日, 4月1日, 7月1日, 10月1日)
# 功能:
#   1. 压缩 recent/ 中超过3个月的目录
#   2. 生成季度摘要
#   3. 更新年度总结中的季度概览
# =============================================================================

set -e

# 配置
MEMORY_DIR="/Users/sky/.openclaw/workspace/memory"
RECENT_DIR="$MEMORY_DIR/recent"
ARCHIVE_DIR="$MEMORY_DIR/archive"
YEARLY_DIR="$MEMORY_DIR/yearly"
LOG_FILE="$MEMORY_DIR/archive.log"

# 获取当前季度信息
CURRENT_YEAR=$(date +%Y)
CURRENT_MONTH=$(date +%m)
CURRENT_QUARTER=$(( (CURRENT_MONTH - 1) / 3 + 1 ))

# 上季度
LAST_QUARTER=$(( CURRENT_QUARTER - 1 ))
LAST_QUARTER_YEAR=$CURRENT_YEAR
if [ $LAST_QUARTER -eq 0 ]; then
    LAST_QUARTER=4
    LAST_QUARTER_YEAR=$(( CURRENT_YEAR - 1 ))
fi

echo "========================================" >> "$LOG_FILE"
echo "季度归档开始: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
echo "处理季度: ${LAST_QUARTER_YEAR}-Q${LAST_QUARTER}" >> "$LOG_FILE"

# =============================================================================
# 步骤1: 识别上季度的月份
# =============================================================================
echo "[步骤1] 识别上季度月份..." >> "$LOG_FILE"

case $LAST_QUARTER in
    1) MONTHS=("01" "02" "03") ;;
    2) MONTHS=("04" "05" "06") ;;
    3) MONTHS=("07" "08" "09") ;;
    4) MONTHS=("10" "11" "12") ;;
esac

echo "  上季度月份: ${MONTHS[@]}" >> "$LOG_FILE"

# =============================================================================
# 步骤2: 压缩上季度所有月份
# =============================================================================
echo "[步骤2] 压缩季度归档..." >> "$LOG_FILE"

QUARTER_ZIP="$ARCHIVE_DIR/${LAST_QUARTER_YEAR}-Q${LAST_QUARTER}.zip"
TEMP_DIR=$(mktemp -d)

archived_count=0
for month in "${MONTHS[@]}"; do
    month_dir="$RECENT_DIR/${LAST_QUARTER_YEAR}-${month}"
    if [ -d "$month_dir" ]; then
        cp -r "$month_dir" "$TEMP_DIR/"
        echo "  添加: ${LAST_QUARTER_YEAR}-${month}" >> "$LOG_FILE"
        ((archived_count++))
    fi
done

if [ $archived_count -gt 0 ]; then
    cd "$TEMP_DIR"
    zip -r "$QUARTER_ZIP" . >> "$LOG_FILE" 2>&1
    echo "  季度归档已创建: $QUARTER_ZIP" >> "$LOG_FILE"
    
    # 删除已归档的原始目录
    for month in "${MONTHS[@]}"; do
        month_dir="$RECENT_DIR/${LAST_QUARTER_YEAR}-${month}"
        if [ -d "$month_dir" ]; then
            rm -rf "$month_dir"
            echo "  删除: ${LAST_QUARTER_YEAR}-${month}" >> "$LOG_FILE"
        fi
    done
else
    echo "  无可归档月份" >> "$LOG_FILE"
fi

# 清理临时目录
rm -rf "$TEMP_DIR"

# =============================================================================
# 步骤3: 生成季度摘要
# =============================================================================
echo "[步骤3] 生成季度摘要..." >> "$LOG_FILE"

QUARTER_SUMMARY="$ARCHIVE_DIR/${LAST_QUARTER_YEAR}-Q${LAST_QUARTER}-summary.md"

cat > "$QUARTER_SUMMARY" << EOF
# ${LAST_QUARTER_YEAR}年第${LAST_QUARTER}季度 记忆摘要

**生成时间**: $(date '+%Y-%m-%d %H:%M:%S')  
**归档月份**: ${archived_count} 个  
**归档文件**: ${LAST_QUARTER_YEAR}-Q${LAST_QUARTER}.zip

## 📦 包含月份

EOF

for month in "${MONTHS[@]}"; do
    month_dir="${LAST_QUARTER_YEAR}-${month}"
    echo "- ${month_dir}/" >> "$QUARTER_SUMMARY"
done

cat >> "$QUARTER_SUMMARY" << EOF

## 📊 存储统计

- 季度归档大小: $(du -h "$QUARTER_ZIP" 2>/dev/null | cut -f1 || echo "N/A")
- 平均每月文件: 待统计

---
_自动生成 by 贾维斯_
EOF

echo "  季度摘要已生成: $QUARTER_SUMMARY" >> "$LOG_FILE"

# =============================================================================
# 步骤4: 更新年度总结
# =============================================================================
echo "[步骤4] 更新年度总结..." >> "$LOG_FILE"

YEARLY_FILE="$YEARLY_DIR/${LAST_QUARTER_YEAR}-summary.md"

if [ -f "$YEARLY_FILE" ]; then
    # 检查是否已有季度概览部分
    if ! grep -q "## 季度概览" "$YEARLY_FILE"; then
        echo "" >> "$YEARLY_FILE"
        echo "## 季度概览" >> "$YEARLY_FILE"
        echo "" >> "$YEARLY_FILE"
    fi
    
    # 在季度概览部分追加本季度
    sed -i '' '/## 季度概览/a\
\
### Q'"$LAST_QUARTER"'\
- 归档月份: '"$archived_count"' 个\
- 归档文件: ['"${LAST_QUARTER_YEAR}"'-Q'"$LAST_QUARTER"'.zip](archive/'"${LAST_QUARTER_YEAR}"'-Q'"$LAST_QUARTER"'.zip)\
- [季度详情](archive/'"${LAST_QUARTER_YEAR}"'-Q'"$LAST_QUARTER"'-summary.md)' "$YEARLY_FILE"
    
    echo "  年度总结已更新" >> "$LOG_FILE"
fi

# =============================================================================
# 完成
# =============================================================================
echo "季度归档完成: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# 输出简洁报告
echo "✅ 季度归档完成"
echo "   - 归档月份: $archived_count"
echo "   - 季度文件: ${LAST_QUARTER_YEAR}-Q${LAST_QUARTER}.zip"
echo "   - 日志: $LOG_FILE"
