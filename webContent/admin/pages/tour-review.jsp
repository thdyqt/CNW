<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<fmt:setLocale value="vi_VN" />

<jsp:include page="../layouts/header.jsp" />
<c:set var="loggedInAdmin" value="${not empty sessionScope.account ? sessionScope.account : currentAccountAdmin}" />

<div class="d-flex align-items-center justify-content-between mb-4 flex-wrap" style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
    <div>
        <h1 class="box-title" style="margin: 0; font-size: 24px; color: #1e293b;">Đánh giá tour</h1>
        <div style="color: #64748b; font-size: 14px; margin-top: 4px;">
            Quản lý và phản hồi nhận xét của khách hàng cho tour: <strong>${tour.name}</strong>
        </div>
    </div>
    <div style="display: flex; gap: 10px;">
        <a href="${pageContext.request.contextPath}/${pathAdmin}/tour/list" class="btn btn-secondary" style="background: #64748b; color: white; padding: 8px 16px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 600;">
            <i class="fa-solid fa-arrow-left"></i> Danh sách tour
        </a>
        <a href="${pageContext.request.contextPath}/tour/detail/${tour.slug}" target="_blank" class="btn btn-outline-primary" style="border: 1px solid #0d6efd; color: #0d6efd; padding: 8px 16px; border-radius: 6px; text-decoration: none; font-size: 13px; font-weight: 600;">
            <i class="fa-solid fa-arrow-up-right-from-square"></i> Xem trên Web
        </a>
    </div>
</div>

<!-- Thẻ tổng quan Tour & Điểm đánh giá -->
<div class="card mb-4" style="background: white; border-radius: 10px; padding: 20px; box-shadow: 0 2px 10px rgba(0,0,0,0.05); margin-bottom: 24px;">
    <div style="display: flex; gap: 24px; flex-wrap: wrap; align-items: center;">
        <img src="${tour.avatar}" alt="${tour.name}" style="width: 130px; height: 95px; border-radius: 8px; object-fit: cover;" />
        <div style="flex: 1; min-width: 250px;">
            <div style="font-size: 12px; font-weight: 700; color: #0d6efd; text-transform: uppercase;">Mã: ${tour.code}</div>
            <h3 style="font-size: 18px; margin: 4px 0 8px 0; color: #1e293b; font-weight: 700;">${tour.name}</h3>
            <div style="color: #64748b; font-size: 13px;">
                <span><i class="fa-regular fa-clock"></i> ${tour.time}</span>
                <span style="margin: 0 8px;">•</span>
                <span><i class="fa-solid fa-plane-departure"></i> Khởi hành: ${tour.departureDateFormatted}</span>
            </div>
        </div>
        <div style="display: flex; gap: 30px; border-left: 1px solid #e2e8f0; padding-left: 24px; align-items: center;">
            <div style="text-align: center;">
                <div style="font-size: 38px; font-weight: 800; color: #1e293b; line-height: 1;">
                    ${ratingStats.avgRating}
                    <span style="font-size: 18px; color: #64748b; font-weight: 500;">/5</span>
                </div>
                <div style="color: #f59e0b; font-size: 14px; margin: 5px 0;">
                    <c:forEach begin="1" end="5" var="i">
                        <c:choose>
                            <c:when test="${ratingStats.avgRating >= i}">
                                <i class="fa-solid fa-star"></i>
                            </c:when>
                            <c:when test="${ratingStats.avgRating >= (i - 0.5)}">
                                <i class="fa-solid fa-star-half-stroke"></i>
                            </c:when>
                            <c:otherwise>
                                <i class="fa-regular fa-star" style="color: #cbd5e1;"></i>
                            </c:otherwise>
                        </c:choose>
                    </c:forEach>
                </div>
                <div style="font-size: 12px; color: #64748b; font-weight: 600;">
                    ${ratingStats.totalReviews} lượt đánh giá
                </div>
            </div>

            <div style="min-width: 190px;">
                <c:forEach var="star" items="${[5, 4, 3, 2, 1]}">
                    <c:set var="starCount" value="${star == 5 ? ratingStats.count5 : (star == 4 ? ratingStats.count4 : (star == 3 ? ratingStats.count3 : (star == 2 ? ratingStats.count2 : ratingStats.count1)))}" />
                    <c:set var="starPercent" value="${ratingStats.getPercent(starCount)}" />
                    <div style="display: flex; align-items: center; gap: 8px; font-size: 12px; margin-bottom: 4px;">
                        <span style="min-width: 30px; display: inline-flex; align-items: center; gap: 3px; white-space: nowrap; flex-shrink: 0; font-weight: 600;">${star} <i class="fa-solid fa-star" style="color: #f59e0b; font-size: 10px;"></i></span>
                        <div style="flex: 1; height: 6px; background: #e2e8f0; border-radius: 99px; overflow: hidden;">
                            <div style="height: 100%; width: ${starPercent}%; background: #f59e0b; border-radius: 99px;"></div>
                        </div>
                        <span style="color: #64748b; font-size: 11px; width: 24px; text-align: right; flex-shrink: 0;">${starCount}</span>
                    </div>
                </c:forEach>
            </div>
        </div>
    </div>
