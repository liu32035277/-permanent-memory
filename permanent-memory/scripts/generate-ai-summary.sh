#!/bin/bash
# =============================================================================
# AI月度总结生成脚本 - AI Monthly Summary Generator
# 功能:
#   1. 读取当月所有记忆文件
#   2. 使用AI分析提取关键信息
#   3. 生成分层摘要（核心事件、技术成果、决策记录）
#   4. 更新到年度总结
# =============================================================================

set -e

# 配置
MEMORY_DIR="/Users/sky/.openclaw/workspace/memory"
YEARLY_DIR="$MEMORY_DIR/yearly"
CURRENT_DIR="$MEMORY_DIR/current"
RECENT_DIR="$MEMORY_DIR/recent"
LOG_FILE="$MEMORY_DIR/ai-summary.log"

# 获取日期信息
CURRENT_YEAR=$(date +%Y)
CURRENT_MONTH=$(date +%m)
TARGET_MONTH="${CURRENT_YEAR}-${CURRENT_MONTH}"

# 如果指定了参数，使用指定月份
if [ -n "$1" ]; then
    TARGET_MONTH="$1"
    CURRENT_YEAR=$(echo "$TARGET_MONTH" | cut -d'-' -f1)
    CURRENT_MONTH=$(echo "$TARGET_MONTH" | cut -d'-' -f2)
fi

echo "========================================" >> "$LOG_FILE"
echo "AI月度总结生成: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
echo "处理月份: $TARGET_MONTH" >> "$LOG_FILE"

# 确定源目录
if [ "$TARGET_MONTH" = "$(date +%Y-%m)" ]; then
    SOURCE_DIR="$CURRENT_DIR"
else
    SOURCE_DIR="$RECENT_DIR/$TARGET_MONTH"
fi

if [ ! -d "$SOURCE_DIR" ]; then
    echo "❌ 错误: 未找到目录 $SOURCE_DIR" >> "$LOG_FILE"
    exit 1
fi

# =============================================================================
# 步骤1: 收集当月所有内容
# =============================================================================
echo "[步骤1] 收集当月记忆文件..." >> "$LOG_FILE"

CONTENT_FILE=$(mktemp)
echo "# ${TARGET_MONTH} 月度原始内容汇总" > "$CONTENT_FILE"
echo "" >> "$CONTENT_FILE"
echo "生成时间: $(date '+%Y-%m-%d %H:%M:%S')" >> "$CONTENT_FILE"
echo "" >> "$CONTENT_FILE"
echo "---" >> "$CONTENT_FILE"
echo "" >> "$CONTENT_FILE"

file_count=0
total_size=0

for file in "$SOURCE_DIR"/"${TARGET_MONTH}"-*.md; do
    if [ -f "$file" ] && [[ ! "$file" == *"-summary.md" ]]; then
        filename=$(basename "$file")
        filesize=$(stat -f%z "$file" 2>/dev/null || stat -c%s "$file" 2>/dev/null || echo "0")
        
        echo "## $filename" >> "$CONTENT_FILE"
        echo "" >> "$CONTENT_FILE"
        cat "$file" >> "$CONTENT_FILE"
        echo "" >> "$CONTENT_FILE"
        echo "---" >> "$CONTENT_FILE"
        echo "" >> "$CONTENT_FILE"
        
        ((file_count++))
        total_size=$((total_size + filesize))
        
        echo "  读取: $filename (${filesize} bytes)" >> "$LOG_FILE"
    fi
done

echo "  共收集 $file_count 个文件，总计 ${total_size} bytes" >> "$LOG_FILE"

# =============================================================================
# 步骤2: 生成AI摘要模板
# =============================================================================
echo "[步骤2] 生成月度摘要..." >> "$LOG_FILE"

SUMMARY_FILE="$SOURCE_DIR/${TARGET_MONTH}-ai-summary.md"

cat > "$SUMMARY_FILE" << EOF
# ${TARGET_MONTH} 月度AI摘要

**生成时间**: $(date '+%Y-%m-%d %H:%M:%S')  
**源文件数**: $file_count  
**总内容量**: $(echo "scale=2; $total_size / 1024" | bc 2>/dev/null || echo "$(($total_size / 1024))") KB

