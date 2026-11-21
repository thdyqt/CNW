package model.BO;

import model.BEAN.TourRatingStats;
import model.BEAN.TourReview;
import model.BEAN.User;
import model.DAO.TourReviewDAO;

import java.util.List;

public class TourReviewBO {
    private final TourReviewDAO tourReviewDAO = new TourReviewDAO();

    /**
     * Kiểm tra khách hàng có đủ điều kiện đánh giá tour này hay không
     * Điều kiện: Đã có ít nhất 1 đơn hàng trạng thái 'done' (hoàn thành) chứa tour này.
     */
    public Integer checkEligibleOrderId(User user, int tourId) {
        if (user == null || tourId <= 0) {
            return null;
        }
        return tourReviewDAO.getCompletedOrderIdForTour(user.getId(), user.getPhone(), user.getEmail(), tourId);
    }

    /**
     * Kiểm tra khách đã từng viết đánh giá gốc cho tour này chưa
     */
    public boolean hasUserReviewed(int userId, int tourId) {
        if (userId <= 0 || tourId <= 0) return false;
        return tourReviewDAO.hasUserReviewedTour(userId, tourId);
    }

    /**
     * Gửi đánh giá mới cho tour (Đánh giá gốc)
     */
    public int createTourReview(User user, int tourId, int rating, String comment) {
        if (user == null) {
            return -1; // Chưa đăng nhập
        }
        if (comment == null || comment.trim().isEmpty()) {
            return -2; // Nội dung trống
        }
        if (rating < 1 || rating > 5) {
            rating = 5;
        }

        Integer orderId = checkEligibleOrderId(user, tourId);
        if (orderId == null) {
            return -3; // Chưa có đơn hàng hoàn thành
        }

        TourReview r = new TourReview();
        r.setTourId(tourId);
        r.setUserId(user.getId());
        r.setOrderId(orderId);
        r.setParentId(null);
        r.setRating(rating);
        r.setComment(comment.trim());
        r.setUserName(user.getFullName() != null && !user.getFullName().trim().isEmpty() ? user.getFullName() : "Khách hàng");
        r.setUserAvatar(user.getAvatar());
        r.setAdminReply(false);

        return tourReviewDAO.insertReview(r);
    }

    /**
     * Trả lời (Reply) một đánh giá đã có
     */
    public int replyReview(int parentId, int tourId, Integer userId, String userName, String userAvatar, String comment, boolean isAdmin) {
        if (comment == null || comment.trim().isEmpty()) {
            return -2; // Nội dung trống
        }
        TourReview parent = tourReviewDAO.getReviewById(parentId);
        if (parent == null || parent.isDeleted()) {
            return -4; // Đánh giá gốc không tồn tại
        }

        TourReview reply = new TourReview();
        reply.setTourId(tourId);
        reply.setParentId(parentId);
        reply.setUserId(userId);
        reply.setOrderId(null);
        reply.setRating(0); // Trả lời không tính điểm sao
        reply.setComment(comment.trim());
        reply.setUserName(userName != null && !userName.trim().isEmpty() ? userName : (isAdmin ? "Quản trị viên" : "Khách hàng"));
        reply.setUserAvatar(userAvatar);
        reply.setAdminReply(isAdmin);

        return tourReviewDAO.insertReview(reply);
    }

    /**
     * Chỉnh sửa nội dung đánh giá
     */
    public boolean editReview(int reviewId, int userId, int rating, String comment, boolean isAdmin) {
        if (comment == null || comment.trim().isEmpty()) {
            return false;
        }
        if (rating < 1 || rating > 5) {
            rating = 5;
        }
        return tourReviewDAO.updateReview(reviewId, userId, rating, comment.trim(), isAdmin);
    }

    /**
     * Xóa đánh giá (xóa mềm)
     */
    public boolean deleteReview(int reviewId, int userId, boolean isAdmin) {
        return tourReviewDAO.deleteReview(reviewId, userId, isAdmin);
    }

    /**
     * Lấy cây đánh giá hiển thị trên trang chi tiết tour
     */
    public List<TourReview> getTourReviewsTree(int tourId) {
        return tourReviewDAO.getReviewsTreeByTourId(tourId);
    }

    /**
     * Lấy thống kê số sao & số lượt đánh giá
     */
    public TourRatingStats getTourRatingStats(int tourId) {
        return tourReviewDAO.getTourRatingStats(tourId);
    }

    /**
     * Lấy đánh giá cho phía Admin
     */
    public List<TourReview> getReviewsForAdmin(Integer tourId) {
        return tourReviewDAO.getReviewsForAdmin(tourId);
    }

    public TourReview getReviewById(int id) {
        return tourReviewDAO.getReviewById(id);
    }
}
