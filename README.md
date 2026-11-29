# JxQA — JX Quest Assistant

**Dự án cẩm nang và lệnh bài hỗ trợ nhiệm vụ Võ Lâm Truyền Kỳ Offline**, trên nền tảng JxOffline V5.2 của ACE và Mel.

![JxQA — banner minh họa của dự án](images/addon.webp)

**JxV5.2 · Bản thử nghiệm 0.1.0-alpha.9** — đã kiểm tra source, mô phỏng và cài/gỡ trên fixture; chưa nghiệm thu trực tiếp trong game.

**Nhóm thực hiện:** **CGPT — Classic Game Preservation Team** (Cường + Chat GPT).

## Bắt đầu tại đây

Anh em có thể xem cẩm nang ngay, không cần cài addon. Nếu muốn chơi thử lệnh bài, hãy chuẩn bị một bản sao game JxV5.2 độc lập trước.

- **[Mở cẩm nang nhiệm vụ trực tuyến](https://cuonghappypets.github.io/jxqa/)** — tra cứu Thôn Trấn, Môn Phái, Long Ngũ và Hoàng Kim.
- **[Tải addon JxQA 0.1.0-alpha.9](https://github.com/cuonghappypets/jxqa/releases/download/v0.1.0-alpha.9/JxQA-0.1.0-alpha.9-addon.zip)** — gói cài thử riêng, không chứa website hay bộ game.
- [Hướng dẫn cài đặt thử nghiệm và gỡ bỏ](INSTALL.md) · [Trang phát hành và checksum](https://github.com/cuonghappypets/jxqa/releases/tag/v0.1.0-alpha.9).
- [Anh em cùng chơi thử](COMMUNITY_UAT.md) · [Mẫu góp ý và báo lỗi](REPORT_BUG.md) · [GitHub Issues](https://github.com/cuonghappypets/jxqa/issues).

**Đừng tải mục Source code (zip) của GitHub để cài addon.** Hãy dùng đúng file `JxQA-0.1.0-alpha.9-addon.zip` ở trên. Hiện chỉ cài thử trên clone độc lập, không cài vào bản game đang chơi.

## Một chút hồi ức Võ Lâm

Chào anh em!

Những ngày đầu ở Ba Lăng Huyện, chạy đi chạy lại tìm NPC trả nhiệm vụ, rồi đến lúc bái sư, học võ công và lần mò theo những tuyến Hoàng Kim... Có lẽ không ít anh em từng phải hỏi người chơi khác xem nhiệm vụ tiếp theo cần tìm ai, ở đâu.

Gần hai mươi năm trôi qua, trở lại Võ Lâm Offline, nhiều nhiệm vụ đã không còn nằm trong trí nhớ như trước. Có những dòng hướng dẫn còn nguyên, có những tọa độ hoặc điều kiện trong lệnh bài cũ cần đối chiếu lại với dữ liệu của bản game đang dùng.

Sau dự án [JxCER — Hồi Ức Võ Lâm](https://github.com/cuonghappypets/jxoffline-v5-classic-events-remastered), mình cùng CGPT muốn tiếp tục nhặt nhạnh những mảnh ký ức ấy bằng một cẩm nang nhiệm vụ dễ tra cứu và một lệnh bài riêng giúp anh em biết bước tiếp theo nên đi đâu, gặp ai. Phần còn lại — đối thoại, đánh quái, tìm vật phẩm, hoàn thành nhiệm vụ — vẫn là trải nghiệm của chính người chơi.

## Cẩm nang nhiệm vụ

[![Cẩm nang Võ Lâm](images/handbook.webp)](https://cuonghappypets.github.io/jxqa/)

*Bấm vào ảnh để mở cẩm nang. Các banner và biểu tượng minh họa không phải ảnh chụp trong game.*

| Thôn Trấn | Môn Phái | Hoàng Kim |
| --- | --- | --- |
| [![Thôn Trấn](docs/assets/banners/thon-tran-thumb.webp)](https://cuonghappypets.github.io/jxqa/handbook/thon-tran/index.html) | [![Môn Phái](docs/assets/banners/mon-phai-thumb.webp)](https://cuonghappypets.github.io/jxqa/handbook/mon-phai/index.html) | [![Hoàng Kim](docs/assets/banners/hoang-kim-thumb.webp)](https://cuonghappypets.github.io/jxqa/handbook/hoang-kim/index.html) |
| 8 thôn, 24 nhiệm vụ | 10 môn phái cổ điển | Long Ngũ, chính tuyến và phụ tuyến theo ba phe |

- Tra cứu tên nhiệm vụ, NPC, vật phẩm, môn phái, cấp hoặc tọa độ; tìm tiếng Việt có dấu và không dấu.
- Mỗi thôn, môn phái hoặc tuyến có trang hướng dẫn riêng, mục lục và menu chuyển nhanh.
- Giao diện sáng/tối, ưu tiên máy tính. Nếu đã tải bản clone repository, mở `OPEN-HANDBOOK.cmd` hoặc `docs/index.html` để đọc offline.
- Hoa Sơn được lưu lại để tham chiếu, không nằm trong 10 phái của addon hiện tại. Các tuyến nhiệm vụ khác còn đang hoàn thiện.

## Có gì trong lệnh bài JxQA?

JxQA bổ sung lệnh bài riêng, ID dự kiến `{6,1,4964}`, giữ nguyên Lệnh Bài Nhiệm Vụ gốc `{6,1,4911}`. Addon gồm 17 file Lua, hỗ trợ hướng dẫn và điều hướng theo tiến độ nhân vật khi đủ điều kiện. Với những bước như mở rương, qua cửa, chiến đấu hoặc chọn nhánh đối thoại chưa xác minh được, anh em vẫn cần tự thực hiện.

- **Thôn Trấn:** 24 nhiệm vụ tại 8 thôn trấn, 86 bước hướng dẫn đã được đối chiếu ở mức dữ liệu nguồn.
- **Môn Phái:** 10 phái cổ điển; kế thừa các nhóm cấp 10–50 và trùng phản. Alpha.9 mở rộng đối chiếu các bước xuất sư, nhiệm vụ cấp 90 và ký danh.
- **Long Ngũ / Hoàng Kim:** 8 điểm hướng dẫn Long Ngũ và 179 dòng dữ liệu Hoàng Kim theo ba phe; chú ý điều kiện cấp, phe, túi thư và vật phẩm.

JxQA không tự nhận, hoàn thành hoặc đặt lại nhiệm vụ, không tự trao thưởng. Những tọa độ, điều kiện và thông tin phần thưởng còn thiếu căn cứ được giữ ở mức tham khảo hoặc hướng dẫn thủ công, không tự suy diễn thành hành vi đã được xác minh trong game.

## Vài lời về bản alpha

Alpha.9 là bản thử nghiệm, không phải một bản đã chơi hết mọi nhiệm vụ. Đã có kiểm tra source, 40 kiểm thử runtime Lua 5.1 mô phỏng, 15 kiểm tra payload/dữ liệu, 8 kịch bản handler gốc trong môi trường mô phỏng và kiểm tra cài/gỡ trên fixture. Các kết quả này không thay thế kiểm thử trực tiếp trong engine JX.

Các NPC thực sự xuất hiện hay không, đường đi, cửa/rương/bẫy, timer, điều kiện hội thoại, cách hiển thị chữ và tương thích với các bản mod khác vẫn cần chơi thử. Cẩm nang cũng có thể còn sai sót do khác phiên bản hoặc thiếu tư liệu. JxQA hiện chỉ nhắm đến baseline JxV5.2; chưa xác nhận V5, V5.1, bản 1-click hoặc server JX khác.

## Cài đặt thử nghiệm

1. Chuẩn bị bản JxV5.2 chơi được bình thường, sao lưu và tạo một clone độc lập gồm server, Client và dữ liệu nhân vật.
2. Tải đúng gói addon, kiểm tra SHA-256, giải nén vào thư mục riêng. Cần Python 3 để chạy installer.
3. Dừng game server của clone, dùng installer đi kèm để kiểm tra tương thích trước khi cài. Không xóa file hoặc bỏ qua kiểm tra để ép tương thích.
4. Thử lệnh bài với nhân vật test; nếu gặp lỗi, dừng và giữ backup/log để kiểm tra. Gỡ bằng đúng installer của bản đã cài.

**[Xem hướng dẫn chi tiết](INSTALL.md)**. JxQA chưa có gói chép trực tiếp vào server đang chơi như JxCER. Cẩm nang vẫn sử dụng độc lập, không cần thực hiện các bước cài đặt này.

## Cộng đồng và góp ý

Anh em có thể tham khảo [cộng đồng Vozer Truyền Kỳ Vui Vẻ](https://discord.gg/B7WEFRDwT) để tìm hiểu về JxOffline V5 và trao đổi kinh nghiệm. Đây là cộng đồng game gốc, không phải kênh hỗ trợ chính thức riêng của JxQA.

Nếu có thời gian, anh em chọn thử một vài nhiệm vụ mình còn nhớ, hoặc chỉ cần mở cẩm nang và xem thông tin có đúng với bản game đang chơi không. Không cần biết lập trình. Một lời góp ý như “NPC này hình như không đứng ở đây” hay “đoạn này cần nhận thư trước” cũng là manh mối rất có giá trị.

- [Danh sách tình huống chơi thử](COMMUNITY_UAT.md)
- [Mẫu báo lỗi](REPORT_BUG.md) · [Gửi góp ý trên GitHub](https://github.com/cuonghappypets/jxqa/issues)
- [Thay đổi qua các phiên bản](CHANGELOG.md)

## Về repository

- `addon/`: payload và manifest.
- `tools/install_sandbox.py`: installer và rollback có kiểm tra tương thích.
- `data/verified/`: chỉ bảy file bằng chứng bắt buộc để installer kiểm tra manifest.
- `docs/`: cẩm nang HTML tĩnh.

Đây là addon cộng đồng, không phải sản phẩm chính thức của nhà phát hành hoặc bộ game đầy đủ. Repository không chứa snapshot source game, tài khoản, database, save nhân vật hay sandbox nghiên cứu. Cẩm nang và gói cài addon được phân phối riêng. Công khai repository không đồng nghĩa với cấp phép phân phối lại mã nguồn game; xem [tình trạng quyền phân phối](LICENSE_STATUS.md).

## Lời cảm ơn

Đặc biệt cảm ơn hai bác **ACE và Mel** đã làm nên nền tảng JxOffline V5, bác **Võ Duy Khánh (VDK)** đã chia sẻ bộ cài WSL2, cùng **Tiểu Âu** và các anh em dev đi trước đã góp phần gìn giữ mã nguồn, tư liệu và cộng đồng Võ Lâm Offline.

Hy vọng JxQA sẽ giúp những lần trở lại giang hồ bớt một chút loay hoay, nhưng vẫn giữ nguyên niềm vui tự mình khám phá và hoàn thành nhiệm vụ.

Chúc anh em chơi game vui vẻ!

