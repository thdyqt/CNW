<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>

<jsp:include page="../layouts/header.jsp" />

<jsp:include page="../mixins/box-breadcrumb.jsp" />

<div class="section-10">
    <div class="container">
        <div class="inner-wrap">
            <div class="inner-left">
                <div class="box-images">
                    <div class="inner-image-main">
                        <div class="swiper swiper-box-image-main">
                            <div class="swiper-wrapper">
                                <c:forEach var="image" items="${tourDetail.images}">
                                    <div class="swiper-slide">
                                        <div class="inner-image">
                                            <img alt="" src="${image}" />
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                    <div class="inner-image-thumb">
                        <div class="swiper swiper-box-image-thumb">
                            <div class="swiper-wrapper">
                                <c:forEach var="image" items="${tourDetail.images}">
                                    <div class="swiper-slide">
                                        <div class="inner-image">
                                            <img alt="" src="${image}" />
                                        </div>
                                    </div>
                                </c:forEach>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="box-tour-info">
                    <div class="inner-title">Thông Tin Tour</div>
                    <div class="inner-content">${tourDetail.information}</div>
                    <div class="inner-read-more">
                        <button class="button-outline" type="button">Xem tất cả</button>
                    </div>
                </div>

                <div class="box-tour-schedule">
                    <div class="inner-title-main">Lịch Trình Tour</div>
                    <div class="inner-list">
                        <c:forEach var="item" items="${tourDetail.schedules}">
                            <div class="inner-item">
                                <div class="inner-title">${item.title}</div>
                                <div class="inner-content">${item.description}</div>
                            </div>
                        </c:forEach>
                    </div>
                </div>

                <!-- Box Tour Reviews -->
                <div class="box-tour-reviews" id="tour-reviews-section">
                    <div class="inner-title-main">
                        <i class="fa-solid fa-comments"></i> Đánh Giá & Nhận Xét
                    </div>

                    <!-- Thống kê điểm số tổng quan -->
                    <div class="review-stats-card">
                        <div class="stats-overview">
                            <div class="score-large">
                                <c:choose>
                                    <c:when test="${ratingStats.totalReviews > 0}">${ratingStats.avgRating}</c:when>
                                    <c:otherwise>5.0</c:otherwise>
                                </c:choose>
                                <span class="score-max">/5</span>
                            </div>
                            <div class="stars-row">
                                <c:forEach begin="1" end="5" var="i">
                                    <c:choose>
                                        <c:when test="${ratingStats.avgRating >= i}">
                                            <i class="fa-solid fa-star" style="color: #FFD600;"></i>
                                        </c:when>
                                        <c:when test="${ratingStats.avgRating >= (i - 0.5)}">
                                            <i class="fa-solid fa-star-half-stroke" style="color: #FFD600;"></i>
                                        </c:when>
                                        <c:otherwise>
                                            <i class="fa-regular fa-star" style="color: #d1d5db;"></i>
                                        </c:otherwise>
                                    </c:choose>
                                </c:forEach>
                            </div>
                            <div class="total-text">
                                <c:choose>
                                    <c:when test="${ratingStats.totalReviews > 0}">
                                        Dựa trên ${ratingStats.totalReviews} đánh giá thực tế
                                    </c:when>
                                    <c:otherwise>Chưa có lượt đánh giá nào</c:otherwise>
                                </c:choose>
                            </div>
                        </div>

                        <div class="stats-bars">
                            <c:forEach var="star" items="${[5, 4, 3, 2, 1]}">
                                <c:set var="starCount" value="${star == 5 ? ratingStats.count5 : (star == 4 ? ratingStats.count4 : (star == 3 ? ratingStats.count3 : (star == 2 ? ratingStats.count2 : ratingStats.count1)))}" />
                                <c:set var="starPercent" value="${ratingStats.getPercent(starCount)}" />
                                <div class="bar-row">
                                    <span class="bar-label">${star} <i class="fa-solid fa-star" style="color: #FFD600; font-size: 12px;"></i></span>
                                    <div class="bar-track">
                                        <div class="bar-fill" style="width: ${starPercent}%;"></div>
                                    </div>
                                    <span class="bar-count">${starCount} (${starPercent}%)</span>
                                </div>
                            </c:forEach>
                        </div>
                    </div>

                    <!-- Khu vực kiểm tra điều kiện & Form gửi đánh giá -->
                    <div class="review-action-container">
                        <c:choose>
                            <c:when test="${empty customerUser}">
                                <div class="review-notice info">
                                    <i class="fa-solid fa-circle-info"></i>
                                    <div>Bạn đã tham gia tour này? Vui lòng <a href="${pageContext.request.contextPath}/account/login">Đăng nhập</a> tài khoản đã đặt tour để gửi đánh giá chuyến đi.</div>
                                </div>
                            </c:when>
                            <c:when test="${hasReviewed}">
                                <div class="review-notice success">
                                    <i class="fa-solid fa-circle-check"></i>
                                    <div>Bạn đã gửi đánh giá cho chuyến đi này. Bạn có thể xem, chỉnh sửa hoặc xóa đánh giá của mình ở danh sách bên dưới.</div>
                                </div>
                            </c:when>
                            <c:when test="${!canReview}">
                                <div class="review-notice warning">
                                    <i class="fa-solid fa-shield-halved"></i>
                                    <div>Để đảm bảo tính xác thực, tính năng đánh giá chỉ dành cho khách hàng đã đặt tour và đơn hàng ở trạng thái <strong>Hoàn thành</strong>.</div>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <!-- Form gửi đánh giá khi đã đủ điều kiện -->
                                <div class="review-form-card" id="form-create-review">
                                    <div class="form-title">
                                        <i class="fa-solid fa-pen-to-square"></i> Viết đánh giá cho chuyến đi của bạn
                                    </div>
                                    <div class="form-rating-picker">
                                        <span class="picker-label">Chất lượng chuyến đi:</span>
                                        <div class="star-rating-select" id="starRatingSelect">
                                            <i class="fa-solid fa-star active" data-rating="1"></i>
                                            <i class="fa-solid fa-star active" data-rating="2"></i>
                                            <i class="fa-solid fa-star active" data-rating="3"></i>
                                            <i class="fa-solid fa-star active" data-rating="4"></i>
                                            <i class="fa-solid fa-star active" data-rating="5"></i>
                                        </div>
                                        <span class="star-text-rating" id="starRatingText">5 sao - Rất tuyệt vời!</span>
                                        <input type="hidden" id="inputRatingValue" value="5" />
                                    </div>
                                    <div class="review-form-field">
                                        <textarea id="reviewCommentInput" class="review-textarea" rows="3" placeholder="Chia sẻ trải nghiệm chân thực của bạn về hướng dẫn viên, phương tiện di chuyển, bữa ăn, lịch trình tham quan..."></textarea>
                                    </div>
                                    <div class="review-form-actions">
                                        <button type="button" class="review-btn review-btn-primary btn-submit-review" id="btnSubmitReview" data-tour-id="${tourDetail.id}">
                                            <i class="fa-solid fa-paper-plane"></i> Gửi Đánh Giá
                                        </button>
                                    </div>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>

                    <!-- Danh sách đánh giá -->
                    <div class="reviews-list-container">
                        <div class="list-heading">
                            <span>Tất cả nhận xét (${ratingStats.totalReviews})</span>
                        </div>

                        <c:choose>
                            <c:when test="${empty reviewList}">
                                <div class="review-empty-state">
                                    <i class="fa-regular fa-comment-dots"></i>
                                    <p>Chưa có đánh giá nào cho chuyến đi này.</p>
                                    <span>Hãy là một trong những khách hàng đầu tiên chia sẻ cảm nhận sau khi hoàn thành chuyến đi!</span>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="rev" items="${reviewList}">
                                    <c:set var="revInitial" value="${not empty rev.userName ? fn:toUpperCase(fn:substring(fn:trim(rev.userName), 0, 1)) : 'K'}" />
                                    <c:set var="hasRevAvatar" value="${not empty rev.userAvatar and not fn:contains(rev.userAvatar, 'AvatarIcon')}" />
                                    <c:set var="revAvatarUrl" value="${rev.userAvatar.startsWith('http') ? rev.userAvatar : pageContext.request.contextPath.concat(rev.userAvatar)}" />
                                    <div class="review-item-card" id="review-item-${rev.id}">
                                        <div class="review-header">
                                            <div class="user-meta">
                                                <div class="review-avatar-badge">
                                                    <span>${revInitial}</span>
                                                    <c:if test="${hasRevAvatar}">
                                                        <img src="${revAvatarUrl}" alt="${fn:escapeXml(rev.userName)}" class="avatar-img" onerror="this.remove();" />
                                                    </c:if>
                                                </div>
                                                <div class="user-info">
                                                    <div class="name-badge-row">
                                                        <span class="user-name"><c:out value="${rev.userName}" /></span>
                                                        <span class="verified-badge"><i class="fa-solid fa-circle-check"></i> Đã trải nghiệm tour</span>
                                                    </div>
                                                    <div class="date-text">${rev.createdAtFormatted}</div>
                                                </div>
                                            </div>
                                            <div class="review-stars">
                                                <c:forEach begin="1" end="5" var="st">
                                                    <i class="fa-solid fa-star ${st <= rev.rating ? 'active' : ''}"></i>
                                                </c:forEach>
                                            </div>
                                        </div>

                                        <div class="review-body" id="review-body-${rev.id}">
                                            <p class="review-text"><c:out value="${rev.comment}" /></p>
                                        </div>

                                        <!-- Edit box cho đánh giá gốc (ẩn mặc định) -->
                                        <div class="edit-review-box d-none" id="edit-box-${rev.id}">
                                            <div class="edit-rating-picker">
                                                <span class="picker-label">Sửa số sao:</span>
                                                <div class="star-rating-select star-edit-select" data-target="edit-rating-${rev.id}">
                                                    <c:forEach begin="1" end="5" var="es">
                                                        <i class="fa-solid fa-star ${es <= rev.rating ? 'active' : ''}" data-rating="${es}"></i>
                                                    </c:forEach>
                                                </div>
                                                <input type="hidden" id="edit-rating-${rev.id}" value="${rev.rating}" />
                                            </div>
                                            <textarea class="review-textarea is-compact" id="edit-comment-${rev.id}" rows="3"><c:out value="${rev.comment}" /></textarea>
                                            <div class="review-inline-actions">
                                                <button type="button" class="review-btn review-btn-sm review-btn-secondary btn-cancel-edit" data-id="${rev.id}">Hủy</button>
                                                <button type="button" class="review-btn review-btn-sm review-btn-primary btn-save-edit" data-id="${rev.id}">Lưu thay đổi</button>
                                            </div>
                                        </div>

                                        <!-- Các nút thao tác -->
                                        <div class="review-actions-bar">
                                            <button type="button" class="btn-action-text btn-toggle-reply" data-id="${rev.id}">
                                                <i class="fa-solid fa-reply"></i> Trả lời
                                            </button>
                                            <c:if test="${(not empty customerUser && customerUser.id == rev.userId) || not empty currentAccountAdmin || not empty account}">
                                                <button type="button" class="btn-action-text text-edit btn-start-edit" data-id="${rev.id}">
                                                    <i class="fa-solid fa-pencil"></i> Chỉnh sửa
                                                </button>
                                                <button type="button" class="btn-action-text text-danger btn-delete-review" data-id="${rev.id}">
                                                    <i class="fa-solid fa-trash-can"></i> Xóa
                                                </button>
                                            </c:if>
                                        </div>

                                        <!-- Form nhập trả lời (ẩn mặc định) -->
                                        <div class="reply-input-box d-none" id="reply-box-${rev.id}">
                                            <textarea class="review-textarea is-compact" id="reply-comment-${rev.id}" rows="2" placeholder="Nhập câu trả lời hoặc trao đổi..."></textarea>
                                            <div class="review-inline-actions">
                                                <button type="button" class="review-btn review-btn-sm review-btn-secondary btn-cancel-reply" data-id="${rev.id}">Hủy</button>
                                                <button type="button" class="review-btn review-btn-sm review-btn-primary btn-send-reply" data-id="${rev.id}" data-tour-id="${tourDetail.id}">
                                                    <i class="fa-solid fa-paper-plane"></i> Gửi trả lời
                                                </button>
                                            </div>
                                        </div>

                                        <!-- Danh sách câu trả lời con (Replies) -->
                                        <c:if test="${not empty rev.replies}">
                                            <div class="replies-sub-list">
                                                <c:forEach var="reply" items="${rev.replies}">
                                                    <c:set var="repInitial" value="${not empty reply.userName ? fn:toUpperCase(fn:substring(fn:trim(reply.userName), 0, 1)) : 'K'}" />
                                                    <c:set var="hasRepAvatar" value="${not empty reply.userAvatar and not fn:contains(reply.userAvatar, 'AvatarIcon')}" />
                                                    <c:set var="repAvatarUrl" value="${reply.userAvatar.startsWith('http') ? reply.userAvatar : pageContext.request.contextPath.concat(reply.userAvatar)}" />
                                                    <div class="reply-sub-item ${reply.adminReply ? 'admin-reply-item' : ''}" id="review-item-${reply.id}">
                                                        <div class="reply-header">
                                                            <div class="user-meta">
                                                                <div class="review-avatar-badge is-sub ${reply.adminReply ? 'is-admin' : ''}">
                                                                    <c:choose>
                                                                        <c:when test="${reply.adminReply}">
                                                                            <i class="fa-solid fa-headset"></i>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span>${repInitial}</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                    <c:if test="${hasRepAvatar}">
                                                                        <img src="${repAvatarUrl}" alt="${fn:escapeXml(reply.userName)}" class="avatar-sub-img" onerror="this.remove();" />
                                                                    </c:if>
                                                                </div>
                                                                <div class="user-info">
                                                                    <div class="name-badge-row">
                                                                        <span class="user-name"><c:out value="${reply.userName}" /></span>
                                                                        <c:choose>
                                                                            <c:when test="${reply.adminReply}">
                                                                                <span class="admin-badge"><i class="fa-solid fa-headset"></i> Quản trị viên</span>
                                                                            </c:when>
                                                                            <c:otherwise>
                                                                                <span class="reply-badge">Khách hàng</span>
                                                                            </c:otherwise>
                                                                        </c:choose>
                                                                    </div>
                                                                    <div class="date-text">${reply.createdAtFormatted}</div>
                                                                </div>
                                                            </div>
                                                        </div>

                                                        <div class="reply-body" id="review-body-${reply.id}">
                                                            <p class="reply-text"><c:out value="${reply.comment}" /></p>
                                                        </div>

                                                        <!-- Edit box cho câu trả lời (ẩn mặc định) -->
                                                        <div class="edit-review-box d-none" id="edit-box-${reply.id}">
                                                            <textarea class="review-textarea is-compact" id="edit-comment-${reply.id}" rows="2"><c:out value="${reply.comment}" /></textarea>
                                                            <div class="review-inline-actions">
                                                                <button type="button" class="review-btn review-btn-sm review-btn-secondary btn-cancel-edit" data-id="${reply.id}">Hủy</button>
                                                                <button type="button" class="review-btn review-btn-sm review-btn-primary btn-save-edit" data-id="${reply.id}">Lưu thay đổi</button>
                                                            </div>
                                                        </div>

                                                        <c:if test="${(not empty customerUser && customerUser.id == reply.userId) || not empty currentAccountAdmin || not empty account}">
                                                            <div class="reply-actions-bar">
                                                                <button type="button" class="btn-action-text text-edit btn-start-edit" data-id="${reply.id}">
                                                                    <i class="fa-solid fa-pencil"></i> Sửa
                                                                </button>
                                                                <button type="button" class="btn-action-text text-danger btn-delete-review" data-id="${reply.id}">
                                                                    <i class="fa-solid fa-trash-can"></i> Xóa
                                                                </button>
                                                            </div>
                                                        </c:if>
                                                    </div>
                                                </c:forEach>
                                            </div>
                                        </c:if>
                                    </div>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>

            <div class="inner-right">
                <div class="box-tour-detail">
                    <div class="inner-title-main">Chuyến Đi Của Bạn</div>
                    <div class="inner-product">
                        <div class="inner-image">
                            <img alt="${tourDetail.name}" src="${tourDetail.avatar}" />
                        </div>
                        <div class="inner-info">
                            <div class="inner-title">${tourDetail.name}</div>
                            <div class="inner-rating">
                                <div class="inner-stars">
                                    <c:forEach begin="1" end="5" var="i">
                                        <c:choose>
                                            <c:when test="${ratingStats.avgRating >= i}">
                                                <i class="fa-solid fa-star" style="color: #FFD600;"></i>
                                            </c:when>
                                            <c:when test="${ratingStats.avgRating >= (i - 0.5)}">
                                                <i class="fa-solid fa-star-half-stroke" style="color: #FFD600;"></i>
                                            </c:when>
                                            <c:otherwise>
                                                <i class="fa-regular fa-star" style="color: #d1d5db;"></i>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:forEach>
                                </div>
                                <div class="inner-number">
                                    <c:choose>
                                        <c:when test="${ratingStats.totalReviews > 0}">
                                            ${ratingStats.avgRating}/5 (${ratingStats.totalReviews} lượt đánh giá)
                                        </c:when>
                                        <c:otherwise>
                                            Chưa có đánh giá
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div class="inner-meta">
                        <div class="inner-item">
                            <i class="fa-solid fa-ticket-simple"></i>
                            <span>Mã Tour: </span>
                            <span class="inner-highlight">${not empty tourDetail.code ? tourDetail.code : 'DUT00001'}</span>
                        </div>
                        <div class="inner-item">
                            <i class="fa-solid fa-calendar-days"></i>
                            <span>Thời Gian: </span>
                            <span class="inner-highlight">${tourDetail.time}</span>
                        </div>
                        <div class="inner-item">
                            <i class="fa-solid fa-car"></i>
                            <span>Phương Tiện: </span>
                            <span class="inner-highlight">${tourDetail.vehicle}</span>
                        </div>
                        <div class="inner-item">
                            <i class="fa-solid fa-calendar-days"></i>
                            <span>Ngày Khởi Hành: </span>
                            <span class="inner-highlight">${tourDetail.departureDateFormatted}</span>
                        </div>
                    </div>

                    <c:set var="isSoldOut" value="${tourDetail.stockAdult <= 0 && tourDetail.stockChildren <= 0 && tourDetail.stockBaby <= 0}" />

                    <c:if test="${isSoldOut}">
                        <div class="soldout-warning-card">
                            <div class="soldout-badge-title">
                                <i class="fa-solid fa-circle-exclamation"></i>
                                <span>Tour này hiện đã hết chỗ</span>
                            </div>
                            <p>Các chỗ trống của tour này đã được đăng ký hết. Quý khách vui lòng liên hệ hotline <a href="tel:${settingWebsiteInfo.phone}">${not empty settingWebsiteInfo.phone ? settingWebsiteInfo.phone : '1900 6868'}</a> để nhận thông báo khi có suất trống phát sinh hoặc chọn tour tương tự.</p>
                        </div>
                    </c:if>

                    <div class="inner-form">
                        <div class="inner-group">
                            <label class="inner-label" for="location-from">Khởi Hành Tại:</label>
                            <select id="location-from" location-from ${isSoldOut ? 'disabled' : ''}>
                                <c:forEach var="item" items="${cityList}">
                                    <option value="${item.id}">${item.name}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="inner-group">
                            <label class="inner-label" for="count">Số Lượng Hành Khách:</label>
                            <div class="inner-list">
                                <div class="inner-item">
                                    <label class="inner-item-label" for="stockAdult">Người lớn:</label>
                                    <div class="inner-item-input">
                                        <input id="stockAdult" min="0" max="${tourDetail.stockAdult}" value="${isSoldOut ? 0 : (tourDetail.stockAdult > 0 ? 1 : 0)}" name="stockAdult" type="number" input-stock-adult price="${tourDetail.priceNewAdult}" ${isSoldOut ? 'disabled' : ''} />
                                    </div>
                                    <div class="inner-price">
                                        <span stock-adult>${isSoldOut ? 0 : (tourDetail.stockAdult > 0 ? 1 : 0)}</span>
                                        <span> x </span>
                                        <span class="inner-highlight"><fmt:formatNumber value="${tourDetail.priceNewAdult}" pattern="#,###" /></span>
                                    </div>
                                </div>
                                <div class="inner-item">
                                    <label class="inner-item-label" for="stockChildren">Trẻ em:</label>
                                    <div class="inner-item-input">
                                        <input id="stockChildren" min="0" max="${tourDetail.stockChildren}" value="0" name="stockChildren" type="number" input-stock-children price="${tourDetail.priceNewChildren}" ${isSoldOut ? 'disabled' : ''} />
                                    </div>
                                    <div class="inner-price">
                                        <span stock-children>0</span>
                                        <span> x </span>
                                        <span class="inner-highlight"><fmt:formatNumber value="${tourDetail.priceNewChildren}" pattern="#,###" /></span>
                                    </div>
                                </div>
                                <div class="inner-item">
                                    <label class="inner-item-label" for="stockBaby">Em bé:</label>
                                    <div class="inner-item-input">
                                        <input id="stockBaby" min="0" max="${tourDetail.stockBaby}" value="0" name="stockBaby" type="number" input-stock-baby price="${tourDetail.priceNewBaby}" ${isSoldOut ? 'disabled' : ''} />
                                    </div>
                                    <div class="inner-price">
                                        <span stock-baby>0</span>
                                        <span> x </span>
                                        <span class="inner-highlight"><fmt:formatNumber value="${tourDetail.priceNewBaby}" pattern="#,###" /></span>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="inner-total">
                            <div class="inner-total-label">Tổng cộng</div>
                            <div class="inner-total-price" total-price>
                                <c:choose>
                                    <c:when test="${isSoldOut}">0đ</c:when>
                                    <c:otherwise><fmt:formatNumber value="${tourDetail.priceNewAdult}" pattern="#,###" />đ</c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                        <c:choose>
                            <c:when test="${isSoldOut}">
                                <button class="inner-button-add-cart disabled" type="button" disabled title="Tour đã hết chỗ">
                                    <i class="fa-solid fa-ban"></i> ĐÃ HẾT CHỖ
                                </button>
                            </c:when>
                            <c:otherwise>
                                <button class="inner-button-add-cart" type="button" tour-id="${tourDetail.id}">Thêm Vào Giỏ Hàng</button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<style>
