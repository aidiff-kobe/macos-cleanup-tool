#!/bin/sh

[ -z "${BASH_VERSION:-}" ] && exec bash "$0" "$@"
[ "${BASH##*/}" = "sh" ] && exec bash "$0" "$@"

###############################################################################
# macOS 磁盘空间清理脚本
# 用途：仅清理明确允许的缓存和日志目录，默认只预览。
# 安全原则：
#   1. 默认不执行任何删除动作，必须显式传入 --execute
#   2. 默认仅把缓存内容移动到废纸篓，不直接 rm -rf
#   3. 默认不执行 npm / brew / flutter / docker 这类不可恢复的清理
#   4. 永远不碰下载目录、项目源码目录、文档目录
###############################################################################

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

TOTAL_CLEANED=0
CLEANED_ITEMS=()
WHITELIST=""

EXECUTE_MODE=0
INCLUDE_TOOL_CLEANERS=0
INCLUDE_DOCKER=0

RUN_ID="$(date +%Y%m%d_%H%M%S)"
TRASH_ROOT="$HOME/.Trash/cleanup_disk_space_${RUN_ID}"

CLEANUP_LIST=(
    "google:Google/Chrome 缓存:$HOME/Library/Caches/Google"
    "telegram:Telegram 缓存:$HOME/Library/Caches/ru.keepcoder.Telegram"
    "go:Go 编译缓存:$HOME/Library/Caches/go-build"
    "playwright:Playwright 缓存:$HOME/Library/Caches/ms-playwright"
    "wechat:微信开发者工具缓存:$HOME/Library/Caches/微信开发者工具"
    "pip:pip 缓存:$HOME/Library/Caches/pip"
    "homebrew_cache:Homebrew 缓存:$HOME/Library/Caches/Homebrew"
    "coresim_log:CoreSimulator 日志:$HOME/Library/Logs/CoreSimulator"
    "google_log:Google 日志:$HOME/Library/Logs/Google"
    "gradle:Gradle 缓存:$HOME/.gradle/caches"
)

NONRECOVERABLE_ITEMS=(
    "npm:npm 缓存清理:不可恢复，可能导致后续重新下载依赖"
    "homebrew_old:Homebrew 旧版本清理:不可恢复，可能导致旧包被移除"
    "flutter:Flutter pub 缓存清理:不可恢复，可能导致后续重新下载包"
    "docker:Docker 未使用资源清理:不可恢复，可能删除镜像和未使用资源"
)

show_help() {
    echo ""
    echo "macOS 磁盘空间清理工具"
    echo ""
    echo "默认行为："
    echo "  只预览，不执行任何删除动作"
    echo ""
    echo "用法："
    echo "  $0                            仅预览安全清理项"
    echo "  $0 --execute                  执行安全清理（移动到废纸篓）"
    echo "  $0 --whitelist                交互式选择要保留的安全清理项"
    echo "  $0 --execute --with-tools     额外启用 npm/brew/flutter 清理（不可恢复）"
    echo "  $0 --execute --with-docker    额外启用 Docker 清理（不可恢复）"
    echo "  $0 --help                     显示此帮助信息"
    echo ""
    echo "安全清理项包括："
    echo "  1. Google/Chrome 缓存"
    echo "  2. Telegram 缓存"
    echo "  3. Go 编译缓存"
    echo "  4. Playwright 缓存"
    echo "  5. 微信开发者工具缓存"
    echo "  6. pip 缓存"
    echo "  7. Homebrew 缓存"
    echo "  8. CoreSimulator 日志"
    echo "  9. Google 日志"
    echo "  10. Gradle 缓存"
    echo ""
    echo "说明："
    echo "  - 安全清理只会把缓存内容移动到废纸篓，便于恢复"
    echo "  - 本脚本不会删除 ~/Downloads、项目目录、文档目录"
    echo "  - --with-tools 和 --with-docker 属于不可恢复动作，默认关闭"
    echo ""
    exit 0
}

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_header() {
    echo -e "${CYAN}$1${NC}"
}

get_dir_size_bytes() {
    local path="$1"
    if [ -e "$path" ]; then
        du -sk "$path" 2>/dev/null | cut -f1
    else
        echo "0"
    fi
}

