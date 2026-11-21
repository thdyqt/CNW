package controller;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ObjectNode;
import model.BEAN.Account;
import model.BEAN.TourRatingStats;
import model.BEAN.TourReview;
import model.BEAN.User;
import model.BO.TourReviewBO;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.BufferedReader;
import java.io.IOException;
import java.util.List;

public class TourReviewServlet extends HttpServlet {
    private final TourReviewBO tourReviewBO = new TourReviewBO();
    private final ObjectMapper mapper = new ObjectMapper();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        String uri = req.getRequestURI();
        String contextPath = req.getContextPath();
        String path = uri.substring(contextPath.length());

        if (path.contains("/check-eligibility")) {
            handleCheckEligibility(req, resp);
        } else {
            handleGetReviews(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        String uri = req.getRequestURI();
        String contextPath = req.getContextPath();
        String path = uri.substring(contextPath.length());

        JsonNode jsonNode = parseRequestJson(req);

        if (path.contains("/create")) {
            handleCreateReview(req, resp, jsonNode);
        } else if (path.contains("/reply")) {
            handleReplyReview(req, resp, jsonNode);
        } else if (path.contains("/edit")) {
            handleEditReview(req, resp, jsonNode);
        } else if (path.contains("/delete")) {
            handleDeleteReview(req, resp, jsonNode);
        } else {
            ObjectNode res = mapper.createObjectNode();
            res.put("code", "error");
            res.put("message", "Thao tác không hợp lệ.");
            resp.getWriter().write(mapper.writeValueAsString(res));
        }
    }

    private void handleGetReviews(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int tourId = getIntParam(req, null, "tourId", 0);
        ObjectNode res = mapper.createObjectNode();

        if (tourId <= 0) {
            res.put("code", "error");
            res.put("message", "Thiếu mã tour.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        List<TourReview> reviews = tourReviewBO.getTourReviewsTree(tourId);
        TourRatingStats stats = tourReviewBO.getTourRatingStats(tourId);

        HttpSession session = req.getSession(false);
        User customer = session != null ? (User) session.getAttribute("customerUser") : null;
        Account admin = session != null ? (Account) session.getAttribute("account") : null;

        boolean canReview = false;
        boolean hasReviewed = false;
        int currentUserId = 0;

        if (customer != null) {
            currentUserId = customer.getId();
            Integer orderId = tourReviewBO.checkEligibleOrderId(customer, tourId);
            canReview = (orderId != null);
            hasReviewed = tourReviewBO.hasUserReviewed(customer.getId(), tourId);
        }

        res.put("code", "success");
        res.set("reviews", mapper.valueToTree(reviews));
        res.set("stats", mapper.valueToTree(stats));

        ObjectNode userStatus = mapper.createObjectNode();
        userStatus.put("isLoggedIn", customer != null);
        userStatus.put("currentUserId", currentUserId);
        userStatus.put("canReview", canReview);
        userStatus.put("hasReviewed", hasReviewed);
        userStatus.put("isAdmin", admin != null);
        res.set("userStatus", userStatus);

        resp.getWriter().write(mapper.writeValueAsString(res));
    }

    private void handleCheckEligibility(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        int tourId = getIntParam(req, null, "tourId", 0);
        ObjectNode res = mapper.createObjectNode();

        HttpSession session = req.getSession(false);
        User customer = session != null ? (User) session.getAttribute("customerUser") : null;

        if (customer == null) {
            res.put("code", "unauthenticated");
            res.put("canReview", false);
            res.put("message", "Vui lòng đăng nhập để đánh giá tour.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        Integer orderId = tourReviewBO.checkEligibleOrderId(customer, tourId);
        boolean hasReviewed = tourReviewBO.hasUserReviewed(customer.getId(), tourId);

        res.put("code", "success");
        res.put("canReview", orderId != null && !hasReviewed);
        res.put("hasCompletedOrder", orderId != null);
        res.put("hasReviewed", hasReviewed);
        if (orderId == null) {
            res.put("message", "Bạn chỉ có thể đánh giá sau khi đã hoàn thành đơn hàng chuyến đi này.");
        } else if (hasReviewed) {
            res.put("message", "Bạn đã đánh giá tour này rồi. Bạn có thể chỉnh sửa đánh giá hiện tại.");
        } else {
            res.put("message", "Bạn đủ điều kiện đánh giá chuyến đi.");
        }
        resp.getWriter().write(mapper.writeValueAsString(res));
    }

    private void handleCreateReview(HttpServletRequest req, HttpServletResponse resp, JsonNode node) throws IOException {
        ObjectNode res = mapper.createObjectNode();
        HttpSession session = req.getSession(false);
        User customer = session != null ? (User) session.getAttribute("customerUser") : null;

        if (customer == null) {
            res.put("code", "unauthenticated");
            res.put("message", "Vui lòng đăng nhập để đánh giá chuyến đi.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        int tourId = getIntParam(req, node, "tourId", 0);
        int rating = getIntParam(req, node, "rating", 5);
        String comment = getStringParam(req, node, "comment", "");

        if (tourId <= 0) {
            res.put("code", "error");
            res.put("message", "Mã tour không hợp lệ.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        if (comment.isEmpty()) {
            res.put("code", "error");
            res.put("message", "Vui lòng nhập nội dung nhận xét của bạn.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        if (tourReviewBO.hasUserReviewed(customer.getId(), tourId)) {
            res.put("code", "already_reviewed");
            res.put("message", "Bạn đã đánh giá tour này rồi. Vui lòng chỉnh sửa đánh giá trước đó.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        int reviewId = tourReviewBO.createTourReview(customer, tourId, rating, comment);
        if (reviewId > 0) {
            res.put("code", "success");
            res.put("message", "Cảm ơn bạn! Đánh giá của bạn đã được gửi thành công.");
            res.put("reviewId", reviewId);
        } else if (reviewId == -3) {
            res.put("code", "not_eligible");
            res.put("message", "Bạn chỉ có thể đánh giá khi đã hoàn thành đơn hàng của tour này.");
        } else {
            res.put("code", "error");
            res.put("message", "Không thể lưu đánh giá. Vui lòng thử lại sau.");
        }

        resp.getWriter().write(mapper.writeValueAsString(res));
    }

    private void handleReplyReview(HttpServletRequest req, HttpServletResponse resp, JsonNode node) throws IOException {
        ObjectNode res = mapper.createObjectNode();
        HttpSession session = req.getSession(false);
        User customer = session != null ? (User) session.getAttribute("customerUser") : null;
        Account admin = session != null ? (Account) session.getAttribute("account") : null;

        if (customer == null && admin == null) {
            res.put("code", "unauthenticated");
            res.put("message", "Vui lòng đăng nhập để phản hồi đánh giá.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        int parentId = getIntParam(req, node, "parentId", 0);
        int tourId = getIntParam(req, node, "tourId", 0);
        String comment = getStringParam(req, node, "comment", "");

        if (parentId <= 0 || tourId <= 0 || comment.isEmpty()) {
            res.put("code", "error");
            res.put("message", "Thông tin phản hồi không hợp lệ hoặc nội dung đang trống.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        Integer userId = null;
        String userName = "Khách hàng";
        String userAvatar = "/admin/assets/images/AvatarIcon2.jpg";
        boolean isAdmin = (admin != null);

        if (isAdmin) {
            userName = admin.getFullName() != null ? admin.getFullName() : "Quản trị viên";
            userAvatar = admin.getAvatarOrDefault();
        } else {
            userId = customer.getId();
            userName = customer.getFullName() != null ? customer.getFullName() : "Khách hàng";
            userAvatar = customer.getAvatar();
        }

        int replyId = tourReviewBO.replyReview(parentId, tourId, userId, userName, userAvatar, comment, isAdmin);
        if (replyId > 0) {
            res.put("code", "success");
            res.put("message", "Đã gửi câu trả lời thành công!");
            res.put("replyId", replyId);
        } else {
            res.put("code", "error");
            res.put("message", "Không thể gửi phản hồi. Vui lòng thử lại sau.");
        }

        resp.getWriter().write(mapper.writeValueAsString(res));
    }

    private void handleEditReview(HttpServletRequest req, HttpServletResponse resp, JsonNode node) throws IOException {
        ObjectNode res = mapper.createObjectNode();
        HttpSession session = req.getSession(false);
        User customer = session != null ? (User) session.getAttribute("customerUser") : null;
        Account admin = session != null ? (Account) session.getAttribute("account") : null;

        if (customer == null && admin == null) {
            res.put("code", "unauthenticated");
            res.put("message", "Vui lòng đăng nhập để thực hiện.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        int reviewId = getIntParam(req, node, "reviewId", 0);
        int rating = getIntParam(req, node, "rating", 5);
        String comment = getStringParam(req, node, "comment", "");

        if (reviewId <= 0 || comment.isEmpty()) {
            res.put("code", "error");
            res.put("message", "Dữ liệu chỉnh sửa không hợp lệ hoặc nội dung trống.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        TourReview existing = tourReviewBO.getReviewById(reviewId);
        if (existing == null || existing.isDeleted()) {
            res.put("code", "error");
            res.put("message", "Đánh giá không tồn tại hoặc đã bị xóa.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        boolean isAdmin = (admin != null);
        int userId = customer != null ? customer.getId() : 0;

        if (!isAdmin && (existing.getUserId() == null || existing.getUserId() != userId)) {
            res.put("code", "forbidden");
            res.put("message", "Bạn không có quyền chỉnh sửa đánh giá này.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        // Nếu là phản hồi con thì giữ nguyên rating = 0
        if (existing.getParentId() != null && existing.getParentId() > 0) {
            rating = 0;
        }

        boolean ok = tourReviewBO.editReview(reviewId, userId, rating, comment, isAdmin);
        if (ok) {
            res.put("code", "success");
            res.put("message", "Cập nhật đánh giá thành công!");
        } else {
            res.put("code", "error");
            res.put("message", "Cập nhật thất bại. Vui lòng thử lại sau.");
        }

        resp.getWriter().write(mapper.writeValueAsString(res));
    }

    private void handleDeleteReview(HttpServletRequest req, HttpServletResponse resp, JsonNode node) throws IOException {
        ObjectNode res = mapper.createObjectNode();
        HttpSession session = req.getSession(false);
        User customer = session != null ? (User) session.getAttribute("customerUser") : null;
        Account admin = session != null ? (Account) session.getAttribute("account") : null;

        if (customer == null && admin == null) {
            res.put("code", "unauthenticated");
            res.put("message", "Vui lòng đăng nhập để thực hiện.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        int reviewId = getIntParam(req, node, "reviewId", 0);
        if (reviewId <= 0) {
            res.put("code", "error");
            res.put("message", "Mã đánh giá không hợp lệ.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        TourReview existing = tourReviewBO.getReviewById(reviewId);
        if (existing == null || existing.isDeleted()) {
            res.put("code", "error");
            res.put("message", "Đánh giá không tồn tại hoặc đã bị xóa.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        boolean isAdmin = (admin != null);
        int userId = customer != null ? customer.getId() : 0;

        if (!isAdmin && (existing.getUserId() == null || existing.getUserId() != userId)) {
            res.put("code", "forbidden");
            res.put("message", "Bạn không có quyền xóa đánh giá này.");
            resp.getWriter().write(mapper.writeValueAsString(res));
            return;
        }

        boolean ok = tourReviewBO.deleteReview(reviewId, userId, isAdmin);
        if (ok) {
            res.put("code", "success");
            res.put("message", "Đã xóa đánh giá thành công!");
        } else {
            res.put("code", "error");
            res.put("message", "Không thể xóa đánh giá. Vui lòng thử lại sau.");
        }

        resp.getWriter().write(mapper.writeValueAsString(res));
    }

    private JsonNode parseRequestJson(HttpServletRequest req) {
        String contentType = req.getContentType();
        if (contentType != null && contentType.toLowerCase().contains("application/json")) {
            StringBuilder sb = new StringBuilder();
            try (BufferedReader reader = req.getReader()) {
                String line;
                while ((line = reader.readLine()) != null) {
                    sb.append(line);
                }
            } catch (Exception ignored) {}
            if (sb.length() > 0) {
                try {
                    return mapper.readTree(sb.toString());
                } catch (Exception ignored) {}
            }
        }
        return null;
    }

    private int getIntParam(HttpServletRequest req, JsonNode node, String key, int def) {
        if (node != null && node.has(key)) {
            return node.get(key).asInt(def);
        }
        String p = req.getParameter(key);
        if (p != null && !p.trim().isEmpty()) {
            try {
                return Integer.parseInt(p.trim());
            } catch (Exception ignored) {}
        }
        return def;
    }

    private String getStringParam(HttpServletRequest req, JsonNode node, String key, String def) {
        if (node != null && node.has(key)) {
            return node.get(key).asText(def).trim();
        }
        String p = req.getParameter(key);
        if (p != null) {
            return p.trim();
        }
        return def;
    }
}
