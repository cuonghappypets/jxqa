<p align="center"><img src="images/addon.webp" alt="JxQA — JX Quest Assistant" width="100%"></p>

# JxQA — JX Quest Assistant

Cẩm nang và lệnh bài hỗ trợ tra cứu nhiệm vụ dành cho **Võ Lâm Truyền Kỳ Offline (JxV5.2)**, một dự án của CGPT.

JxQA giúp bạn biết gặp ai, đi đâu, tọa độ nào và cần làm gì tiếp theo. Người chơi vẫn tự đối thoại, chiến đấu, thu thập vật phẩm và hoàn thành nhiệm vụ trong game.

## Cẩm nang nhiệm vụ

![Cẩm nang Võ Lâm](images/handbook.webp)

**[Mở cẩm nang trực tuyến](https://cuonghappypets.github.io/jxqa/)** — xem trực tiếp trên trình duyệt, không cần tải addon hoặc cài phần mềm. Bản HTML offline vẫn có thể mở từ bản clone repository bằng `OPEN-HANDBOOK.cmd`. Gói Releases chỉ chứa addon và dữ liệu cần thiết để cài thử.

| Thôn Trấn | Môn Phái | Hoàng Kim |
| --- | --- | --- |
| ![Thôn Trấn](docs/assets/banners/thon-tran-thumb.webp) | ![Môn Phái](docs/assets/banners/mon-phai-thumb.webp) | ![Hoàng Kim](docs/assets/banners/hoang-kim-thumb.webp) |
| 8 thôn, 24 nhiệm vụ | 10 môn phái cổ điển | Long Ngũ, chính tuyến và phụ tuyến theo ba phe |

- Tra cứu bằng tên, NPC, vật phẩm, cấp độ hoặc tọa độ; tìm tiếng Việt có dấu và không dấu.
- Mỗi thôn, môn phái, tuyến có một trang cuộn liền mạch; mục lục tự cập nhật, chuyển nhanh từ menu.
- Giao diện sáng/tối, dùng offline, ưu tiên PC. Hoa Sơn giữ ở mục lưu trữ.

## Lệnh bài nhiệm vụ

**0.1.0-alpha.9 — bản thử nghiệm.** Addon gồm 17 file Lua riêng, không ghi đè lệnh bài gốc. Hỗ trợ hướng dẫn và điều hướng theo tiến độ nhân vật; không tự nhận, hoàn thành hoặc reset nhiệm vụ, không tự trao thưởng.

- [Tải addon alpha.9](https://github.com/cuonghappypets/jxqa/releases/download/v0.1.0-alpha.9/JxQA-0.1.0-alpha.9-addon.zip) — chỉ gói cài addon, không kèm website.
- [Hướng dẫn cài đặt thử nghiệm](INSTALL.md)
- [Thay đổi](CHANGELOG.md)
- [Tình trạng quyền phân phối](LICENSE_STATUS.md)

Chưa nghiệm thu trực tiếp trong engine JxV5.2. Chỉ cài thử trên clone độc lập, không cài vào server PLAY. Tọa độ, điều kiện và phần thưởng trong cẩm nang vẫn có thể khác thực tế hoặc khác phiên bản.

## Cấu trúc

- `addon/`: payload và manifest.
- `tools/install_sandbox.py`: installer và rollback có kiểm tra tương thích.
- `data/verified/`: chỉ bảy file bằng chứng bắt buộc để installer kiểm tra manifest.
- `docs/`: cẩm nang HTML tĩnh.

Không chứa snapshot source game, dữ liệu server, sandbox hoặc lịch sử nghiên cứu. Cẩm nang và addon là hai thành phần độc lập.