</div>

<!-- Danh sách đánh giá chi tiết -->
<div class="card" style="background: white; border-radius: 10px; padding: 24px; box-shadow: 0 2px 10px rgba(0,0,0,0.05);">
    <div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e2e8f0; padding-bottom: 14px; margin-bottom: 16px;">
        <h2 style="font-size: 16px; font-weight: 700; color: #1e293b; margin: 0;">
            <i class="fa-solid fa-comments mr-1"></i> Danh sách nhận xét (${ratingStats.totalReviews})
        </h2>
    </div>

    <c:choose>
        <c:when test="${empty reviewList}">
            <div style="text-align: center; padding: 40px 20px; color: #64748b;">
                <i class="fa-regular fa-comment-dots" style="font-size: 42px; color: #cbd5e1; margin-bottom: 12px;"></i>
                <p style="font-size: 15px; margin: 0; font-weight: 500;">Tour này hiện chưa nhận được đánh giá nào từ khách hàng.</p>
                <span style="font-size: 13px; color: #94a3b8;">Khách hàng sau khi hoàn thành chuyến đi sẽ có thể gửi đánh giá tại trang chi tiết tour.</span>
            </div>
        </c:when>
        <c:otherwise>
            <div class="admin-review-list">
                <c:forEach var="rev" items="${reviewList}">
                    <c:set var="revInitial" value="${not empty rev.userName ? fn:toUpperCase(fn:substring(fn:trim(rev.userName), 0, 1)) : 'K'}" />
                    <c:set var="hasRevAvatar" value="${not empty rev.userAvatar and not fn:contains(rev.userAvatar, 'AvatarIcon')}" />
                    <c:set var="revAvatarUrl" value="${rev.userAvatar.startsWith('http') ? rev.userAvatar : pageContext.request.contextPath.concat(rev.userAvatar)}" />
                    <div class="admin-review-item" id="admin-rev-${rev.id}" style="border: 1px solid #e2e8f0; border-radius: 8px; padding: 18px; margin-bottom: 16px; background: #fafafa;">
                        <div style="display: flex; justify-content: space-between; align-items: flex-start; margin-bottom: 10px;">
                            <div style="display: flex; gap: 12px; align-items: center;">
                                <div style="position: relative; width: 42px; height: 42px; min-width: 42px; border-radius: 50%; background: linear-gradient(135deg, #275B8C 0%, #3b82f6 100%); color: #fff; font-weight: 700; font-size: 16px; display: flex; align-items: center; justify-content: center; overflow: hidden;">
                                    <span>${revInitial}</span>
                                    <c:if test="${hasRevAvatar}">
                                        <img src="${revAvatarUrl}" alt="${fn:escapeXml(rev.userName)}" style="position: absolute; inset: 0; width: 100%; height: 100%; border-radius: 50%; object-fit: cover;" onerror="this.remove();" />
                                    </c:if>
                                </div>
                                <div>
                                    <div style="display: flex; align-items: center; gap: 8px;">
                                        <span style="font-weight: 700; color: #1e293b; font-size: 15px;"><c:out value="${rev.userName}" /></span>
                                        <c:if test="${not empty rev.orderCode}">
                                            <span style="background: #e0f2fe; color: #0369a1; font-size: 11px; padding: 2px 7px; border-radius: 4px; font-weight: 600;">
                                                Đơn #${rev.orderCode}
                                            </span>
                                        </c:if>
                                    </div>
                                    <div style="color: #94a3b8; font-size: 12px; margin-top: 2px;">
                                        ${rev.createdAtFormatted}
                                    </div>
                                </div>
                            </div>
                            <div style="text-align: right;">
                                <div style="color: #f59e0b; font-size: 14px;">
                                    <c:forEach begin="1" end="5" var="s">
                                        <i class="fa-solid fa-star ${s <= rev.rating ? '' : 'fa-regular'}" style="${s <= rev.rating ? 'color: #f59e0b;' : 'color: #cbd5e1;'}"></i>
                                    </c:forEach>
                                    <span style="font-weight: 700; margin-left: 4px; color: #1e293b; font-size: 13px;">${rev.rating}/5</span>
                                </div>
                            </div>
                        </div>

                        <!-- Nội dung nhận xét -->
                        <div style="background: white; border-radius: 6px; padding: 12px 14px; border: 1px solid #eef2f6; font-size: 14px; color: #334155; line-height: 1.5; margin-bottom: 12px;">
                            ${rev.comment}
                        </div>

                        <!-- Nút thao tác Admin -->
                        <div style="display: flex; gap: 10px; align-items: center;">
                            <button type="button" class="btn-admin-reply" data-id="${rev.id}" style="background: #0d6efd; color: white; border: none; padding: 5px 12px; border-radius: 5px; font-size: 12px; cursor: pointer; font-weight: 600;">
                                <i class="fa-solid fa-reply"></i> Phản hồi với tư cách Quản trị viên
                            </button>
                            <button type="button" class="btn-admin-delete" data-id="${rev.id}" style="background: #fee2e2; color: #b91c1c; border: 1px solid #fca5a5; padding: 5px 12px; border-radius: 5px; font-size: 12px; cursor: pointer; font-weight: 600;">
                                <i class="fa-solid fa-trash-can"></i> Xóa đánh giá
                            </button>
                        </div>

                        <!-- Khung form reply của Admin (ẩn mặc định) -->
                        <div class="admin-reply-box" id="admin-reply-box-${rev.id}" style="display: none; margin-top: 14px; background: white; border: 1px solid #cbd5e1; border-radius: 6px; padding: 12px;">
                            <div style="font-size: 13px; font-weight: 700; color: #0d6efd; margin-bottom: 8px;">
                                <i class="fa-solid fa-shield-halved"></i> Trả lời của Ban quản trị:
                            </div>
                            <textarea id="admin-reply-input-${rev.id}" class="form-control" rows="2" style="width: 100%; border: 1px solid #cbd5e1; border-radius: 5px; padding: 8px; font-size: 13px; margin-bottom: 8px;" placeholder="Nhập lời cảm ơn hoặc giải đáp thắc mắc cho khách hàng..."></textarea>
                            <div style="display: flex; justify-content: flex-end; gap: 8px;">
                                <button type="button" class="btn-cancel-admin-reply" data-id="${rev.id}" style="background: #e2e8f0; color: #475569; border: none; padding: 6px 14px; border-radius: 5px; font-size: 12px; cursor: pointer;">Hủy</button>
                                <button type="button" class="btn-send-admin-reply" data-id="${rev.id}" data-tour-id="${tour.id}" style="background: #0d6efd; color: white; border: none; padding: 6px 16px; border-radius: 5px; font-size: 12px; cursor: pointer; font-weight: 600;">
                                    <i class="fa-solid fa-paper-plane"></i> Gửi phản hồi
                                </button>
                            </div>
                        </div>

                        <!-- Danh sách các câu trả lời con (Replies) -->
                        <c:if test="${not empty rev.replies}">
                            <div style="margin-top: 14px; margin-left: 20px; border-left: 2px solid #cbd5e1; padding-left: 16px;">
                                <c:forEach var="reply" items="${rev.replies}">
                                    <div id="admin-rev-${reply.id}" style="background: ${reply.adminReply ? '#f0f9ff' : 'white'}; border: 1px solid ${reply.adminReply ? '#bae6fd' : '#e2e8f0'}; border-radius: 6px; padding: 10px 14px; margin-bottom: 8px;">
                                        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 6px;">
                                            <div style="display: flex; align-items: center; gap: 8px;">
                                                <span style="font-weight: 700; font-size: 13px; color: #1e293b;">${reply.userName}</span>
                                                <c:choose>
                                                    <c:when test="${reply.adminReply}">
                                                        <span style="background: #dbeafe; color: #1e40af; font-size: 11px; font-weight: 700; padding: 1px 6px; border-radius: 4px;">
                                                            <i class="fa-solid fa-shield-halved"></i> Quản trị viên
                                                        </span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span style="background: #f1f5f9; color: #475569; font-size: 11px; padding: 1px 6px; border-radius: 4px;">Khách hàng</span>
                                                    </c:otherwise>
                                                </c:choose>
                                                <span style="color: #94a3b8; font-size: 11px;">${reply.createdAtFormatted}</span>
                                            </div>
                                            <button type="button" class="btn-admin-delete" data-id="${reply.id}" style="background: none; border: none; color: #dc2626; font-size: 12px; cursor: pointer;" title="Xóa phản hồi này">
                                                <i class="fa-solid fa-trash-can"></i>
                                            </button>
                                        </div>
                                        <div style="font-size: 13px; color: #334155; line-height: 1.5;">
                                            ${reply.comment}
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </c:if>
                    </div>
                </c:forEach>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<script>
