# Anh em cùng chơi thử

**JxQA 0.1.0-alpha.9 · JxV5.2** — chưa nghiệm thu trực tiếp trong game. Đã có 40 kiểm thử runtime Lua 5.1 mô phỏng, 15 kiểm tra payload/dữ liệu, 8 kịch bản handler gốc mô phỏng và kiểm tra cài/gỡ trên fixture. Chưa có bằng chứng đầy đủ về khả năng chạy native, NPC spawn, timer, hội thoại và vị trí thực tế trong game.

Anh em không cần thử hết các tuyến nhiệm vụ. Có thể chỉ mở cẩm nang, đối chiếu một nhiệm vụ quen thuộc và góp ý. Nếu chơi thử addon, chỉ dùng nhân vật test trên bản clone độc lập đã kiểm tra theo [INSTALL.md](INSTALL.md).

| Nhóm | Gợi ý kiểm tra |
|---|---|
| Lệnh bài | Hiển thị chữ, mở menu, phân trang, quay lại và thoát; xác nhận lệnh bài cũ 4911 vẫn dùng được. |
| Thôn Trấn | Tìm NPC theo từng bước, kiểm tra tọa độ và điều kiện nhận/trả nhiệm vụ; đối chiếu vật phẩm cần có. |
| Môn Phái | Cấp 10–50, xuất sư, cấp 90, ký danh; thử một bước đủ điều kiện và một bước chưa đủ điều kiện. |
| Long Ngũ / Hoàng Kim | Đúng phe, cấp, túi thư, NPC và thứ tự hướng dẫn; phân biệt điều kiện nhận nhiệm vụ với điều kiện nhận thưởng. |
| Trường hợp đặc biệt | Cửa/rương/bẫy, map hạn chế, timer 1/2/6/7/8, nhiều nhánh hội thoại, item bị thiếu; không ép vượt điều kiện. |
| Gỡ bỏ | Dừng clone, gỡ item test, dùng đúng installer của alpha.9 để rollback file; lưu ý database/save phục hồi riêng. |

Ghi lại chính xác phần mình đã thử, không cần kết luận cả tuyến hoạt động nếu mới thử vài bước. Nếu addon chỉ hướng dẫn thủ công ở bước chưa đủ căn cứ, đó không mặc nhiên là lỗi.

Nếu bị kẹt, mất vật phẩm, tiến độ nhiệm vụ thay đổi bất thường, dịch chuyển sai hoặc game treo, dừng thao tác và giữ backup/log. Không chỉnh task, database hay dùng lệnh ép hoàn thành để vượt lỗi.

[Cẩm nang](https://cuonghappypets.github.io/jxqa/) · [Mẫu góp ý](REPORT_BUG.md) · [GitHub Issues](https://github.com/cuonghappypets/jxqa/issues)
