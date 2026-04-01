#!/bin/bash

# 获取本周 git 提交记录的脚本
# 用法: ./get_git_commits.sh [repo_path] [start_date] [end_date]
# 参数:
#   repo_path: git 仓库路径，默认为当前目录
#   start_date: 开始日期，格式 YYYY-MM-DD，默认为本周一
#   end_date: 结束日期，格式 YYYY-MM-DD，默认为今天

REPO_PATH="${1:-.}"
START_DATE="$2"
END_DATE="$3"

# 切换到仓库目录
cd "$REPO_PATH" 2>/dev/null || {
    echo "错误: 无法访问目录 $REPO_PATH"
    exit 1
}

# 检查是否是 git 仓库
if [ ! -d ".git" ]; then
    echo "错误: $REPO_PATH 不是 git 仓库"
    exit 1
}

# 获取当前用户名
AUTHOR=$(git config user.name 2>/dev/null)

# 如果没有指定开始日期，计算本周一
if [ -z "$START_DATE" ]; then
    # macOS 兼容的获取本周一日期
    if date -v+1d >/dev/null 2>&1; then
        # macOS
        START_DATE=$(date -v-Mon "+%Y-%m-%d")
    else
        # Linux
        START_DATE=$(date -d "last monday" "+%Y-%m-%d" 2>/dev/null || date -d "monday" "+%Y-%m-%d")
    fi
fi

# 如果没有指定结束日期，使用今天
if [ -z "$END_DATE" ]; then
    END_DATE=$(date "+%Y-%m-%d")
fi

# 获取 git 日志
# 格式: 日期 | 提交信息
LOG_FORMAT="%ad | %s"

echo "=== Git 提交记录 ==="
echo "时间范围: $START_DATE ~ $END_DATE"
if [ -n "$AUTHOR" ]; then
    echo "作者: $AUTHOR"
fi
echo ""

# 获取提交记录
if [ -n "$AUTHOR" ]; then
    COMMITS=$(git log --author="$AUTHOR" --since="$START_DATE 00:00:00" --until="$END_DATE 23:59:59" --pretty=format:"$LOG_FORMAT" --date=short 2>/dev/null)
else
    COMMITS=$(git log --since="$START_DATE 00:00:00" --until="$END_DATE 23:59:59" --pretty=format:"$LOG_FORMAT" --date=short 2>/dev/null)
fi

if [ -z "$COMMITS" ]; then
    echo "在指定时间范围内没有找到提交记录"
else
    echo "$COMMITS"
fi

echo ""
echo "==================="
