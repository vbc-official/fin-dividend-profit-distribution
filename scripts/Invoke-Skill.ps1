<#
.SYNOPSIS
PowerShell runner for standalone skill repository fin-dividend-profit-distribution.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fin-dividend-profit-distribution'
)

$ErrorActionPreference = 'Stop'
$SkillId = '245'
$SkillSlug = 'fin-dividend-profit-distribution'
$RepoUrl = 'https://github.com/vbc-official/fin-dividend-profit-distribution.git'

$RequiredInputs = @(
    @{ Field = 'BCTC năm đã kiểm toán/quyết toán'; Detail = 'Số dư TK 4211 (Lợi nhuận năm trước, lỗ lũy kế nếu có) và TK 4212 (Lợi nhuận sau thuế năm nay).' },
    @{ Field = 'Điều lệ công ty & Thỏa thuận cổ đông'; Detail = 'Quy định về tỷ lệ trích lập các quỹ (Quỹ khen thưởng phúc lợi, Quỹ đầu tư phát triển), cổ tức ưu đãi (nếu có).' },
    @{ Field = 'Dự báo dòng tiền & Nhu cầu CapEx'; Detail = 'Số dư tiền mặt khả dụng và kế hoạch đầu tư, trả nợ gốc vay trong 6-12 tháng tới.' },
    @{ Field = 'Danh sách cổ đông / thành viên'; Detail = 'Tỷ lệ sở hữu tại ngày chốt danh sách và tư cách pháp nhân (Cá nhân trong nước, Tổ chức trong nước, Nhà đầu tư nước ngoài).' }
)
$Checklist = @(
    'Bảng tính Phương án phân phối lợi nhuận và trích lập các quỹ.',
    'Báo cáo kiểm tra điều kiện thanh khoản (Solvency Test) sau khi chi trả cổ tức.',
    'Danh sách chi trả cổ tức chi tiết theo từng cổ đông/thành viên (Số gộp, Thuế TNCN 5% khấu trừ, Thực nhận).',
    'Tờ trình và Dự thảo Nghị quyết ĐHĐCĐ/HĐTV về phân phối lợi nhuận sau thuế.'
)

$WorkflowSteps = @(
    @{ Step = 'Kiểm tra điều kiện pháp lý bắt buộc trước khi chia lợi nhuận/cổ tức'; Actions = @('Xác nhận doanh nghiệp đã bù đắp hết lỗ lũy kế các năm trước (nếu có) và đã hoàn thành nghĩa vụ thuế, nghĩa vụ tài chính khác.', 'Thực hiện bài kiểm tra thanh khoản (Solvency Test): chứng minh sau khi chi trả cổ tức tiền mặt, công ty vẫn thanh toán đủ các khoản nợ và nghĩa vụ tài sản đến hạn.') },
    @{ Step = 'Tính toán phương án phân phối Lợi nhuận sau thuế (LNST)'; Actions = @('Trình bày rõ nguồn LNST chưa phân phối, trừ phần trích lập Quỹ đầu tư phát triển, Quỹ khen thưởng phúc lợi (theo Điều lệ hoặc Nghị quyết ĐHĐCĐ/HĐTV).', 'Xác định tỷ lệ chia cổ tức hợp lý (Payout Ratio) cân bằng giữa kỳ vọng cổ đông và nhu cầu giữ lại vốn tái đầu tư.') },
    @{ Step = 'Lựa chọn hình thức chi trả (Tiền mặt vs Cổ phiếu) và lập lịch giải ngân'; Actions = @('So sánh tác động của việc chia cổ tức bằng tiền mặt (giảm tiền, giảm vốn chủ) và chia bằng cổ phiếu (giữ tiền mặt, tăng vốn điều lệ, lưu ý thủ tục tăng vốn với Sở KH&ĐT).', 'Lập lịch chi trả theo Luật Doanh nghiệp (cổ tức phải được thanh toán đầy đủ trong 6 tháng kể từ ngày kết thúc họp ĐHĐCĐ thường niên).') },
    @{ Step = 'Tính toán và thực hiện nghĩa vụ khấu trừ thuế tại nguồn'; Actions = @('Khấu trừ 5% thuế TNCN trước khi chi trả cho cổ đông/thành viên là cá nhân (kể cả cá nhân cư trú và không cư trú); kê khai và nộp thuế thay cho cổ đông.', 'Lưu ý: Nếu chia cổ tức bằng cổ phiếu, cổ đông cá nhân chưa phải nộp thuế 5% ngay tại thời điểm nhận cổ phiếu mà nộp khi chuyển nhượng cổ phiếu đó sau này.') },
    @{ Step = 'Hoàn thiện Nghị quyết, Biên bản họp và hạch toán kế toán'; Actions = @('Chuẩn bị Tờ trình phân phối lợi nhuận và dự thảo Nghị quyết ĐHĐCĐ/HĐTV thông qua phương án chia cổ tức.', 'Thực hiện thanh toán qua chuyển khoản ngân hàng (khuyến nghị tuyệt đối để minh bạch) và hạch toán TK 421 -> TK 3388 -> TK 112.') }
)
$Rules = @(
    'Lợi nhuận khả dụng để chia = LNST năm nay + LNST chưa phân phối các năm trước - Lỗ lũy kế (nếu có) - Các quỹ trích lập theo Điều lệ.',
    'Tỷ lệ chi trả cổ tức (Dividend Payout Ratio) = Tổng cổ tức công bố / Lợi nhuận sau thuế.',
    'Thuế TNCN phải khấu trừ (cổ đông cá nhân nhận tiền mặt) = 5% x Tổng giá trị cổ tức được chia.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Hoạch định phân phối lợi nhuận sau thuế và chia cổ tức hợp lệ'
            Category = 'Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
