#!/usr/bin/env python3
"""Python runner and input validator for fin-dividend-profit-distribution."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "245",
  "slug": "fin-dividend-profit-distribution",
  "title": "Hoạch định phân phối lợi nhuận sau thuế và chia cổ tức hợp lệ",
  "description": "Xây dựng phương án phân phối lợi nhuận sau thuế (trích lập các quỹ doanh nghiệp, bù lỗ năm trước, chia cổ tức/lợi nhuận cho cổ đông/thành viên) đảm bảo tuân thủ chặt chẽ Luật Doanh nghiệp, nghĩa vụ thuế và an toàn dòng tiền.",
  "category": "Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "BCTC năm đã kiểm toán/quyết toán",
      "detail": "Số dư TK 4211 (Lợi nhuận năm trước, lỗ lũy kế nếu có) và TK 4212 (Lợi nhuận sau thuế năm nay)."
    },
    {
      "field": "Điều lệ công ty & Thỏa thuận cổ đông",
      "detail": "Quy định về tỷ lệ trích lập các quỹ (Quỹ khen thưởng phúc lợi, Quỹ đầu tư phát triển), cổ tức ưu đãi (nếu có)."
    },
    {
      "field": "Dự báo dòng tiền & Nhu cầu CapEx",
      "detail": "Số dư tiền mặt khả dụng và kế hoạch đầu tư, trả nợ gốc vay trong 6-12 tháng tới."
    },
    {
      "field": "Danh sách cổ đông / thành viên",
      "detail": "Tỷ lệ sở hữu tại ngày chốt danh sách và tư cách pháp nhân (Cá nhân trong nước, Tổ chức trong nước, Nhà đầu tư nước ngoài)."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Kiểm tra điều kiện pháp lý bắt buộc trước khi chia lợi nhuận/cổ tức",
      "actions": [
        "Xác nhận doanh nghiệp đã bù đắp hết lỗ lũy kế các năm trước (nếu có) và đã hoàn thành nghĩa vụ thuế, nghĩa vụ tài chính khác.",
        "Thực hiện bài kiểm tra thanh khoản (Solvency Test): chứng minh sau khi chi trả cổ tức tiền mặt, công ty vẫn thanh toán đủ các khoản nợ và nghĩa vụ tài sản đến hạn."
      ]
    },
    {
      "stepTitle": "Tính toán phương án phân phối Lợi nhuận sau thuế (LNST)",
      "actions": [
        "Trình bày rõ nguồn LNST chưa phân phối, trừ phần trích lập Quỹ đầu tư phát triển, Quỹ khen thưởng phúc lợi (theo Điều lệ hoặc Nghị quyết ĐHĐCĐ/HĐTV).",
        "Xác định tỷ lệ chia cổ tức hợp lý (Payout Ratio) cân bằng giữa kỳ vọng cổ đông và nhu cầu giữ lại vốn tái đầu tư."
      ]
    },
    {
      "stepTitle": "Lựa chọn hình thức chi trả (Tiền mặt vs Cổ phiếu) và lập lịch giải ngân",
      "actions": [
        "So sánh tác động của việc chia cổ tức bằng tiền mặt (giảm tiền, giảm vốn chủ) và chia bằng cổ phiếu (giữ tiền mặt, tăng vốn điều lệ, lưu ý thủ tục tăng vốn với Sở KH&ĐT).",
        "Lập lịch chi trả theo Luật Doanh nghiệp (cổ tức phải được thanh toán đầy đủ trong 6 tháng kể từ ngày kết thúc họp ĐHĐCĐ thường niên)."
      ]
    },
    {
      "stepTitle": "Tính toán và thực hiện nghĩa vụ khấu trừ thuế tại nguồn",
      "actions": [
        "Khấu trừ 5% thuế TNCN trước khi chi trả cho cổ đông/thành viên là cá nhân (kể cả cá nhân cư trú và không cư trú); kê khai và nộp thuế thay cho cổ đông.",
        "Lưu ý: Nếu chia cổ tức bằng cổ phiếu, cổ đông cá nhân chưa phải nộp thuế 5% ngay tại thời điểm nhận cổ phiếu mà nộp khi chuyển nhượng cổ phiếu đó sau này."
      ]
    },
    {
      "stepTitle": "Hoàn thiện Nghị quyết, Biên bản họp và hạch toán kế toán",
      "actions": [
        "Chuẩn bị Tờ trình phân phối lợi nhuận và dự thảo Nghị quyết ĐHĐCĐ/HĐTV thông qua phương án chia cổ tức.",
        "Thực hiện thanh toán qua chuyển khoản ngân hàng (khuyến nghị tuyệt đối để minh bạch) và hạch toán TK 421 -> TK 3388 -> TK 112."
      ]
    }
  ],
  "rules": [
    "Lợi nhuận khả dụng để chia = LNST năm nay + LNST chưa phân phối các năm trước - Lỗ lũy kế (nếu có) - Các quỹ trích lập theo Điều lệ.",
    "Tỷ lệ chi trả cổ tức (Dividend Payout Ratio) = Tổng cổ tức công bố / Lợi nhuận sau thuế.",
    "Thuế TNCN phải khấu trừ (cổ đông cá nhân nhận tiền mặt) = 5% x Tổng giá trị cổ tức được chia."
  ],
  "pitfalls": [
    "Chia lợi nhuận khi công ty vẫn còn lỗ lũy kế trên sổ sách hoặc đang nợ thuế, nợ BHXH quá hạn, vi phạm Điều 69/135 Luật Doanh nghiệp.",
    "Chi trả toàn bộ tiền mặt ra cho cổ đông mà quên trích 5% thuế TNCN, dẫn đến bị cơ quan thuế truy thu và phạt chậm nộp khi thanh tra.",
    "Quên không làm thủ tục đăng ký tăng vốn điều lệ và lưu ý quy định thời hạn 6 tháng thanh toán cổ tức kể từ ngày họp ĐHĐCĐ."
  ],
  "checklist": [
    "Bảng tính Phương án phân phối lợi nhuận và trích lập các quỹ.",
    "Báo cáo kiểm tra điều kiện thanh khoản (Solvency Test) sau khi chi trả cổ tức.",
    "Danh sách chi trả cổ tức chi tiết theo từng cổ đông/thành viên (Số gộp, Thuế TNCN 5% khấu trừ, Thực nhận).",
    "Tờ trình và Dự thảo Nghị quyết ĐHĐCĐ/HĐTV về phân phối lợi nhuận sau thuế."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
