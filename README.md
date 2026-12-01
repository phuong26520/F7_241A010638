# Lab F7 - Lưu trữ cục bộ trong Flutter

## 1. Tên bài

F7 - Ứng dụng Ghi chú với sqflite và shared_preferences.

## 2. Thông tin sinh viên

Nguyễn Hoài Phương - MSSV 241A010638 - Lớp LTTTBDD - Môn INT4211.

## 3. Mô tả ngắn gọn

Ứng dụng cho phép thêm, sửa, xóa và tìm kiếm ghi chú. Dữ liệu ghi chú được lưu bằng SQLite thông qua gói `sqflite`, nên vẫn còn sau khi tắt hẳn ứng dụng. Ứng dụng có ghim ghi chú, sắp xếp và vuốt để xóa.

## 4. Cấu trúc chính

- `lib/models/ghi_chu.dart`: model ghi chú và chuyển đổi `toMap()`/`fromMap()`.
- `lib/data/csdl.dart`: singleton quản lý SQLite, tạo bảng, nâng cấp bảng và CRUD.
- `lib/data/cai_dat.dart`: lưu chế độ tối, kiểu sắp xếp và số lần mở bằng `shared_preferences`.
- `lib/main.dart`: giao diện danh sách, tìm kiếm, form thêm/sửa, ghim và xóa.
- `test/widget_test.dart`: kiểm tra widget chính.

## 5. Các chức năng đã làm

- Tạo và mở CSDL `ghi_chu.db` bằng `openDatabase`.
- Tạo bảng ghi chú với id tự tăng, tiêu đề, nội dung, trạng thái ghim và thời gian cập nhật.
- Có `onConfigure`, `onCreate`, `onUpgrade` và chỉ mở một kết nối CSDL bằng singleton.
- Thêm, đọc, sửa và xóa ghi chú.
- Tìm kiếm theo tiêu đề hoặc nội dung bằng `LIKE` và tham số.
- Sắp xếp theo mới nhất hoặc theo tiêu đề bằng danh sách lựa chọn cố định.
- Dùng `FutureBuilder` cho trạng thái đang tải, lỗi, rỗng và có dữ liệu.
- Vuốt sang trái để xóa bằng `Dismissible` với `ValueKey(gc.id)`.
- Có nút Hoàn tác sau khi xóa.
- Dữ liệu vẫn còn sau khi tắt hẳn ứng dụng rồi mở lại.

## 6. Bài nâng cao đã làm

### NC1 - Lưu chế độ tối và kiểu sắp xếp

Bài sử dụng `shared_preferences` để lưu hai thiết lập nhỏ: chế độ sáng/tối và kiểu sắp xếp. Khi mở lại ứng dụng, lớp `CaiDat` đọc các giá trị đã lưu để khôi phục giao diện và thứ tự danh sách. Danh sách ghi chú vẫn được lưu bằng SQLite, không dùng `shared_preferences` để lưu dữ liệu nhiều dòng.

### NC2 - Hoàn tác khi xóa

Khi người dùng vuốt một ghi chú, chương trình xóa thật bản ghi trong SQLite rồi hiện `SnackBar` có nút Hoàn tác. Nếu chọn Hoàn tác, ứng dụng tạo lại ghi chú với đầy đủ tiêu đề, nội dung, trạng thái ghim và thời gian. `Dismissible` dùng id của bản ghi làm key ổn định để không xóa nhầm dòng.

## 7. Cách chạy và kiểm thử

Mở project bằng Android Studio hoặc VS Code, chạy `flutter pub get`, sau đó chạy ứng dụng trên thiết bị/AVD. Kiểm tra 10 tình huống trong `baocao_F7.txt`. Có thể chạy kiểm tra mã bằng:

- `flutter analyze`
- `flutter test`

Kết quả đã kiểm tra: `flutter analyze` không có lỗi và toàn bộ test widget đã đạt.
