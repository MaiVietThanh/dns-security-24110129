# Worklog tuần 1 (04/12 – 11/12/2026)

Sinh viên: Mai Viết Thành · MSSV 24110129 · Làm cá nhân (vai trò: toàn bộ)

| Ngày | Công việc | Giờ | AI hỗ trợ | Minh chứng |
|---|---|---|---|---|
| 04/12 | Tìm hiểu Route 53 Resolver DNS Firewall, Query logging; kiểm tra quyền trong lab có hướng dẫn | 2 | Giải thích khái niệm, hướng dẫn thao tác console | `evidence/week-1/01`, `02` |
| 05/12 | Vào Learner Lab, kiểm tra lại quyền; đọc danh sách dịch vụ được phép; chọn phương án Unbound trên EC2 | 2 | So sánh phương án, tra tài liệu Unbound | `evidence/week-1/03`, `04` |
| 06/12 | Rà soát báo cáo sơ bộ; đọc đề bài chính thức; viết lại theo hướng S3 + Athena | 3 | Chỉnh sửa báo cáo, sơ đồ | `docs/reports/` |
| 07–09/12 | Đọc tài liệu Unbound, Athena; lập kế hoạch 4 tuần | 2 | Lập kế hoạch | `docs/plan-4-weeks.md` |
| 10/12 | Cập nhật kế hoạch theo lịch môn học; viết báo cáo tuần 1 | 1 | Soạn báo cáo tuần | `docs/reports/` |
| 11/12 | Tạo S3, security group, log group, SNS; chụp lại lỗi quyền; kiểm tra quyền bằng EC2 thử; tạo repo Git; chuyển thiết kế sang RPZ | 3 | Hướng dẫn từng bước, sửa lệnh PowerShell, viết script | `evidence/week-1/05`–`13`, `scripts/week-1/` |
| **Tổng** | | **13** | | |

## Kết quả kiểm tra quyền (Learner Lab, us-east-1)

| Kiểm tra | Kết quả |
|---|---|
| DNS Firewall: `CreateFirewallDomainList` | Bị chặn (05/12, 11/12) |
| Query logging: `CreateResolverQueryLogConfig`, kể cả đích S3 | Bị chặn (05/12, 11/12) |
| S3, security group, CloudWatch log group, SNS email | Đạt (11/12) |
| EC2 với LabInstanceProfile, Session Manager | Đạt (11/12) |
| EC2 (LabRole) ghi CloudWatch Logs và S3 | Đạt (11/12) |

## Kế hoạch tuần 2 (12/12 – 18/12)

Dựng EC2 `dns-fw` (Unbound + RPZ) và `client`, viết file RPZ, `ship_logs.py` đẩy log JSON lên S3, tạo bảng Athena, kiểm thử TC1–TC5.
