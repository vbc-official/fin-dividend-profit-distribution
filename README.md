# Hoạch định phân phối lợi nhuận sau thuế và chia cổ tức hợp lệ

> **Nhóm chuyên môn:** Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn | **Kho độc lập:** `vbc-official/fin-dividend-profit-distribution` | **Giấy phép:** MIT

Xây dựng phương án phân phối lợi nhuận sau thuế (trích lập các quỹ doanh nghiệp, bù lỗ năm trước, chia cổ tức/lợi nhuận cho cổ đông/thành viên) đảm bảo tuân thủ chặt chẽ Luật Doanh nghiệp, nghĩa vụ thuế và an toàn dòng tiền.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Hoạch định phân phối lợi nhuận sau thuế và chia cổ tức hợp lệ** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Doanh nghiệp kết thúc năm tài chính có lợi nhuận sau thuế và chuẩn bị họp Đại hội đồng cổ đông / Hội đồng thành viên thường niên.
- Cổ đông/thành viên muốn rút lợi nhuận về bằng tiền mặt hoặc chia cổ tức bằng cổ phiếu để tăng vốn điều lệ.
- Cần kiểm tra điều kiện pháp lý và nghĩa vụ khấu trừ thuế TNCN/TNDN trước khi chi trả cổ tức.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fin-dividend-profit-distribution` để thực hiện: Hoạch định phân phối lợi nhuận sau thuế và chia cổ tức hợp lệ."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Hoạch định phân phối lợi nhuận sau thuế và chia cổ tức hợp lệ."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Hoạch định phân phối lợi nhuận sau thuế và chia cổ tức hợp lệ."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Luật Doanh nghiệp 2020 (Điều 69 đối với Công ty TNHH: chỉ được chia lợi nhuận khi kinh doanh có lãi, đã hoàn thành nghĩa vụ thuế và bảo đảm thanh toán đủ các khoản nợ đến hạn; Điều 135 đối với Công ty Cổ phần về trả cổ tức).
- Luật Thuế TNCN (Thông tư 111/2013/TT-BTC): khấu trừ 5% thuế TNCN đối với cổ tức/lợi nhuận chia cho cá nhân; quy định miễn thuế TNDN đối với cổ tức nhận từ công ty trong nước.
- Thông tư 200/2014/TT-BTC (TK 421 Lợi nhuận sau thuế chưa phân phối, TK 414/418 Các quỹ thuộc vốn chủ sở hữu).

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **BCTC năm đã kiểm toán/quyết toán** | Số dư TK 4211 (Lợi nhuận năm trước, lỗ lũy kế nếu có) và TK 4212 (Lợi nhuận sau thuế năm nay). |
| **Điều lệ công ty & Thỏa thuận cổ đông** | Quy định về tỷ lệ trích lập các quỹ (Quỹ khen thưởng phúc lợi, Quỹ đầu tư phát triển), cổ tức ưu đãi (nếu có). |
| **Dự báo dòng tiền & Nhu cầu CapEx** | Số dư tiền mặt khả dụng và kế hoạch đầu tư, trả nợ gốc vay trong 6-12 tháng tới. |
| **Danh sách cổ đông / thành viên** | Tỷ lệ sở hữu tại ngày chốt danh sách và tư cách pháp nhân (Cá nhân trong nước, Tổ chức trong nước, Nhà đầu tư nước ngoài). |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "BCTC năm đã kiểm toán/quyết toán": "<Số dư TK 4211 (Lợi nhuận năm trước, lỗ lũy kế nế>",
  "Điều lệ công ty & Thỏa thuận cổ đông": "<Quy định về tỷ lệ trích lập các quỹ (Quỹ khen th>",
  "Dự báo dòng tiền & Nhu cầu CapEx": "<Số dư tiền mặt khả dụng và kế hoạch đầu tư, trả >",
  "Danh sách cổ đông / thành viên": "<Tỷ lệ sở hữu tại ngày chốt danh sách và tư cách >"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Kiểm tra điều kiện pháp lý bắt buộc trước khi chia lợi nhuận/cổ tức
  - Xác nhận doanh nghiệp đã bù đắp hết lỗ lũy kế các năm trước (nếu có) và đã hoàn thành nghĩa vụ thuế, nghĩa vụ tài chính khác.
  - Thực hiện bài kiểm tra thanh khoản (Solvency Test): chứng minh sau khi chi trả cổ tức tiền mặt, công ty vẫn thanh toán đủ các khoản nợ và nghĩa vụ tài sản đến hạn.

### Bước 2: Tính toán phương án phân phối Lợi nhuận sau thuế (LNST)
  - Trình bày rõ nguồn LNST chưa phân phối, trừ phần trích lập Quỹ đầu tư phát triển, Quỹ khen thưởng phúc lợi (theo Điều lệ hoặc Nghị quyết ĐHĐCĐ/HĐTV).
  - Xác định tỷ lệ chia cổ tức hợp lý (Payout Ratio) cân bằng giữa kỳ vọng cổ đông và nhu cầu giữ lại vốn tái đầu tư.

### Bước 3: Lựa chọn hình thức chi trả (Tiền mặt vs Cổ phiếu) và lập lịch giải ngân
  - So sánh tác động của việc chia cổ tức bằng tiền mặt (giảm tiền, giảm vốn chủ) và chia bằng cổ phiếu (giữ tiền mặt, tăng vốn điều lệ, lưu ý thủ tục tăng vốn với Sở KH&ĐT).
  - Lập lịch chi trả theo Luật Doanh nghiệp (cổ tức phải được thanh toán đầy đủ trong 6 tháng kể từ ngày kết thúc họp ĐHĐCĐ thường niên).

### Bước 4: Tính toán và thực hiện nghĩa vụ khấu trừ thuế tại nguồn
  - Khấu trừ 5% thuế TNCN trước khi chi trả cho cổ đông/thành viên là cá nhân (kể cả cá nhân cư trú và không cư trú); kê khai và nộp thuế thay cho cổ đông.
  - Lưu ý: Nếu chia cổ tức bằng cổ phiếu, cổ đông cá nhân chưa phải nộp thuế 5% ngay tại thời điểm nhận cổ phiếu mà nộp khi chuyển nhượng cổ phiếu đó sau này.

### Bước 5: Hoàn thiện Nghị quyết, Biên bản họp và hạch toán kế toán
  - Chuẩn bị Tờ trình phân phối lợi nhuận và dự thảo Nghị quyết ĐHĐCĐ/HĐTV thông qua phương án chia cổ tức.
  - Thực hiện thanh toán qua chuyển khoản ngân hàng (khuyến nghị tuyệt đối để minh bạch) và hạch toán TK 421 -> TK 3388 -> TK 112.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Lợi nhuận khả dụng để chia = LNST năm nay + LNST chưa phân phối các năm trước - Lỗ lũy kế (nếu có) - Các quỹ trích lập theo Điều lệ.
- Tỷ lệ chi trả cổ tức (Dividend Payout Ratio) = Tổng cổ tức công bố / Lợi nhuận sau thuế.
- Thuế TNCN phải khấu trừ (cổ đông cá nhân nhận tiền mặt) = 5% x Tổng giá trị cổ tức được chia.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Chia lợi nhuận khi công ty vẫn còn lỗ lũy kế trên sổ sách hoặc đang nợ thuế, nợ BHXH quá hạn, vi phạm Điều 69/135 Luật Doanh nghiệp.
- [!] Chi trả toàn bộ tiền mặt ra cho cổ đông mà quên trích 5% thuế TNCN, dẫn đến bị cơ quan thuế truy thu và phạt chậm nộp khi thanh tra.
- [!] Quên không làm thủ tục đăng ký tăng vốn điều lệ và lưu ý quy định thời hạn 6 tháng thanh toán cổ tức kể từ ngày họp ĐHĐCĐ.

### Checklist đầu ra bắt buộc
- [ ] Bảng tính Phương án phân phối lợi nhuận và trích lập các quỹ.
- [ ] Báo cáo kiểm tra điều kiện thanh khoản (Solvency Test) sau khi chi trả cổ tức.
- [ ] Danh sách chi trả cổ tức chi tiết theo từng cổ đông/thành viên (Số gộp, Thuế TNCN 5% khấu trừ, Thực nhận).
- [ ] Tờ trình và Dự thảo Nghị quyết ĐHĐCĐ/HĐTV về phân phối lợi nhuận sau thuế.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fin-dividend-profit-distribution.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fin-dividend-profit-distribution` (Windows) hoặc `~/.gemini/config/plugins/fin-dividend-profit-distribution` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fin-dividend-profit-distribution/` vào `.agents/skills/fin-dividend-profit-distribution` hoặc `.claude/skills/fin-dividend-profit-distribution`.

### Cấu trúc tệp trong Repository
```text
fin-dividend-profit-distribution/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fin-dividend-profit-distribution/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
