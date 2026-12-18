#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="245"
SKILL_SLUG="fin-dividend-profit-distribution"
REPO_URL="https://github.com/vbc-official/fin-dividend-profit-distribution.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "BCTC năm đã kiểm toán/quyết toán" "Số dư TK 4211 (Lợi nhuận năm trước, lỗ lũy kế nếu có) và TK 4212 (Lợi nhuận sau thuế năm nay)."
  printf '  - %s: %s\n' "Điều lệ công ty & Thỏa thuận cổ đông" "Quy định về tỷ lệ trích lập các quỹ (Quỹ khen thưởng phúc lợi, Quỹ đầu tư phát triển), cổ tức ưu đãi (nếu có)."
  printf '  - %s: %s\n' "Dự báo dòng tiền & Nhu cầu CapEx" "Số dư tiền mặt khả dụng và kế hoạch đầu tư, trả nợ gốc vay trong 6-12 tháng tới."
  printf '  - %s: %s\n' "Danh sách cổ đông / thành viên" "Tỷ lệ sở hữu tại ngày chốt danh sách và tư cách pháp nhân (Cá nhân trong nước, Tổ chức trong nước, Nhà đầu tư nước ngoài)."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng tính Phương án phân phối lợi nhuận và trích lập các quỹ."
  printf '%s\n' "2. [ ] Báo cáo kiểm tra điều kiện thanh khoản (Solvency Test) sau khi chi trả cổ tức."
  printf '%s\n' "3. [ ] Danh sách chi trả cổ tức chi tiết theo từng cổ đông/thành viên (Số gộp, Thuế TNCN 5% khấu trừ, Thực nhận)."
  printf '%s\n' "4. [ ] Tờ trình và Dự thảo Nghị quyết ĐHĐCĐ/HĐTV về phân phối lợi nhuận sau thuế."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