---

## 📊 本月概览

### 统计信息
- **记录天数**: $file_count
- **活跃程度**: $(if [ $file_count -gt 20 ]; then echo "🔥 极高"; elif [ $file_count -gt 10 ]; then echo "📈 高"; elif [ $file_count -gt 5 ]; then echo "📊 中等"; else echo "📉 低"; fi)
- **主要话题**: 待分析

---

## 🎯 核心事件

### 重要决策
<!-- 从以下内容中提取重要决策 -->
- [待AI分析填充]

### 系统变更
<!-- 记录配置变更、架构调整 -->
- [待AI分析填充]

### 关键成果
<!-- 技术突破、问题解决 -->
- [待AI分析填充]

---

## 💻 技术成果

### 完成的项目
- [待AI分析填充]

### 优化的系统
- [待AI分析填充]

### 新增的功能
- [待AI分析填充]

---

## 📚 知识积累

### 新学习的技能
- [待AI分析填充]

### 重要的经验教训
- [待AI分析填充]

### 最佳实践更新
- [待AI分析填充]

---

## 🔮 下月计划

### 待办事项
- [待AI分析填充]

### 预期目标
- [待AI分析填充]

---

## 📝 详细记录索引

EOF

# 添加文件索引
for file in "$SOURCE_DIR"/"${TARGET_MONTH}"-*.md; do
    if [ -f "$file" ] && [[ ! "$file" == *"-summary.md" ]]; then
        filename=$(basename "$file")
        # 提取文件的第一行作为标题
        title=$(head -1 "$file" | sed 's/^#* *//' | cut -c1-50)
        echo "- [$filename]($filename) - $title" >> "$SUMMARY_FILE"
    fi
done

cat >> "$SUMMARY_FILE" << EOF

---

## 🔍 原始内容

<details>
<summary>点击查看本月所有原始内容（用于AI分析）</summary>

EOF

# 嵌入原始内容（截断以避免文件过大）
if [ $total_size -lt 50000 ]; then
    cat "$CONTENT_FILE" >> "$SUMMARY_FILE"
else
    echo "_内容过多，请查看源文件_" >> "$SUMMARY_FILE"
    echo "" >> "$SUMMARY_FILE"
    echo "源文件位置: ${SOURCE_DIR}/" >> "$SUMMARY_FILE"
fi

cat >> "$SUMMARY_FILE" << EOF

</details>

---

_本摘要由贾维斯自动生成，AI分析部分需要手动补充或运行AI分析脚本_  
_生成时间: $(date '+%Y-%m-%d %H:%M:%S')_
EOF

# 清理临时文件
rm "$CONTENT_FILE"

echo "  AI摘要模板已生成: $SUMMARY_FILE" >> "$LOG_FILE"

# =============================================================================
# 步骤3: 更新年度总结
# =============================================================================
echo "[步骤3] 更新年度总结..." >> "$LOG_FILE"

YEARLY_FILE="$YEARLY_DIR/${CURRENT_YEAR}-summary.md"

if [ -f "$YEARLY_FILE" ]; then
    # 检查是否已有该月记录
    if ! grep -q "${TARGET_MONTH}月" "$YEARLY_FILE"; then
        # 在月度记录部分添加链接
        sed -i '' '/## 📝 月度详细记录/a\
\
### '${TARGET_MONTH}'月\
- [AI摘要]('${SOURCE_DIR#${MEMORY_DIR}/}'/'${TARGET_MONTH}'-ai-summary.md)\
- [原始记录目录]('${SOURCE_DIR#${MEMORY_DIR}/}'/)' "$YEARLY_FILE"
        
        echo "  年度总结已更新" >> "$LOG_FILE"
    fi
fi

# =============================================================================
# 完成
# =============================================================================
echo "AI月度总结生成完成: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
echo "========================================" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

# 输出简洁报告
echo "✅ AI月度总结生成完成"
echo "   - 处理月份: $TARGET_MONTH"
echo "   - 源文件数: $file_count"
echo "   - 生成文件: ${TARGET_MONTH}-ai-summary.md"
echo "   - 日志: $LOG_FILE"
echo ""
echo "💡 提示: 请打开生成的文件，查看并补充AI分析部分"