/* Reviews Component Styles */
.box-tour-reviews {
    background: #ffffff;
    border-radius: 12px;
    padding: 24px;
    margin-top: 30px;
    box-shadow: 0 4px 16px rgba(0,0,0,0.06);
    border: 1px solid #eef2f6;
}
.box-tour-reviews .inner-title-main {
    color: var(--blue, #0d6efd);
    font-size: 20px;
    font-weight: 700;
    margin-bottom: 20px;
    display: flex;
    align-items: center;
    gap: 8px;
}
.review-stats-card {
    display: flex;
    align-items: center;
    background: #f8fafc;
    border-radius: 10px;
    padding: 20px 24px;
    margin-bottom: 24px;
    gap: 32px;
}
.stats-overview {
    text-align: center;
    min-width: 140px;
}
.stats-overview .score-large {
    font-size: 42px;
    font-weight: 800;
    color: #1e293b;
    line-height: 1;
}
.stats-overview .score-max {
    font-size: 18px;
    color: #64748b;
    font-weight: 500;
}
.stats-overview .stars-row {
    margin: 8px 0;
    font-size: 18px;
}
.stats-overview .total-text {
    font-size: 13px;
    color: #64748b;
}
.stats-bars {
    flex: 1;
}
.bar-row {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-bottom: 6px;
    font-size: 13px;
}
.bar-label {
    min-width: 38px;
    font-weight: 600;
    color: #334155;
}
.bar-track {
    flex: 1;
    height: 8px;
    background: #e2e8f0;
    border-radius: 999px;
    overflow: hidden;
}
.bar-fill {
    height: 100%;
    background: #FFD600;
    border-radius: 999px;
}
.bar-count {
    min-width: 60px;
    text-align: right;
    color: #64748b;
    font-size: 12px;
}
.review-notice {
    padding: 14px 18px;
    border-radius: 8px;
    display: flex;
    align-items: center;
    gap: 12px;
    font-size: 14px;
    margin-bottom: 24px;
}
.review-notice.info {
    background: #eff6ff;
    color: #1d4ed8;
    border-left: 4px solid #3b82f6;
}
.review-notice.warning {
    background: #fffbeb;
    color: #b45309;
    border-left: 4px solid #f59e0b;
}
.review-notice.success {
    background: #f0fdf4;
    color: #15803d;
    border-left: 4px solid #22c55e;
}
.review-form-card {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 10px;
    padding: 20px;
    margin-bottom: 24px;
}
.review-form-card .form-title {
    font-size: 16px;
    font-weight: 700;
    color: #1e293b;
    margin-bottom: 12px;
}
.form-rating-picker {
    display: flex;
    align-items: center;
    gap: 12px;
    margin-bottom: 14px;
    flex-wrap: wrap;
}
.form-rating-picker .picker-label {
    font-size: 14px;
    font-weight: 600;
    color: #334155;
}
.star-rating-select {
    display: inline-flex;
    gap: 4px;
    font-size: 22px;
    cursor: pointer;
}
.star-rating-select i {
    color: #d1d5db;
    transition: color 0.15s ease;
}
.star-rating-select i.active {
    color: #FFD600;
}
.star-text-rating {
    font-size: 13px;
    font-weight: 600;
    color: #f59e0b;
}
.review-form-field {
    width: 100%;
}
.review-textarea {
    display: block;
    width: 100%;
    min-height: 98px;
    padding: 12px 14px;
    border-radius: 8px;
    border: 1.5px solid #cbd5e1;
    background-color: #ffffff;
    color: #1e293b;
    font-family: inherit;
    font-size: 14px;
    line-height: 1.55;
    resize: vertical;
    transition: border-color 0.2s ease, box-shadow 0.2s ease;
}
.review-textarea.is-compact {
    min-height: 76px;
}
.review-textarea:focus {
    outline: none;
    border-color: var(--blue, #275B8C);
    box-shadow: 0 0 0 3px rgba(39, 91, 140, 0.14);
}
.review-textarea::placeholder {
    color: #94a3b8;
}
.review-form-actions,
.review-inline-actions {
    display: flex;
    align-items: center;
    justify-content: flex-end;
    gap: 10px;
    margin-top: 12px;
}
.edit-rating-picker {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-bottom: 10px;
    flex-wrap: wrap;
}
.edit-rating-picker .picker-label {
    font-size: 13px;
    font-weight: 600;
    color: #334155;
}
.review-btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 7px;
    padding: 10px 20px;
    font-family: inherit;
    font-size: 14px;
    font-weight: 600;
    line-height: 1.2;
    border-radius: 8px;
    border: 1px solid transparent;
    cursor: pointer;
    transition: all 0.2s ease;
}
.review-btn:disabled {
    opacity: 0.65;
    cursor: not-allowed;
}
.review-btn-sm {
    padding: 7px 14px;
    font-size: 13px;
    border-radius: 6px;
}
.review-btn-primary {
    background-color: var(--blue, #275B8C);
    color: #ffffff;
    box-shadow: 0 2px 6px rgba(39, 91, 140, 0.22);
}
.review-btn-primary:hover:not(:disabled) {
    background-color: #1e4870;
    transform: translateY(-1px);
    box-shadow: 0 4px 10px rgba(39, 91, 140, 0.28);
}
.review-btn-secondary {
    background-color: #ffffff;
    color: #475569;
    border-color: #cbd5e1;
}
.review-btn-secondary:hover:not(:disabled) {
    background-color: #f1f5f9;
    color: #1e293b;
}
.list-heading {
    font-size: 17px;
    font-weight: 700;
    color: #1e293b;
    border-bottom: 2px solid #f1f5f9;
    padding-bottom: 10px;
    margin-bottom: 16px;
}
.review-empty-state {
    text-align: center;
    padding: 36px 20px;
    color: #64748b;
}
.review-empty-state i {
    font-size: 40px;
    margin-bottom: 10px;
    color: #94a3b8;
}
.review-item-card {
    border-bottom: 1px solid #f1f5f9;
    padding: 18px 0;
}
.review-item-card:last-child {
    border-bottom: none;
}
.review-header {
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    gap: 12px;
    margin-bottom: 10px;
}
.user-meta {
    display: flex;
    align-items: center;
    gap: 12px;
}
.review-avatar-badge {
    position: relative;
    width: 44px;
    height: 44px;
    min-width: 44px;
    border-radius: 50%;
    background: linear-gradient(135deg, #275B8C 0%, #3b82f6 100%);
    color: #ffffff;
    font-size: 17px;
    font-weight: 700;
    display: flex;
    align-items: center;
    justify-content: center;
    overflow: hidden;
    border: 2px solid #e2e8f0;
    user-select: none;
}
.review-avatar-badge.is-sub {
    width: 34px;
    height: 34px;
    min-width: 34px;
    font-size: 13px;
}
.review-avatar-badge.is-admin {
    background: linear-gradient(135deg, #0f766e 0%, #0284c7 100%);
}
.avatar-img,
.avatar-sub-img {
    position: absolute;
    inset: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
    border-radius: 50%;
}
.name-badge-row {
    display: flex;
    align-items: center;
    gap: 8px;
    flex-wrap: wrap;
}
.user-name {
    font-weight: 700;
    font-size: 15px;
    color: #1e293b;
}
.verified-badge {
    background: #dcfce7;
    color: #166534;
    font-size: 11px;
    font-weight: 600;
    padding: 3px 9px;
    border-radius: 999px;
    display: inline-flex;
    align-items: center;
    gap: 4px;
}
.date-text {
    font-size: 12px;
    color: #94a3b8;
    margin-top: 2px;
}
.review-stars {
    font-size: 14px;
    white-space: nowrap;
}
.review-stars i {
    color: #d1d5db;
}
.review-stars i.active {
    color: #FFD600;
}
.review-body .review-text {
    font-size: 14px;
    line-height: 1.65;
    color: #334155;
    margin: 0;
    white-space: pre-line;
}
.review-actions-bar {
    display: flex;
    gap: 16px;
    margin-top: 10px;
}
.btn-action-text {
    background: none;
    border: none;
    color: #64748b;
    font-family: inherit;
    font-size: 13px;
    font-weight: 600;
    cursor: pointer;
    display: inline-flex;
    align-items: center;
    gap: 5px;
    padding: 4px 0;
    transition: color 0.15s;
}
.btn-action-text:hover {
    color: var(--blue, #275B8C);
}
.btn-action-text.text-edit:hover {
    color: #0284c7;
}
.btn-action-text.text-danger:hover {
    color: #dc2626;
}
.reply-input-box, .edit-review-box {
    margin-top: 12px;
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 10px;
    padding: 14px;
}
.replies-sub-list {
    margin-top: 14px;
    margin-left: 28px;
    border-left: 2px solid #e2e8f0;
    padding-left: 18px;
    display: flex;
    flex-direction: column;
    gap: 12px;
}
.reply-sub-item {
    background: #f8fafc;
    border-radius: 8px;
    padding: 12px 14px;
    border: 1px solid #eef2f6;
}
.reply-sub-item.admin-reply-item {
    background: #f0f7ff;
    border-color: #bae6fd;
}
.admin-badge {
    background: #dbeafe;
    color: #1e40af;
    font-size: 11px;
    font-weight: 700;
    padding: 2px 8px;
    border-radius: 999px;
    display: inline-flex;
    align-items: center;
    gap: 4px;
}
.reply-badge {
    background: #f1f5f9;
    color: #475569;
    font-size: 11px;
    font-weight: 600;
    padding: 2px 8px;
    border-radius: 999px;
}
.reply-body .reply-text {
    font-size: 13.5px;
    color: #334155;
    margin: 8px 0 0 0;
    line-height: 1.55;
    white-space: pre-line;
}
.reply-actions-bar {
    display: flex;
    gap: 12px;
    margin-top: 6px;
}
.d-none {
    display: none !important;
}
@media (max-width: 767.98px) {
    .review-stats-card {
        flex-direction: column;
        gap: 16px;
    }
    .replies-sub-list {
        margin-left: 10px;
        padding-left: 10px;
    }
}
</style>

<script>
document.addEventListener("DOMContentLoaded", function () {
    const contextPath = "${pageContext.request.contextPath}";

    // Rating star text mapper
    const starLabels = {
        1: "1 sao - Rất không hài lòng",
        2: "2 sao - Chưa hài lòng",
        3: "3 sao - Bình thường",
        4: "4 sao - Rất tốt",
        5: "5 sao - Rất tuyệt vời!"
    };

    // Rating Picker Logic (Form tạo mới)
    const starSelect = document.getElementById("starRatingSelect");
    const starText = document.getElementById("starRatingText");
    const inputRating = document.getElementById("inputRatingValue");

    if (starSelect) {
        const stars = starSelect.querySelectorAll("i");
        stars.forEach(s => {
            s.addEventListener("mouseover", function () {
                const r = parseInt(this.getAttribute("data-rating"));
                highlightStars(stars, r);
                if (starText) starText.textContent = starLabels[r] || (r + " sao");
            });
            s.addEventListener("click", function () {
                const r = parseInt(this.getAttribute("data-rating"));
                inputRating.value = r;
                highlightStars(stars, r);
                if (starText) starText.textContent = starLabels[r] || (r + " sao");
            });
        });
        starSelect.addEventListener("mouseleave", function () {
            const current = parseInt(inputRating.value) || 5;
            highlightStars(stars, current);
            if (starText) starText.textContent = starLabels[current] || (current + " sao");
        });
    }

    function highlightStars(starsList, rating) {
        starsList.forEach(st => {
            const r = parseInt(st.getAttribute("data-rating"));
            if (r <= rating) {
                st.classList.add("active");
            } else {
                st.classList.remove("active");
            }
        });
    }

    // Rating Picker Logic trong form Edit
    document.querySelectorAll(".star-edit-select").forEach(sel => {
        const targetInputId = sel.getAttribute("data-target");
        const hiddenInput = document.getElementById(targetInputId);
        const editStars = sel.querySelectorAll("i");

        editStars.forEach(es => {
            es.addEventListener("click", function () {
                const r = parseInt(this.getAttribute("data-rating"));
                if (hiddenInput) hiddenInput.value = r;
                highlightStars(editStars, r);
            });
        });
    });

    // 1. Gửi đánh giá mới
    const btnSubmitReview = document.getElementById("btnSubmitReview");
    if (btnSubmitReview) {
        btnSubmitReview.addEventListener("click", async function () {
            const tourId = this.getAttribute("data-tour-id");
            const rating = inputRating ? inputRating.value : 5;
            const commentInput = document.getElementById("reviewCommentInput");
            const comment = commentInput ? commentInput.value.trim() : "";

            if (!comment) {
                Swal.fire({
                    icon: "warning",
                    title: "Thông báo",
                    text: "Vui lòng nhập nội dung đánh giá của bạn!"
                });
                return;
            }

            btnSubmitReview.disabled = true;
            btnSubmitReview.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Đang gửi...';

            try {
                const res = await fetch(contextPath + "/review/create", {
                    method: "POST",
                    headers: { "Content-Type": "application/json" },
                    body: JSON.stringify({
                        tourId: parseInt(tourId),
                        rating: parseInt(rating),
                        comment: comment
                    })
                });
                const data = await res.json();

                if (data.code === "success") {
                    Swal.fire({
                        icon: "success",
                        title: "Thành công!",
                        text: data.message,
                        timer: 1800,
                        showConfirmButton: false
                    }).then(() => {
                        window.location.reload();
                    });
                } else {
                    Swal.fire({
                        icon: "error",
                        title: "Không thể gửi đánh giá",
                        text: data.message || "Đã có lỗi xảy ra."
                    });
                    btnSubmitReview.disabled = false;
                    btnSubmitReview.innerHTML = '<i class="fa-solid fa-paper-plane"></i> Gửi Đánh Giá';
                }
            } catch (err) {
                console.error(err);
                Swal.fire({
                    icon: "error",
                    title: "Lỗi kết nối",
                    text: "Không thể kết nối đến máy chủ. Vui lòng thử lại!"
                });
                btnSubmitReview.disabled = false;
                btnSubmitReview.innerHTML = '<i class="fa-solid fa-paper-plane"></i> Gửi Đánh Giá';
            }
        });
    }

    // 2. Toggle Form Trả lời
    document.querySelectorAll(".btn-toggle-reply").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");
            const box = document.getElementById("reply-box-" + id);
            if (box) {
                box.classList.toggle("d-none");
                if (!box.classList.contains("d-none")) {
                    const ta = box.querySelector("textarea");
                    if (ta) ta.focus();
                }
            }
        });
    });

    // Hủy form trả lời
    document.querySelectorAll(".btn-cancel-reply").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");
            const box = document.getElementById("reply-box-" + id);
            if (box) box.classList.add("d-none");
        });
    });

    // Gửi phản hồi / trả lời
    document.querySelectorAll(".btn-send-reply").forEach(btn => {
        btn.addEventListener("click", async function () {
            const parentId = this.getAttribute("data-id");
            const tourId = this.getAttribute("data-tour-id");
            const textarea = document.getElementById("reply-comment-" + parentId);
            const comment = textarea ? textarea.value.trim() : "";

            if (!comment) {
                Swal.fire({
                    icon: "warning",
                    title: "Thông báo",
                    text: "Vui lòng nhập nội dung câu trả lời!"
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
                        title: "Thành công!",
                        text: data.message,
                        timer: 1500,
                        showConfirmButton: false
                    }).then(() => {
                        window.location.reload();
                    });
                } else if (data.code === "unauthenticated") {
                    Swal.fire({
                        icon: "info",
                        title: "Yêu cầu đăng nhập",
                        text: data.message,
                        confirmButtonText: "Đăng nhập ngay"
                    }).then(r => {
                        if (r.isConfirmed) {
                            window.location.href = contextPath + "/account/login";
                        }
                    });
                    btn.disabled = false;
                } else {
                    Swal.fire({
                        icon: "error",
                        title: "Lỗi",
                        text: data.message || "Không thể gửi câu trả lời."
                    });
                    btn.disabled = false;
                }
            } catch (err) {
                console.error(err);
                btn.disabled = false;
            }
        });
    });

    // 3. Mở Form Chỉnh sửa
    document.querySelectorAll(".btn-start-edit").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");
            const editBox = document.getElementById("edit-box-" + id);
            const bodyBox = document.getElementById("review-body-" + id);

            if (editBox) editBox.classList.remove("d-none");
            if (bodyBox) bodyBox.classList.add("d-none");
        });
    });

    // Hủy Chỉnh sửa
    document.querySelectorAll(".btn-cancel-edit").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");
            const editBox = document.getElementById("edit-box-" + id);
            const bodyBox = document.getElementById("review-body-" + id);

            if (editBox) editBox.classList.add("d-none");
            if (bodyBox) bodyBox.classList.remove("d-none");
        });
    });

    // Lưu chỉnh sửa
    document.querySelectorAll(".btn-save-edit").forEach(btn => {
        btn.addEventListener("click", async function () {
            const id = this.getAttribute("data-id");
            const commentInput = document.getElementById("edit-comment-" + id);
            const ratingInput = document.getElementById("edit-rating-" + id);

            const comment = commentInput ? commentInput.value.trim() : "";
            const rating = ratingInput ? parseInt(ratingInput.value) : 5;

            if (!comment) {
                Swal.fire({
                    icon: "warning",
                    title: "Thông báo",
                    text: "Nội dung nhận xét không được để trống!"
                });
                return;
            }

            btn.disabled = true;

            try {
                const res = await fetch(contextPath + "/review/edit", {
                    method: "POST",
                    headers: { "Content-Type": "application/json" },
                    body: JSON.stringify({
                        reviewId: parseInt(id),
                        rating: rating,
                        comment: comment
                    })
                });
                const data = await res.json();

                if (data.code === "success") {
                    Swal.fire({
                        icon: "success",
                        title: "Đã cập nhật!",
                        text: data.message,
                        timer: 1500,
                        showConfirmButton: false
                    }).then(() => {
                        window.location.reload();
                    });
                } else {
                    Swal.fire({
                        icon: "error",
                        title: "Lỗi cập nhật",
                        text: data.message || "Không thể cập nhật đánh giá."
                    });
                    btn.disabled = false;
                }
            } catch (err) {
                console.error(err);
                btn.disabled = false;
            }
        });
    });

    // 4. Xóa đánh giá
    document.querySelectorAll(".btn-delete-review").forEach(btn => {
        btn.addEventListener("click", function () {
            const id = this.getAttribute("data-id");

            Swal.fire({
                title: "Xác nhận xóa?",
                text: "Bạn có chắc chắn muốn xóa đánh giá này không? Thao tác này sẽ ẩn nội dung và các câu trả lời liên quan.",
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