document.addEventListener("DOMContentLoaded", function () {
    const contextPath = "${pageContext.request.contextPath}";

    // Toggle box phản hồi
    document.querySelectorAll(".btn-admin-reply").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");
            const box = document.getElementById("admin-reply-box-" + id);
            if (box) {
                box.style.display = (box.style.display === "none" || box.style.display === "") ? "block" : "none";
                if (box.style.display === "block") {
                    const ta = document.getElementById("admin-reply-input-" + id);
                    if (ta) ta.focus();
                }
            }
        });
    });

    // Hủy box phản hồi
    document.querySelectorAll(".btn-cancel-admin-reply").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");
            const box = document.getElementById("admin-reply-box-" + id);
            if (box) box.style.display = "none";
        });
    });

    // Gửi phản hồi Admin
    document.querySelectorAll(".btn-send-admin-reply").forEach(btn => {
        btn.addEventListener("click", async function () {
            const parentId = this.getAttribute("data-id");
            const tourId = this.getAttribute("data-tour-id");
            const input = document.getElementById("admin-reply-input-" + parentId);
            const comment = input ? input.value.trim() : "";

            if (!comment) {
                Swal.fire({
                    icon: "warning",
                    title: "Thông báo",
                    text: "Vui lòng nhập nội dung phản hồi của Quản trị viên!"
                });
                return;
            }

            btn.disabled = true;

            try {
                const res = await fetch(contextPath + "/review/reply", {
                    method: "POST",
                    headers: { "Content-Type": "application/json" },
                    body: JSON.stringify({
                        parentId: parseInt(parentId),
                        tourId: parseInt(tourId),
                        comment: comment
                    })
                });
                const data = await res.json();

                if (data.code === "success") {
                    Swal.fire({
                        icon: "success",
                        title: "Đã phản hồi!",
                        text: "Câu trả lời của bạn đã được xuất bản công khai.",
                        timer: 1500,
                        showConfirmButton: false
                    }).then(() => {
                        window.location.reload();
                    });
                } else {
                    Swal.fire({
                        icon: "error",
                        title: "Lỗi",
                        text: data.message || "Không thể gửi phản hồi."
                    });
                    btn.disabled = false;
                }
            } catch (err) {
                console.error(err);
                btn.disabled = false;
            }
        });
    });

    // Xóa đánh giá / phản hồi
    document.querySelectorAll(".btn-admin-delete").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");

            Swal.fire({
                title: "Xác nhận xóa?",
                text: "Bạn có chắc chắn muốn xóa đánh giá này? Toàn bộ các phản hồi liên quan cũng sẽ bị ẩn.",
                icon: "warning",
                showCancelButton: true,
                confirmButtonColor: "#d33",
                cancelButtonColor: "#3085d6",
                confirmButtonText: "Đồng ý xóa",
                cancelButtonText: "Hủy"
            }).then(async (result) => {
                if (result.isConfirmed) {
                    try {
                        const res = await fetch(contextPath + "/review/delete", {
                            method: "POST",
                            headers: { "Content-Type": "application/json" },
                            body: JSON.stringify({ reviewId: parseInt(id) })
                        });
                        const data = await res.json();

                        if (data.code === "success") {
                            Swal.fire({
                                icon: "success",
                                title: "Đã xóa!",
                                text: data.message,
                                timer: 1500,
                                showConfirmButton: false
                            }).then(() => {
                                window.location.reload();
                            });
                        } else {
                            Swal.fire({
                                icon: "error",
                                title: "Lỗi",
                                text: data.message || "Không thể xóa đánh giá."
                            });
                        }
                    } catch (err) {
                        console.error(err);
                    }
                }
            });
        });
    });
});
</script>

<jsp:include page="../layouts/footer.jsp" />
