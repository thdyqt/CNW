package model.DAO;

import model.BEAN.TourRatingStats;
import model.BEAN.TourReview;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class TourReviewDAO {

    /**
     * Kiểm tra xem khách hàng có đơn hàng đã hoàn thành ('done') chứa tour này không.
     * Trả về order_id hợp lệ đầu tiên, hoặc null nếu không đủ điều kiện.
     */
    public Integer getCompletedOrderIdForTour(int userId, String phone, String email, int tourId) {
        String cleanPhone = phone != null ? phone.trim() : "";
        String cleanEmail = email != null ? email.trim() : "";

        String sql = "SELECT o.id FROM orders o "
                   + "JOIN order_items oi ON o.id = oi.order_id "
                   + "WHERE oi.tour_id = ? "
                   + "  AND o.status = 'done' "
                   + "  AND o.deleted = 0 "
                   + "  AND ( "
                   + "        (? != '' AND o.phone = ?) "
                   + "     OR (? != '' AND LOWER(o.email) = LOWER(?)) "
                   + "  ) "
                   + "ORDER BY o.id DESC LIMIT 1";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tourId);
            ps.setString(2, cleanPhone);
            ps.setString(3, cleanPhone);
            ps.setString(4, cleanEmail);
            ps.setString(5, cleanEmail);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("id");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Kiểm tra người dùng đã viết đánh giá gốc cho tour này chưa.
     */
    public boolean hasUserReviewedTour(int userId, int tourId) {
        String sql = "SELECT id FROM tour_reviews WHERE tour_id = ? AND user_id = ? AND parent_id IS NULL AND deleted = 0 LIMIT 1";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tourId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Lấy đánh giá theo ID
     */
    public TourReview getReviewById(int id) {
        String sql = "SELECT r.*, t.name as tour_name, o.code as order_code "
                   + "FROM tour_reviews r "
                   + "LEFT JOIN tours t ON r.tour_id = t.id "
                   + "LEFT JOIN orders o ON r.order_id = o.id "
                   + "WHERE r.id = ? AND r.deleted = 0";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapResultSetToReview(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    /**
     * Thêm mới đánh giá hoặc câu trả lời (reply)
     */
    public int insertReview(TourReview r) {
        String sql = "INSERT INTO tour_reviews (tour_id, user_id, order_id, parent_id, rating, comment, "
                   + "user_name, user_avatar, is_admin_reply, created_at, deleted) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW(), 0)";
        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, r.getTourId());
            if (r.getUserId() != null && r.getUserId() > 0) {
                ps.setInt(2, r.getUserId());
            } else {
                ps.setNull(2, java.sql.Types.INTEGER);
            }

            if (r.getOrderId() != null && r.getOrderId() > 0) {
                ps.setInt(3, r.getOrderId());
            } else {
                ps.setNull(3, java.sql.Types.INTEGER);
            }

            if (r.getParentId() != null && r.getParentId() > 0) {
                ps.setInt(4, r.getParentId());
            } else {
                ps.setNull(4, java.sql.Types.INTEGER);
            }

            ps.setInt(5, r.getRating());
            ps.setString(6, r.getComment());
            ps.setString(7, r.getUserName());
            ps.setString(8, r.getUserAvatar());
            ps.setBoolean(9, r.isAdminReply());

            int affected = ps.executeUpdate();
            if (affected > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    /**
     * Chỉnh sửa đánh giá (chỉ người tạo hoặc admin mới có quyền)
     */
    public boolean updateReview(int id, int userId, int rating, String comment, boolean isAdmin) {
        String sql = isAdmin ? "UPDATE tour_reviews SET rating = ?, comment = ?, updated_at = NOW() WHERE id = ? AND deleted = 0"
                             : "UPDATE tour_reviews SET rating = ?, comment = ?, updated_at = NOW() WHERE id = ? AND user_id = ? AND deleted = 0";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, rating);
            ps.setString(2, comment);
            ps.setInt(3, id);
            if (!isAdmin) {
                ps.setInt(4, userId);
            }
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Xóa đánh giá (xóa mềm - soft delete).
     * Nếu là đánh giá gốc thì đồng thời xóa mềm các phản hồi con.
     */
    public boolean deleteReview(int id, int userId, boolean isAdmin) {
        String sql = isAdmin ? "UPDATE tour_reviews SET deleted = 1, deleted_at = NOW() WHERE id = ? AND deleted = 0"
                             : "UPDATE tour_reviews SET deleted = 1, deleted_at = NOW() WHERE id = ? AND user_id = ? AND deleted = 0";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            if (!isAdmin) {
                ps.setInt(2, userId);
            }
            int updated = ps.executeUpdate();
            if (updated > 0) {
                // Xóa mềm các reply nếu đây là đánh giá cha
                String deleteChildrenSql = "UPDATE tour_reviews SET deleted = 1, deleted_at = NOW() WHERE parent_id = ? AND deleted = 0";
                try (PreparedStatement childPs = conn.prepareStatement(deleteChildrenSql)) {
                    childPs.setInt(1, id);
                    childPs.executeUpdate();
                }
                return true;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    /**
     * Lấy danh sách toàn bộ đánh giá gốc và các phản hồi con lồng nhau của một tour
     */
    public List<TourReview> getReviewsTreeByTourId(int tourId) {
        List<TourReview> rootReviews = new ArrayList<>();
        Map<Integer, TourReview> reviewMap = new HashMap<>();
        List<TourReview> allReplies = new ArrayList<>();

        String sql = "SELECT r.*, t.name as tour_name, o.code as order_code "
                   + "FROM tour_reviews r "
                   + "LEFT JOIN tours t ON r.tour_id = t.id "
                   + "LEFT JOIN orders o ON r.order_id = o.id "
                   + "WHERE r.tour_id = ? AND r.deleted = 0 "
                   + "ORDER BY r.created_at ASC";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tourId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    TourReview rev = mapResultSetToReview(rs);
                    reviewMap.put(rev.getId(), rev);

                    if (rev.getParentId() == null || rev.getParentId() == 0) {
                        // Thêm vào danh sách gốc (sắp xếp mới nhất lên đầu)
                        rootReviews.add(0, rev);
                    } else {
                        allReplies.add(rev);
                    }
                }
            }

            // Gán các replies vào đúng review cha
            for (TourReview reply : allReplies) {
                TourReview parent = reviewMap.get(reply.getParentId());
                if (parent != null) {
                    parent.getReplies().add(reply);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return rootReviews;
    }

    /**
     * Thống kê điểm sao trung bình và số lượng đánh giá của một tour
     */
    public TourRatingStats getTourRatingStats(int tourId) {
        TourRatingStats stats = new TourRatingStats();
        String sql = "SELECT rating, COUNT(*) as count FROM tour_reviews "
                   + "WHERE tour_id = ? AND parent_id IS NULL AND deleted = 0 "
                   + "GROUP BY rating";

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, tourId);

            int total = 0;
            double sumScore = 0;

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    int r = rs.getInt("rating");
                    int count = rs.getInt("count");
                    total += count;
                    sumScore += (r * count);

                    switch (r) {
                        case 5: stats.setCount5(count); break;
                        case 4: stats.setCount4(count); break;
                        case 3: stats.setCount3(count); break;
                        case 2: stats.setCount2(count); break;
                        case 1: stats.setCount1(count); break;
                    }
                }
            }

            stats.setTotalReviews(total);
            if (total > 0) {
                double avg = Math.round((sumScore / total) * 10.0) / 10.0;
                stats.setAvgRating(avg);
            } else {
                stats.setAvgRating(5.0);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return stats;
    }

    /**
     * Dành cho Admin: Lấy tất cả đánh giá của 1 tour (hoặc toàn bộ) kèm thông tin chi tiết
     */
    public List<TourReview> getReviewsForAdmin(Integer tourId) {
        List<TourReview> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT r.*, t.name as tour_name, o.code as order_code "
          + "FROM tour_reviews r "
          + "LEFT JOIN tours t ON r.tour_id = t.id "
          + "LEFT JOIN orders o ON r.order_id = o.id "
          + "WHERE 1=1 "
        );

        if (tourId != null && tourId > 0) {
            sql.append(" AND r.tour_id = ? ");
        }
        sql.append(" ORDER BY r.id DESC");

        try (Connection conn = DBContext.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            if (tourId != null && tourId > 0) {
                ps.setInt(1, tourId);
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapResultSetToReview(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private TourReview mapResultSetToReview(ResultSet rs) throws Exception {
        TourReview r = new TourReview();
        r.setId(rs.getInt("id"));
        r.setTourId(rs.getInt("tour_id"));

        try {
            r.setTourName(rs.getString("tour_name"));
        } catch (Exception ignored) {}

        int userId = rs.getInt("user_id");
        if (!rs.wasNull()) {
            r.setUserId(userId);
        }

        int orderId = rs.getInt("order_id");
        if (!rs.wasNull()) {
            r.setOrderId(orderId);
        }

        try {
            r.setOrderCode(rs.getString("order_code"));
        } catch (Exception ignored) {}

        int parentId = rs.getInt("parent_id");
        if (!rs.wasNull()) {
            r.setParentId(parentId);
        }

        r.setRating(rs.getInt("rating"));
        r.setComment(rs.getString("comment"));
        r.setUserName(rs.getString("user_name"));
        r.setUserAvatar(rs.getString("user_avatar"));
        r.setAdminReply(rs.getBoolean("is_admin_reply"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setUpdatedAt(rs.getTimestamp("updated_at"));
        r.setDeleted(rs.getBoolean("deleted"));
        r.setDeletedAt(rs.getTimestamp("deleted_at"));
        return r;
    }
}
