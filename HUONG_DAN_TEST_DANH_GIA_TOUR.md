# HƯỚNG DẪN KIỂM THỬ TỔNG THỂ TÍNH NĂNG ĐÁNH GIÁ TOUR

Tài liệu này hướng dẫn chi tiết quy trình kiểm thử (End-to-End Test) cho toàn bộ chức năng **Đánh giá tour** (sau khi hoàn thành chuyến đi, hiển thị danh sách, trả lời, sửa, xóa và quản lý phía Admin).

---

## 1. THÔNG TIN TÀI KHOẢN VÀ DỮ LIỆU TEST SẴN

Hệ thống đã có sẵn tài khoản và đơn hàng hoàn thành để bạn kiểm thử ngay:

| Loại tài khoản | Email đăng nhập | Mật khẩu | Dữ liệu đơn hàng liên kết |
| :--- | :--- | :--- | :--- |
| **Khách hàng** | `maitt@gmail.com` | `123456` | Đã có đơn hàng **#OD1171439027** hoàn thành (`done`) cho Tour Phú Quốc (ID: `1`) |
| **Quản trị viên (Admin)** | `ptd.ntn2907@gmail.com` | `123456` | Quyền Giám đốc (quản lý toàn bộ tour và phản hồi đánh giá) |

---

## 2. CÁC KỊCH BẢN KIỂM THỬ CHI TIẾT

```mermaid
flowchart TD
    A["Khách chưa đăng nhập / chưa đi tour"] --> B["Hiện banner thông báo hướng dẫn, chặn gửi đánh giá ảo"]
    C["Khách đăng nhập có đơn hàng completed"] --> D["Mở form chấm sao 1-5 & gửi nhận xét"]
    D --> E["Đánh giá hiển thị kèm huy hiệu 'Đã trải nghiệm tour'"]
    E --> F["Khách có thể Sửa, Xóa hoặc Trả lời đánh giá"]
    E --> G["Admin xem trong Quản lý tour, phản hồi với tư cách Admin hoặc Xóa vi phạm"]
```

---