get_dir_size() {
    local path="$1"
    if [ -e "$path" ]; then
        du -sh "$path" 2>/dev/null | cut -f1
    else
        echo "0B"
    fi
}

get_available_space() {
    df / | tail -1 | awk '{print $4}'
}

show_disk_usage() {
    df -h / | tail -1 | awk '{printf "  使用: %s / %s  |  可用: %s  |  使用率: %s\n", $3, $2, $4, $5}'
}

format_size() {
    local kb="$1"
    if [ "$kb" -lt 1024 ]; then
        echo "${kb}KB"
    elif [ "$kb" -lt 1048576 ]; then
        local mb
        mb=$(echo "scale=1; $kb/1024" | bc)
        echo "${mb}MB"
    else
        local gb
        gb=$(echo "scale=2; $kb/1048576" | bc)
        echo "${gb}GB"
    fi
}

configure_whitelist() {
    echo ""
    print_header "=========================================="
    print_header "       配置安全清理白名单"
    print_header "=========================================="
    echo ""
    print_info "请选择要保留（不移动到废纸篓）的项目："
    echo ""

    local index=1
    local item key name
    for item in "${CLEANUP_LIST[@]}"; do
        key="${item%%:*}"
        name="${item#*:}"
        name="${name%%:*}"
        echo "  [$index] $name"
        index=$((index + 1))
    done

    echo ""
    echo "输入要保留的项目编号（用空格分隔，例如: 1 3 5）"
    echo "直接按回车表示不保留任何项目"
    read -r -p "$(echo -e "${YELLOW}请输入: ${NC}")" selection
    echo ""

    if [ -n "$selection" ]; then
        for num in $selection; do
            if [ "$num" -ge 1 ] && [ "$num" -le "${#CLEANUP_LIST[@]}" ]; then
                item="${CLEANUP_LIST[$((num-1))]}"
                key="${item%%:*}"
                name="${item#*:}"
                name="${name%%:*}"
                WHITELIST="$WHITELIST $key "
                print_info "已添加到白名单: $name"
            fi
        done
        echo ""
    fi
}

is_whitelisted() {
    local key="$1"
    [[ " $WHITELIST " == *" $key "* ]]
}

is_allowed_path() {
    local candidate="$1"
    local item path
    for item in "${CLEANUP_LIST[@]}"; do
        path="${item##*:}"
        if [ "$candidate" = "$path" ]; then
            return 0
        fi
    done
    return 1
}

assert_safe_path() {
    local path="$1"

    if [ -z "$path" ]; then
        print_error "拒绝清理空路径"
        return 1
    fi

    case "$path" in
        "/"|"$HOME"|"$HOME/"|"$HOME/Library"|"$HOME/Library/"|"$HOME/Documents"|"$HOME/Desktop"|"$HOME/Downloads"|"$HOME/Code")
            print_error "拒绝清理受保护路径: $path"
            return 1
            ;;
    esac

    if ! is_allowed_path "$path"; then
        print_error "路径不在允许列表中: $path"
        return 1
    fi

    if [ -L "$path" ]; then
        print_error "拒绝清理符号链接: $path"
        return 1
    fi

    return 0
}

move_contents_to_trash() {
    local key="$1"
    local path="$2"

    assert_safe_path "$path" || return 1

    if [ ! -e "$path" ]; then
        return 0
    fi

    mkdir -p "$TRASH_ROOT/$key"

    if [ -d "$path" ]; then
        if [ -z "$(find "$path" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" ]; then
            return 0
        fi

        local item base target
        while IFS= read -r -d '' item; do
            base="$(basename "$item")"
            target="$TRASH_ROOT/$key/$base"
            if [ -e "$target" ]; then
                target="$TRASH_ROOT/$key/${base}_$(date +%s)"
            fi
            mv -- "$item" "$target"
        done < <(find "$path" -mindepth 1 -maxdepth 1 -print0)
    else
        local base target
        base="$(basename "$path")"
        target="$TRASH_ROOT/$key/$base"
        if [ -e "$target" ]; then
            target="$TRASH_ROOT/$key/${base}_$(date +%s)"
        fi
        mv -- "$path" "$target"
    fi
}

