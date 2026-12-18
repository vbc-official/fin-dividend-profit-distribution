import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
