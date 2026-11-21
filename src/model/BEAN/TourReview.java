package model.BEAN;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

public class TourReview {
    private int id;
    private int tourId;
    private String tourName;
    private Integer userId;
    private Integer orderId;
    private String orderCode;
    private Integer parentId;
    private int rating;
    private String comment;
    private String userName;
    private String userAvatar;
    private boolean adminReply;
    private Date createdAt;
    private String createdAtFormatted;
    private Date updatedAt;
    private String updatedAtFormatted;
    private boolean deleted;
    private Date deletedAt;

    // Danh sách phản hồi (con) cho đánh giá này
    private List<TourReview> replies = new ArrayList<>();

    public TourReview() {
        this.createdAt = new Date();
        this.rating = 5;
        this.userAvatar = "/admin/assets/images/AvatarIcon2.jpg";
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getTourId() { return tourId; }
    public void setTourId(int tourId) { this.tourId = tourId; }

    public String getTourName() { return tourName; }
    public void setTourName(String tourName) { this.tourName = tourName; }

    public Integer getUserId() { return userId; }
    public void setUserId(Integer userId) { this.userId = userId; }

    public Integer getOrderId() { return orderId; }
    public void setOrderId(Integer orderId) { this.orderId = orderId; }

    public String getOrderCode() { return orderCode; }
    public void setOrderCode(String orderCode) { this.orderCode = orderCode; }

    public Integer getParentId() { return parentId; }
    public void setParentId(Integer parentId) { this.parentId = parentId; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getComment() { return comment != null ? comment : ""; }
    public void setComment(String comment) { this.comment = comment; }

    public String getUserName() { return userName != null ? userName : "Khách hàng"; }
    public void setUserName(String userName) { this.userName = userName; }

    public String getUserAvatar() { 
        return (userAvatar != null && !userAvatar.trim().isEmpty()) ? userAvatar : "/admin/assets/images/AvatarIcon2.jpg"; 
    }
    public void setUserAvatar(String userAvatar) { this.userAvatar = userAvatar; }

    public boolean isAdminReply() { return adminReply; }
    public void setAdminReply(boolean adminReply) { this.adminReply = adminReply; }

    public Date getCreatedAt() { return createdAt; }
    public void setCreatedAt(Date createdAt) { 
        this.createdAt = createdAt; 
        if (createdAt != null) {
            this.createdAtFormatted = new SimpleDateFormat("HH:mm - dd/MM/yyyy").format(createdAt);
        }
    }

    public String getCreatedAtFormatted() { 
        if (createdAtFormatted == null && createdAt != null) {
            createdAtFormatted = new SimpleDateFormat("HH:mm - dd/MM/yyyy").format(createdAt);
        }
        return createdAtFormatted != null ? createdAtFormatted : ""; 
    }
    public void setCreatedAtFormatted(String createdAtFormatted) { this.createdAtFormatted = createdAtFormatted; }

    public Date getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Date updatedAt) { 
        this.updatedAt = updatedAt; 
        if (updatedAt != null) {
            this.updatedAtFormatted = new SimpleDateFormat("HH:mm - dd/MM/yyyy").format(updatedAt);
        }
    }

    public String getUpdatedAtFormatted() {
        if (updatedAtFormatted == null && updatedAt != null) {
            updatedAtFormatted = new SimpleDateFormat("HH:mm - dd/MM/yyyy").format(updatedAt);
        }
        return updatedAtFormatted != null ? updatedAtFormatted : "";
    }
    public void setUpdatedAtFormatted(String updatedAtFormatted) { this.updatedAtFormatted = updatedAtFormatted; }

    public boolean isDeleted() { return deleted; }
    public void setDeleted(boolean deleted) { this.deleted = deleted; }

    public Date getDeletedAt() { return deletedAt; }
    public void setDeletedAt(Date deletedAt) { this.deletedAt = deletedAt; }

    public List<TourReview> getReplies() { return replies; }
    public void setReplies(List<TourReview> replies) { this.replies = replies; }
}