cleanup_item() {
    local key="$1"
    local name="$2"
    local path="$3"
    local size_before_kb size_before

    if is_whitelisted "$key"; then
        echo -e "  ${CYAN}[保留]${NC} $name"
        return
    fi

    size_before_kb="$(get_dir_size_bytes "$path")"
    size_before="$(get_dir_size "$path")"

    if [ "$size_before_kb" -le 0 ]; then
        echo -e "  ${YELLOW}[跳过]${NC} $name (不存在或为空)"
        return
    fi

    if [ "$EXECUTE_MODE" -eq 0 ]; then
        echo -e "  ${BLUE}[预览]${NC} $name ($size_before) -> 将移动到废纸篓"
        TOTAL_CLEANED=$((TOTAL_CLEANED + size_before_kb))
        CLEANED_ITEMS+=("$name: $size_before")
        return
    fi

    echo -n "  处理 $name ($size_before)... "
    if move_contents_to_trash "$key" "$path"; then
        echo -e "${GREEN}✓ 已移至废纸篓${NC}"
        TOTAL_CLEANED=$((TOTAL_CLEANED + size_before_kb))
        CLEANED_ITEMS+=("$name: $size_before")
    else
        echo -e "${YELLOW}✗ 失败${NC}"
    fi
}

preview_cleanup() {
    echo ""
    print_header "=========================================="
    print_header "       预览安全清理项目"
    print_header "=========================================="
    echo ""

    local item key rest name path
    local total_size_kb=0
    local has_candidate=0

    print_info "安全清理项："
    echo ""

    for item in "${CLEANUP_LIST[@]}"; do
        key="${item%%:*}"
        rest="${item#*:}"
        name="${rest%%:*}"
        path="${rest#*:}"

        if is_whitelisted "$key"; then
            echo "  ○ $name (已保留)"
            continue
        fi

        local size_kb size
        size_kb="$(get_dir_size_bytes "$path")"
        size="$(get_dir_size "$path")"
        if [ "$size_kb" -gt 0 ]; then
            echo "  ✓ $name ($size)"
            total_size_kb=$((total_size_kb + size_kb))
            has_candidate=1
        else
            echo "  - $name (不存在或为空)"
        fi
    done

    echo ""
    print_header "预计可释放空间: $(format_size "$total_size_kb")"
    echo ""

    print_info "默认不会执行以下不可恢复操作："
    local extra key2 name2 desc2
    for extra in "${NONRECOVERABLE_ITEMS[@]}"; do
        key2="${extra%%:*}"
        name2="${extra#*:}"
        name2="${name2%%:*}"
        desc2="${extra##*:}"
        echo "  - $name2 ($desc2)"
    done
    echo ""

    if [ "$has_candidate" -eq 0 ]; then
        print_warning "没有可安全清理的项目"
    fi
}

confirm_execution() {
    local phrase="MOVE CACHE TO TRASH"
    echo ""
    print_warning "脚本将只处理允许列表中的缓存和日志目录。"
    print_warning "处理方式是把内容移动到废纸篓，而不是永久删除。"
    print_warning "不会触碰 Downloads、Code、Documents 等目录。"
    echo ""
    echo "如确认执行，请输入：$phrase"
    read -r -p "$(echo -e "${YELLOW}请输入确认短语: ${NC}")" reply
    if [ "$reply" != "$phrase" ]; then
        print_warning "确认短语不匹配，已取消。"
        exit 0
    fi
}

confirm_nonrecoverable() {
    local feature="$1"
    local phrase="$2"
    local label="$3"

    echo ""
    print_warning "$label 属于不可恢复动作。"
    echo "如确认执行，请输入：$phrase"
    read -r -p "$(echo -e "${RED}请输入确认短语: ${NC}")" reply
    if [ "$reply" != "$phrase" ]; then
        print_warning "未确认 $feature，已跳过。"
        return 1
    fi
    return 0
}

