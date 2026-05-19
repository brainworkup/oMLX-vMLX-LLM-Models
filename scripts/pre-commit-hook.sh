#!/usr/bin/env bash
set -euo pipefail

RED='\033[0;31m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

FOUND_SECRET=0
REPORT=""

PATTERNS=(
    'sk-proj-[A-Za-z0-9_-]{20,}'
    'sk-ant-[A-Za-z0-9_-]{20,}'
    'sk-[A-Za-z0-9]{20,}'
    'hf_[A-Za-z0-9]{20,}'
    'ghp_[A-Za-z0-9]{20,}'
    'gho_[A-Za-z0-9]{20,}'
    'AIza[0-9A-Za-z_-]{20,}'
)

scan_file() {
    local file="$1" source_label="${2:-staged}" matches=""
    for pattern in "${PATTERNS[@]}"; do
        local hits; hits=$(grep -nE "$pattern" "$file" 2>/dev/null || true)
        [ -n "$hits" ] && matches+="$hits"$'\n'
    done
    local generic; generic=$(grep -nEi '(api_key|apikey|secret|token|password|credential)\s*[:=]\s*["\x27]?[A-Za-z0-9_\-]{20,}' "$file" 2>/dev/null || true)
    [ -n "$generic" ] && matches+="$generic"$'\n'
    if [ -n "$matches" ]; then
        if echo "$file" | grep -q '\.env\.example$'; then return 0; fi
        FOUND_SECRET=1
        REPORT+="${RED}⚠  ${file}${NC} (${source_label})"$'\n'
        REPORT+="   $(echo "$matches" | sed 's/^/   /')"$'\n'
    fi
}

STAGED=$(git diff --cached --name-only 2>/dev/null || true)
if [ -n "$STAGED" ]; then
    while IFS= read -r file; do
        [ -z "$file" ] && continue
        [ ! -f "$file" ] && continue
        file "$file" | grep -qi 'binary' && continue
        scan_file "$file" "staged"
    done <<< "$STAGED"
fi

for dir in ".claude" ".cursor" ".codex" ".agents"; do
    [ -d "$dir" ] && while IFS= read -r f; do
        [ -z "$f" ] && continue
        [ ! -f "$f" ] && continue
        file "$f" | grep -qi 'binary' && continue
        scan_file "$f" "AI config dir"
    done < <(find "$dir" -type f 2>/dev/null || true)
done

if [ -f ".env" ] && ! git check-ignore .env >/dev/null 2>&1; then
    scan_file ".env" "⚠ NOT in .gitignore"
fi

if [ "$FOUND_SECRET" -eq 1 ]; then
    echo ""
    echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${RED}  🛑  COMMIT BLOCKED — possible secrets detected${NC}"
    echo -e "${RED}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    echo "$REPORT"
    echo -e "${YELLOW}  If false positive, bypass with:${NC}"
    echo -e "  ${CYAN}SKIP_SECRET_SCAN=1 git commit -m \"...\"${NC}"
    echo ""
    exit 1
fi
exit 0
