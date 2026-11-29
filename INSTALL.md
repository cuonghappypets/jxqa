# Cài thử JxQA 0.1.0-alpha.9

**Chỉ sử dụng bản game clone độc lập để thử nghiệm.** Chưa nghiệm thu trực tiếp trong engine JX. Không cài vào PLAY, không ghi đè lệnh bài gốc 4911.

Cẩm nang trực tuyến: https://cuonghappypets.github.io/jxqa/

## Bắt đầu tại đây

- Chỉ cần tra cứu? [Mở cẩm nang](https://cuonghappypets.github.io/jxqa/) trên trình duyệt, không cần cài gì.
- Muốn chơi thử? Tải [JxQA-0.1.0-alpha.9-addon.zip](https://github.com/cuonghappypets/jxqa/releases/download/v0.1.0-alpha.9/JxQA-0.1.0-alpha.9-addon.zip) và file `.sha256` tương ứng từ [Releases](https://github.com/cuonghappypets/jxqa/releases/tag/v0.1.0-alpha.9). Không dùng Source code (zip) hoặc gói JxCER để cài JxQA.
- Chuẩn bị Python 3 và một bản JxV5.2 chạy được bình thường. Chưa xác nhận tương thích với V5/V5.1, 1-click hoặc các bản mod khác.

Kiểm tra hash file tải về trong PowerShell, tại thư mục chứa ZIP:

```powershell
Get-FileHash -Algorithm SHA256 .\JxQA-0.1.0-alpha.9-addon.zip
```

So sánh kết quả với checksum của bản phát hành; nếu không khớp thì không giải nén/cài. Giải nén ZIP vào thư mục riêng.

## Cài addon trên clone độc lập

Từ thư mục repo/ZIP đã giải nén, tự chuẩn bị bản clone có `server1` và `Client` tại `sandbox/my-game`. Sao lưu server, Client và dữ liệu nhân vật; bảo đảm server, DB, save, port độc lập. Không dùng junction/hardlink tới bản đang chơi. Dừng server trước khi thao tác. Installer chỉ làm việc trong sandbox, không tự khởi động server hoặc tạo cơ sở dữ liệu.

Chạy từng lệnh từ thư mục chứa `tools/` và `addon/`; chỉ chạy lệnh kế tiếp khi lệnh trước thành công:

```powershell
py tools/install_sandbox.py mark-clone sandbox/my-game --isolated-clone
py tools/install_sandbox.py check sandbox/my-game
py tools/install_sandbox.py install sandbox/my-game
```

Cờ isolated-clone là xác nhận của người dùng, không chứng minh độc lập. Nếu check không đạt, dừng; không xóa file hoặc bỏ qua kiểm tra để ép tương thích. Lệnh bài JxQA dự kiến (6, 1, 4964), giữ lệnh bài cũ (6, 1, 4911). Không tự động cấp item. Kiểm tra với nhân vật test trong clone đã cô lập.

Xem [các tình huống chơi thử](COMMUNITY_UAT.md) trên repository. Không khởi động clone nếu chưa xác minh được dữ liệu và môi trường chạy độc lập.

## Gỡ bỏ

Dừng server, gỡ item JxQA khỏi nhân vật thử rồi chạy đúng installer của phiên bản đã cài:

```powershell
py tools/install_sandbox.py uninstall sandbox/my-game
```

Không xóa backup/journal thủ công; nếu có drift, dừng kiểm tra. Rollback file không rollback database. Không cài chồng alpha.9 lên bản cũ chưa gỡ.

Installer và dữ liệu bắt buộc giữ nguyên byte từ alpha.9. Xem [hướng dẫn kỹ thuật](https://cuonghappypets.github.io/jxqa/getting-started/install-jxv5.html) và [cập nhật / rollback](https://cuonghappypets.github.io/jxqa/getting-started/update-rollback.html) để biết chi tiết. Nếu cài/gỡ không đạt, giữ nguyên backup và báo tình trạng theo [mẫu báo lỗi](REPORT_BUG.md). Không gửi database, save hay mật khẩu.