run_optional_tool_cleaners() {
    if [ "$INCLUDE_TOOL_CLEANERS" -ne 1 ]; then
        return
    fi

    confirm_nonrecoverable "tools" "ALLOW TOOL CLEANERS" "npm / Homebrew / Flutter 清理" || return

    echo ""
    print_header "=== 额外执行不可恢复的工具清理 ==="

    if command -v npm >/dev/null 2>&1 && ! is_whitelisted "npm"; then
        echo -n "  清理 npm 缓存... "
        if npm cache clean --force >/dev/null 2>&1; then
            echo -e "${GREEN}✓ 已清理${NC}"
        else
            echo -e "${YELLOW}✗ 失败${NC}"
        fi
    fi

    if command -v brew >/dev/null 2>&1 && ! is_whitelisted "homebrew_old"; then
        echo -n "  清理 Homebrew 旧版本... "
        if brew cleanup >/dev/null 2>&1; then
            echo -e "${GREEN}✓ 已清理${NC}"
        else
            echo -e "${YELLOW}✗ 失败${NC}"
        fi
    fi

    if command -v flutter >/dev/null 2>&1 && ! is_whitelisted "flutter"; then
        echo -n "  清理 Flutter pub 缓存... "
        if printf 'y\n' | flutter pub cache clean >/dev/null 2>&1; then
            echo -e "${GREEN}✓ 已清理${NC}"
        else
            echo -e "${YELLOW}✗ 失败${NC}"
        fi
    fi
}

run_optional_docker_cleanup() {
    if [ "$INCLUDE_DOCKER" -ne 1 ]; then
        return
    fi

    if ! command -v docker >/dev/null 2>&1; then
        print_warning "系统未安装 Docker，跳过 Docker 清理"
        return
    fi

    confirm_nonrecoverable "docker" "ALLOW DOCKER PRUNE" "Docker 清理" || return

    echo ""
    print_header "=== 额外执行不可恢复的 Docker 清理 ==="
    echo -n "  清理 Docker 未使用资源... "
    if docker system prune -f >/dev/null 2>&1; then
        echo -e "${GREEN}✓ 已清理${NC}"
    else
        echo -e "${YELLOW}✗ 失败${NC}"
    fi
}

parse_args() {
    while [ "$#" -gt 0 ]; do
        case "$1" in
            --help|-h)
                show_help
                ;;
            --whitelist|-w)
                configure_whitelist
                ;;
            --execute)
                EXECUTE_MODE=1
                ;;
            --with-tools)
                INCLUDE_TOOL_CLEANERS=1
                ;;
            --with-docker)
                INCLUDE_DOCKER=1
                ;;
            *)
                print_error "未知参数: $1"
                show_help
                ;;
        esac
        shift
    done
}

main() {
    local item key rest name path

    echo ""
    print_header "=========================================="
    print_header "       macOS 磁盘空间清理工具"
    print_header "=========================================="
    echo ""

    print_info "当前磁盘状态："
    show_disk_usage
    SPACE_BEFORE="$(get_available_space)"
    echo ""

    preview_cleanup

    if [ "$EXECUTE_MODE" -eq 0 ]; then
        print_info "当前为预览模式，未做任何修改。"
        print_info "如需执行安全清理，请运行: bash $0 --execute"
        exit 0
    fi

    confirm_execution

    mkdir -p "$TRASH_ROOT"

    echo ""
    print_info "开始执行安全清理..."
    echo ""

    for item in "${CLEANUP_LIST[@]}"; do
        key="${item%%:*}"
        rest="${item#*:}"
        name="${rest%%:*}"
        path="${rest#*:}"
        cleanup_item "$key" "$name" "$path"
    done

    run_optional_tool_cleaners
    run_optional_docker_cleanup

    local space_after space_freed
    space_after="$(get_available_space)"
    space_freed=$((space_after - SPACE_BEFORE))

    echo ""
    print_header "=========================================="
    print_header "           清理完成"
    print_header "=========================================="
    echo ""

    print_info "清理后磁盘状态："
    show_disk_usage
    echo ""

    print_success "预估释放空间: $(format_size "$space_freed")"
    print_info "已移动到废纸篓的项目："
    if [ "${#CLEANED_ITEMS[@]}" -eq 0 ]; then
        echo "  - 无"
    else
        local cleaned
        for cleaned in "${CLEANED_ITEMS[@]}"; do
            echo "  - $cleaned"
        done
    fi
    echo ""
    print_info "废纸篓暂存位置: $TRASH_ROOT"
    print_info "如确认无误，可稍后再清空废纸篓。"
}

parse_args "$@"
main
