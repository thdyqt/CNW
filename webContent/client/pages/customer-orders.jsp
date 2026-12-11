<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<fmt:setLocale value="vi_VN" />

<jsp:include page="../layouts/header.jsp" />

<section class="customer-orders-page">
    <div class="container">
        <div class="orders-page-header">
            <div>
                <h1><i class="fa-solid fa-clock-rotate-left"></i> Lịch sử đơn hàng</h1>
                <p>Theo dõi trạng thái các tour bạn đã đặt với tài khoản <strong><c:out value="${customerUser.fullName}" /></strong>.</p>
            </div>
            <div class="orders-header-actions">
                <a href="${pageContext.request.contextPath}/account/profile" class="orders-outline-btn">
                    <i class="fa-regular fa-id-card"></i> Thông tin cá nhân
                </a>
                <a href="${pageContext.request.contextPath}/" class="orders-primary-btn">
                    <i class="fa-solid fa-compass"></i> Đặt thêm tour
                </a>
            </div>
        </div>

        <div class="orders-filter-tabs">
            <a href="${pageContext.request.contextPath}/account/orders"
               class="orders-tab-item ${empty statusFilter || statusFilter == 'all' ? 'active' : ''}">
                Tất cả <span class="tab-count">${totalCount}</span>
            </a>
            <a href="${pageContext.request.contextPath}/account/orders?status=initial"
               class="orders-tab-item ${statusFilter == 'initial' ? 'active' : ''}">
                Chờ duyệt <span class="tab-count">${initialCount}</span>
            </a>
            <a href="${pageContext.request.contextPath}/account/orders?status=done"
               class="orders-tab-item ${statusFilter == 'done' ? 'active' : ''}">
                Hoàn thành <span class="tab-count">${doneCount}</span>
            </a>
            <a href="${pageContext.request.contextPath}/account/orders?status=cancel"
               class="orders-tab-item ${statusFilter == 'cancel' ? 'active' : ''}">
                Đã hủy <span class="tab-count">${cancelCount}</span>
            </a>
        </div>

        <c:choose>
            <c:when test="${empty orderList}">
                <div class="orders-empty-card">
                    <div class="empty-icon">
                        <i class="fa-solid fa-suitcase-rolling"></i>
                    </div>
                    <h3>Chưa có đơn hàng nào</h3>
                    <p>
                        <c:choose>
                            <c:when test="${not empty statusFilter && statusFilter != 'all'}">
                                Không có đơn hàng nào ở trạng thái đã chọn.
                            </c:when>
                            <c:otherwise>
                                Bạn chưa có đơn đặt tour nào liên kết với số điện thoại hoặc email của tài khoản này.
                            </c:otherwise>
                        </c:choose>
                    </p>
                    <a href="${pageContext.request.contextPath}/" class="orders-primary-btn">Khám phá tour ngay</a>
                </div>
            </c:when>
            <c:otherwise>
                <div class="orders-history-list">
                    <c:forEach var="order" items="${orderList}">
                        <div class="order-history-card">
                            <div class="order-card-head">
                                <div class="order-code-group">
                                    <span class="order-code-label">Mã đơn:</span>
                                    <strong class="order-code-val">#<c:out value="${order.code}" /></strong>
                                    <span class="order-date-val">
                                        <i class="fa-regular fa-calendar"></i> ${order.createdAtFormatted}
                                    </span>
                                </div>
                                <div class="order-badges-group">
                                    <c:choose>
                                        <c:when test="${order.status == 'done' || order.status == 'success'}">
                                            <span class="order-badge badge-success">
                                                <i class="fa-solid fa-circle-check"></i> Hoàn thành
                                            </span>
                                        </c:when>
                                        <c:when test="${order.status == 'cancel'}">
                                            <span class="order-badge badge-danger">
                                                <i class="fa-solid fa-circle-xmark"></i> Đã hủy
                                            </span>
                                        </c:when>
                                        <c:when test="${order.status == 'processing'}">
                                            <span class="order-badge badge-info">
                                                <i class="fa-solid fa-spinner"></i> Đang xử lý
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="order-badge badge-warning">
                                                <i class="fa-solid fa-clock"></i> Chờ duyệt
                                            </span>
                                        </c:otherwise>
                                    </c:choose>

                                    <c:choose>
                                        <c:when test="${order.paymentStatus == 'paid'}">
                                            <span class="order-badge badge-paid">
                                                <i class="fa-solid fa-check-double"></i> Đã thanh toán
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="order-badge badge-unpaid">
                                                <i class="fa-solid fa-hourglass-half"></i> Chưa thanh toán
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>

                            <div class="order-card-items">
                                <c:forEach var="item" items="${order.items}">
                                    <c:set var="tourImg" value="${not empty item.avatar ? (item.avatar.startsWith('http') ? item.avatar : pageContext.request.contextPath.concat(item.avatar)) : pageContext.request.contextPath.concat('/public/assets/images/Product-1.jpg')}" />
                                    <div class="order-tour-row">
                                        <a href="${pageContext.request.contextPath}/tour/detail/${item.slug}" class="order-tour-thumb">
                                            <img src="${tourImg}" alt="${fn:escapeXml(item.name)}"
                                                 onerror="this.onerror=null;this.src='${pageContext.request.contextPath}/public/assets/images/Product-1.jpg';" />
                                        </a>
                                        <div class="order-tour-info">
                                            <a href="${pageContext.request.contextPath}/tour/detail/${item.slug}" class="order-tour-name">
                                                <c:out value="${item.name}" />
                                            </a>
                                            <div class="order-tour-meta">
                                                <c:if test="${not empty item.departureDateFormatted}">
                                                    <span><i class="fa-regular fa-calendar-days"></i> Khởi hành: <b>${item.departureDateFormatted}</b></span>
                                                </c:if>
                                                <c:if test="${not empty item.locationFromName}">
                                                    <span><i class="fa-solid fa-location-dot"></i> Tại: <b><c:out value="${item.locationFromName}" /></b></span>
                                                </c:if>
                                            </div>
                                            <div class="order-tour-quantities">
                                                <c:if test="${item.quantityAdult > 0}">
                                                    <span>Người lớn: <b>${item.quantityAdult}</b> x <fmt:formatNumber value="${item.priceNewAdult}" pattern="#,###" />đ</span>
                                                </c:if>
                                                <c:if test="${item.quantityChildren > 0}">
                                                    <span>Trẻ em: <b>${item.quantityChildren}</b> x <fmt:formatNumber value="${item.priceNewChildren}" pattern="#,###" />đ</span>
                                                </c:if>
                                                <c:if test="${item.quantityBaby > 0}">
                                                    <span>Em bé: <b>${item.quantityBaby}</b> x <fmt:formatNumber value="${item.priceNewBaby}" pattern="#,###" />đ</span>
                                                </c:if>
                                            </div>
                                        </div>
                                        <c:if test="${(order.status == 'done' || order.status == 'success') && not empty item.slug}">
                                            <div class="order-tour-review-cta">
                                                <a href="${pageContext.request.contextPath}/tour/detail/${item.slug}#tour-reviews-section" class="orders-review-btn">
                                                    <i class="fa-solid fa-star"></i> Đánh giá tour
                                                </a>
                                            </div>
                                        </c:if>
                                    </div>
                                </c:forEach>
                            </div>

                            <div class="order-card-foot">
                                <div class="order-foot-summary">
                                    <span class="payment-method-pill">
                                        <i class="fa-solid fa-wallet"></i> <c:out value="${order.paymentMethodName}" />
                                    </span>
                                    <c:if test="${order.discount > 0}">
                                        <span class="discount-pill">
                                            Giảm <fmt:formatNumber value="${order.discount}" pattern="#,###" />đ
                                            <c:if test="${not empty order.couponCode}">(${order.couponCode})</c:if>
                                        </span>
                                    </c:if>
                                </div>
                                <div class="order-foot-right">
                                    <div class="order-total-block">
                                        <span>Tổng tiền:</span>
                                        <strong><fmt:formatNumber value="${order.total}" pattern="#,###" />đ</strong>
                                    </div>
                                    <div class="order-foot-actions">
                                        <c:if test="${order.paymentMethod == 'vnpay' && order.paymentStatus != 'paid' && order.status != 'cancel'}">
                                            <a href="${pageContext.request.contextPath}/order/payment-vnpay?orderCode=${order.code}" class="orders-vnpay-btn">
                                                <i class="fa-solid fa-credit-card"></i> Thanh toán VNPay
                                            </a>
                                        </c:if>
                                        <a href="${pageContext.request.contextPath}/order/lookup?orderCode=${order.code}&phone=${order.phone}" class="orders-detail-btn">
                                            Xem chi tiết <i class="fa-solid fa-arrow-right"></i>
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</section>

<jsp:include page="../layouts/footer.jsp" />
