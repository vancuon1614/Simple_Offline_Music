# simple_offline_music

Simple_Offline_Music App Flutter project.

## Mô tả quá trình
## Kết quả đạt được
# 1. Về mặt Chức năng (Functional Achievements)
- Xây dựng hoàn thiện ứng dụng nghe nhạc Offline: Ứng dụng có khả năng quét và hiển thị toàn bộ bài hát từ bộ nhớ máy, hoạt động mượt mà trên nền tảng Android.
- Hệ thống điều khiển nhạc chuyên nghiệp: Tích hợp đầy đủ các tính năng: Phát, Tạm dừng, Chuyển bài (Next/Prev), Tua nhạc (Seek).
- Xử lý Logic phát nhạc phức tạp:
- Xử lý 3 chế độ lặp: Lặp 1 bài, Lặp tất cả, và Không lặp (Tự động dừng khi hết danh sách).
- Chế độ phát ngẫu nhiên (Shuffle) hoạt động ổn định.
- Tính năng tự động chuyển bài (Auto Next) khi bài hát kết thúc.
- Quản lý Thư viện nhạc cá nhân hóa:
- Tính năng "Yêu thích" (Favorites) giúp lưu nhanh các bài hát hay.
- Cho phép người dùng tự tạo Thư mục (Playlist) riêng, thêm/xóa bài hát vào playlist và quản lý (xóa) playlist.
- Tính năng Tìm kiếm thông minh: Tìm kiếm bài hát theo tên hoặc ca sĩ theo thời gian thực (Real-time searching).

# 2. Về mặt Kỹ thuật (Technical Achievements)
- Áp dụng kiến trúc Clean Code & State Management: Sử dụng Provider để quản lý trạng thái ứng dụng hiệu quả, tách biệt logic xử lý (AudioProvider, PlaylistProvider) khỏi giao diện (UI), giúp code dễ bảo trì và mở rộng.
- Xử lý Bất đồng bộ (Asynchronous) & Luồng dữ liệu (Streams):
- Sử dụng StreamBuilder và thư viện rxdart (Rx.combineLatest3) để đồng bộ hóa vị trí bài hát, độ dài và trạng thái phát, giúp thanh Slider chạy mượt mà không bị giật.
- Lưu trữ dữ liệu cục bộ (Local Storage): Sử dụng shared_preferences để lưu lại trạng thái người dùng (bài hát đang nghe dở, chế độ lặp/trộn, danh sách yêu thích và playlist) ngay cả khi tắt ứng dụng.
- Giải quyết vấn đề tương thích (Compatibility):
- Xử lý thành công các xung đột phức tạp về phiên bản Gradle, Kotlin và Android SDK (nâng cấp từ minSdk 21 lên các chuẩn mới hơn).
- Khắc phục lỗi "Namespace" và các lỗi thư viện cũ (on_audio_query) bằng cách cấu hình thủ công trong Android Manifest và Gradle build files.
- Xử lý Quyền truy cập (Permissions): Tích hợp xin quyền truy cập bộ nhớ (permission_handler) đúng chuẩn Android mới để quét nhạc.

# 3. Về mặt Giao diện & Trải nghiệm (UI/UX)
- Thiết kế hiện đại (Modern UI): Giao diện Dark Mode đẹp mắt, lấy cảm hứng từ các ứng dụng nghe nhạc hàng đầu (Spotify).
- Mini Player (Thanh phát nhạc thu nhỏ): Luôn hiển thị ở dưới cùng màn hình khi người dùng lướt danh sách hoặc vào các tab khác, đảm bảo trải nghiệm nghe nhạc không bị gián đoạn.
- Điều hướng mượt mà: Sử dụng BottomNavigationBar để chuyển đổi giữa Trang chủ, Thư viện và Cài đặt, kết hợp với các hiệu ứng chuyển cảnh (Navigation).
- Phản hồi người dùng: Có các thông báo (SnackBar), hộp thoại xác nhận (Dialog) khi xóa playlist hay thêm bài hát, giúp người dùng tránh thao tác nhầm.

# Hình ảnh
giao diện màn hình chính

<img width="459" height="1026" alt="image" src="https://github.com/user-attachments/assets/a2eff45c-46af-40b7-8583-714fb6eb8454" />



giao diện khi phát nhạc

<img width="462" height="989" alt="image" src="https://github.com/user-attachments/assets/b4974a0f-42ef-4953-b4f4-8798a6ac2382" />



giao diện tìm kiếm

<img width="455" height="1010" alt="image" src="https://github.com/user-attachments/assets/ad82b74a-881b-4caa-b106-ab40729f183e" />



giao diện thư viện

<img width="454" height="992" alt="image" src="https://github.com/user-attachments/assets/a9411f4f-a2df-4ad6-b416-c2883a37d819" />


<img width="438" height="1012" alt="image" src="https://github.com/user-attachments/assets/e468a882-39c9-41ff-8f4a-3c3c0bbf0a5f" />



thêm bài hát vào danh mục

<img width="438" height="1024" alt="image" src="https://github.com/user-attachments/assets/f14e19a3-8e72-49f1-a4e5-940a0f91aa83" />








