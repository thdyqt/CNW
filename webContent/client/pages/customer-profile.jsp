<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<jsp:include page="../layouts/header.jsp" />

<main class="customer-account-page">
    <section class="customer-account-card">
        <h1>Thông tin cá nhân</h1>
        <p>Cập nhật thông tin để đặt tour nhanh hơn.</p>
        <c:if test="${not empty error}"><div class="customer-account-message is-error"><c:out value="${error}" /></div></c:if>
        <c:if test="${not empty success}"><div class="customer-account-message is-success"><c:out value="${success}" /></div></c:if>
        <c:set var="profileInitial" value="${not empty customerUser.fullName ? fn:toUpperCase(fn:substring(fn:trim(customerUser.fullName), 0, 1)) : 'K'}" />
        <c:set var="hasProfileAvatar" value="${not empty customerUser.avatar and not fn:contains(customerUser.avatar, 'AvatarIcon')}" />
        <c:set var="profileAvatarUrl" value="${hasProfileAvatar ? (customerUser.avatar.startsWith('http') ? customerUser.avatar : pageContext.request.contextPath.concat(customerUser.avatar)) : ''}" />

        <form method="post" action="${pageContext.request.contextPath}/account/profile" enctype="multipart/form-data" class="customer-account-form" id="customerProfileForm">
            <div class="customer-avatar-box">
                <div class="customer-avatar-preview" id="customerAvatarPreview">
                    <span id="customerAvatarInitial">${profileInitial}</span>
                    <c:if test="${hasProfileAvatar}">
                        <img id="customerAvatarImg" src="${profileAvatarUrl}" alt="${fn:escapeXml(customerUser.fullName)}" onerror="this.remove();" />
                    </c:if>
                </div>
                <div class="customer-avatar-controls">
                    <div class="customer-avatar-actions">
                        <label class="customer-avatar-upload-btn" for="customerAvatarInput">
                            <i class="fa-solid fa-camera"></i> Chọn ảnh đại diện
                        </label>
                        <input type="file" id="customerAvatarInput" name="avatar" accept="image/png,image/jpeg,image/webp,image/gif" hidden />
                        <button type="button" class="customer-avatar-remove-btn ${hasProfileAvatar ? '' : 'is-hidden'}" id="btnRemoveAvatar">
                            <i class="fa-solid fa-trash-can"></i> Xóa ảnh
                        </button>
                    </div>
                    <input type="hidden" name="removeAvatar" id="removeAvatarInput" value="0" />
                    <div class="customer-avatar-hint">Định dạng JPG, PNG, WEBP, GIF. Tối đa 5MB.</div>
                </div>
            </div>

            <label>Email đăng nhập
                <input type="email" value="${fn:escapeXml(customerUser.email)}" readonly />
            </label>
            <label>Họ và tên
                <input type="text" name="fullName" maxlength="255" value="${fn:escapeXml(customerUser.fullName)}" required />
            </label>
            <label>Số điện thoại
                <input type="tel" name="phone" maxlength="50" value="${fn:escapeXml(customerUser.phone)}" />
            </label>
            <label>Địa chỉ
                <input type="text" name="address" maxlength="500" value="${fn:escapeXml(customerUser.address)}" />
            </label>
            <button type="submit" id="btnSaveProfile">Lưu thay đổi</button>
        </form>
        <script>
        (function () {
            const fileInput = document.getElementById("customerAvatarInput");
            const previewBox = document.getElementById("customerAvatarPreview");
            const removeBtn = document.getElementById("btnRemoveAvatar");
            const removeInput = document.getElementById("removeAvatarInput");
            const form = document.getElementById("customerProfileForm");
            const submitBtn = document.getElementById("btnSaveProfile");

            function setPreviewImage(src) {
                let img = document.getElementById("customerAvatarImg");
                if (!img) {
                    img = document.createElement("img");
                    img.id = "customerAvatarImg";
                    img.alt = "Avatar";
                    previewBox.appendChild(img);
                }
                img.src = src;
                img.style.display = "block";
            }

            if (fileInput) {
                fileInput.addEventListener("change", function () {
                    const file = this.files && this.files[0];
                    if (!file) return;
                    if (!file.type || !file.type.startsWith("image/")) {
                        if (typeof Swal !== "undefined") {
                            Swal.fire({ icon: "warning", title: "Tệp không hợp lệ", text: "Vui lòng chọn tệp hình ảnh (JPG, PNG, WEBP, GIF)." });
                        } else {
                            alert("Vui lòng chọn tệp hình ảnh hợp lệ.");
                        }
                        this.value = "";
                        return;
                    }
                    if (file.size > 5 * 1024 * 1024) {
                        if (typeof Swal !== "undefined") {
                            Swal.fire({ icon: "warning", title: "Ảnh quá lớn", text: "Dung lượng ảnh đại diện tối đa 5MB." });
                        } else {
                            alert("Dung lượng ảnh tối đa 5MB.");
                        }
                        this.value = "";
                        return;
                    }
                    removeInput.value = "0";
                    if (removeBtn) removeBtn.classList.remove("is-hidden");
                    const reader = new FileReader();
                    reader.onload = function (e) {
                        setPreviewImage(e.target.result);
                    };
                    reader.readAsDataURL(file);
                });
            }

            if (removeBtn) {
                removeBtn.addEventListener("click", function () {
                    if (fileInput) fileInput.value = "";
                    const img = document.getElementById("customerAvatarImg");
                    if (img) img.remove();
                    removeInput.value = "1";
                    removeBtn.classList.add("is-hidden");
                });
            }

            if (form && submitBtn) {
                form.addEventListener("submit", function () {
                    submitBtn.disabled = true;
                    submitBtn.textContent = "Đang lưu...";
                });
            }
        })();
        </script>
        <div class="customer-account-links">
            <a href="${pageContext.request.contextPath}/account/orders">Lịch sử đơn hàng</a>
            <a href="${pageContext.request.contextPath}/account/password/change">Đổi mật khẩu</a>
            <a href="${pageContext.request.contextPath}/cart">Đi tới giỏ hàng</a>
            <a href="${pageContext.request.contextPath}/account/logout">Đăng xuất</a>
        </div>
    </section>
</main>

<jsp:include page="../layouts/footer.jsp" />
