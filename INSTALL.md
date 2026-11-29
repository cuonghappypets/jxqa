# Cài thử JxQA 0.1.0-alpha.9

**Chỉ sử dụng bản game clone độc lập để thử nghiệm.** Chưa nghiệm thu trực tiếp trong engine JX. Không cài vào PLAY, không ghi đè lệnh bài gốc 4911.

Cẩm nang trực tuyến: https://cuonghappypets.github.io/jxqa/

## Addon

Cần Python 3 và bản JxV5.2 tương thích. Từ thư mục repo/ZIP đã giải nén, tự chuẩn bị bản clone có server1 và Client tại sandbox/my-game. Bảo đảm server, DB, save, port độc lập; không dùng junction/hardlink tới bản đang chơi. Dừng server trước khi thao tác.

```powershell
py tools/install_sandbox.py mark-clone sandbox/my-game --isolated-clone
py tools/install_sandbox.py check sandbox/my-game
py tools/install_sandbox.py install sandbox/my-game
```

Cờ isolated-clone là xác nhận của người dùng, không chứng minh độc lập. Nếu check không đạt, dừng; không xóa file hoặc bỏ qua kiểm tra để ép tương thích. Lệnh bài JxQA dự kiến (6, 1, 4964), giữ lệnh bài cũ (6, 1, 4911). Không tự động cấp item. Kiểm tra với nhân vật test trong clone đã cô lập.

## Gỡ bỏ

Dừng server, gỡ item JxQA khỏi nhân vật thử rồi chạy đúng installer của phiên bản đã cài:

```powershell
py tools/install_sandbox.py uninstall sandbox/my-game
```

Không xóa backup/journal thủ công; nếu có drift, dừng kiểm tra. Rollback file không rollback database. Không cài chồng alpha.9 lên bản cũ chưa gỡ.

Installer và dữ liệu bắt buộc giữ nguyên byte từ alpha.9. Xem https://cuonghappypets.github.io/jxqa/getting-started/install-jxv5.html để biết chi tiết.