### Kịch bản 1: Kiểm tra tính năng chặn đánh giá khi chưa đủ điều kiện
* **Mục tiêu**: Đảm bảo khách chưa đăng nhập hoặc chưa đi tour không thể spam đánh giá ảo.
* **Các bước thực hiện**:
  1. Mở một tab trình duyệt (chưa đăng nhập tài khoản nào).
  2. Truy cập vào trang chi tiết Tour Phú Quốc:  
     👉 [http://localhost:8080/project/tour/detail/tour-2026-phu-quoc-thien-duong-dao-ngoc-3n2d](http://localhost:8080/project/tour/detail/tour-2026-phu-quoc-thien-duong-dao-ngoc-3n2d)
  3. Kéo xuống mục **Đánh Giá & Nhận Xét** (bên dưới phần Lịch Trình Tour).
* **Kết quả mong đợi**:
  * Form viết đánh giá **không hiển thị**.
  * Xuất hiện banner nhắc nhở màu xanh: *"Bạn đã tham gia tour này? Vui lòng Đăng nhập tài khoản đã đặt tour để gửi đánh giá chuyến đi."*

---

### Kịch bản 2: Khách hàng đủ điều kiện gửi đánh giá mới
* **Mục tiêu**: Khách hàng đã hoàn thành chuyến đi có thể chấm số sao và gửi nhận xét.
* **Các bước thực hiện**:
  1. Đăng nhập tài khoản khách hàng tại:  
     👉 [http://localhost:8080/project/account/login](http://localhost:8080/project/account/login)  
     - **Email**: `maitt@gmail.com`  
     - **Mật khẩu**: `123456`
  2. Quay lại trang Tour Phú Quốc:  
     👉 [http://localhost:8080/project/tour/detail/tour-2026-phu-quoc-thien-duong-dao-ngoc-3n2d](http://localhost:8080/project/tour/detail/tour-2026-phu-quoc-thien-duong-dao-ngoc-3n2d)
  3. Kéo xuống mục **Đánh Giá & Nhận Xét**.
  4. Rê chuột chọn **5 sao** (sao đổi màu vàng, hiển thị nhãn *"5 sao - Rất tuyệt vời!"*).
  5. Nhập nội dung:  
     > *"Chuyến đi Phú Quốc rất tuyệt vời, khách sạn view biển đẹp và hướng dẫn viên nhiệt tình!"*
  6. Nhấn nút **Gửi Đánh Giá**.
* **Kết quả mong đợi**:
  * Popup thông báo thành công hiển thị.
  * Trang tự động tải lại và hiển thị nhận xét mới ở đầu danh sách.
  * Nhận xét có gắn huy hiệu xanh: **"Đã trải nghiệm tour"**.
  * Bảng thống kê cập nhật điểm trung bình và biểu đồ phần trăm sao.

---

### Kịch bản 3: Chỉnh sửa và Xóa đánh giá của chính mình
* **Mục tiêu**: Người dùng có toàn quyền kiểm soát đánh giá do mình viết.
* **Các bước thực hiện**:
  1. Tại đánh giá bạn vừa đăng, bạn sẽ thấy 2 nút: **Chỉnh sửa** và **Xóa** (chỉ xuất hiện đối với đánh giá của chính bạn).
  2. **Thử Sửa**:
     * Bấm nút **Chỉnh sửa**.
     * Chọn lại số sao hoặc sửa nội dung thành:  
       > *"Cập nhật: Dịch vụ rất chu đáo, đồ ăn ngon và đúng giờ!"*
     * Nhấn **Lưu thay đổi**.
     * Đánh giá được cập nhật ngay lập tức.
  3. **Thử Trả lời (Reply)**:
     * Bấm nút **Trả lời** dưới đánh giá.
     * Nhập: *"Cảm ơn ban tổ chức tour rất nhiều!"* $\rightarrow$ Bấm **Gửi trả lời**.
     * Phản hồi con xuất hiện thụt lề dưới đánh giá gốc.
  4. **Thử Xóa**:
     * Bấm nút **Xóa** $\rightarrow$ Hộp thoại xác nhận SweetAlert2 hiện ra.
     * Bấm **Đồng ý xóa** $\rightarrow$ Đánh giá và toàn bộ phản hồi con sẽ được ẩn khỏi trang.

---

### Kịch bản 4: Quản trị viên (Admin) xem và phản hồi từ Quản lý Tour
* **Mục tiêu**: Admin kiểm tra các đánh giá của từng tour, phản hồi khách hàng và quản lý xóa nội dung vi phạm.
* **Các bước thực hiện**:
  1. Mở cửa sổ Ẩn danh (hoặc trình duyệt khác) để đăng nhập trang Admin:  
     👉 [http://localhost:8080/project/admin/account/login](http://localhost:8080/project/admin/account/login)  
     - **Email**: `ptd.ntn2907@gmail.com`  
     - **Mật khẩu**: `123456`
  2. Vào danh sách tour:  
     👉 [http://localhost:8080/project/admin/tour/list](http://localhost:8080/project/admin/tour/list)
  3. Tại dòng của **Tour Phú Quốc**, bấm vào icon **ngôi sao vàng** <i class="fa-solid fa-star"></i> ở cột Hành động.
  4. Trang quản lý đánh giá của tour sẽ hiển thị:  
     👉 [http://localhost:8080/project/admin/tour/review/1](http://localhost:8080/project/admin/tour/review/1)
     * Thẻ tóm tắt tour và điểm trung bình.
     * Danh sách nhận xét của khách kèm mã đơn hàng liên kết (ví dụ: `Đơn #OD1171439027`).
  5. **Admin Phản hồi**:
     * Nhấn nút **"Phản hồi với tư cách Quản trị viên"** dưới một nhận xét.
     * Nhập nội dung:  
       > *"Dạ em cảm ơn chị Mai nhiều ạ! Hẹn gặp lại chị trong những chuyến đi tiếp theo cùng công ty!"*
     * Bấm **Gửi phản hồi**.
     * Câu trả lời xuất hiện ngay lập tức với nhãn xanh nổi bật: **Quản trị viên**.
     * Khi quay lại trang web của khách hàng, phản hồi này cũng hiển thị công khai.
  6. **Admin Xóa / Ẩn đánh giá**:
     * Nhấn nút **"Xóa đánh giá"** màu đỏ $\rightarrow$ Xác nhận $\rightarrow$ Đánh giá bị ẩn khỏi cả trang Admin và Client.

---

## 3. DANH SÁCH FILE ĐÃ BỔ SUNG & CẬP NHẬT

| STT | File | Vai trò |
| :---: | :--- | :--- |
| 1 | `database/migrations/2026-11-21-create-tour-reviews.sql` | Bảng CSDL `tour_reviews` |
| 2 | `src/model/BEAN/TourReview.java` | Thực thể Đánh giá & Danh sách replies |
| 3 | `src/model/BEAN/TourRatingStats.java` | Thực thể Thống kê điểm số & % sao |
| 4 | `src/model/DAO/TourReviewDAO.java` | Tương tác CSDL (CRUD, cây replies) |
| 5 | `src/model/BO/TourReviewBO.java` | Logic nghiệp vụ & kiểm tra đơn hoàn thành |
| 6 | `src/controller/TourReviewServlet.java` | API tiếp nhận đánh giá, phản hồi, sửa, xóa |
| 7 | `WEB-INF/web.xml` | Đăng ký URL pattern `/review/*` |
| 8 | `src/controller/TourDetailServlet.java` | Nạp dữ liệu đánh giá truyền vào trang chi tiết |
| 9 | `webContent/client/pages/tour-detail.jsp` | Giao diện đánh giá, chọn sao, sửa, xóa, reply |
| 10 | `src/controller/admin/AdminTourServlet.java` | Điều hướng route xem đánh giá `/admin/tour/review/{id}` |
| 11 | `webContent/admin/pages/tour-list.jsp` | Nút xem đánh giá tour trong bảng danh sách |
| 12 | `webContent/admin/pages/tour-review.jsp` | Giao diện quản lý & phản hồi đánh giá phía Admin |
