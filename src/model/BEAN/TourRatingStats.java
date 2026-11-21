package model.BEAN;

public class TourRatingStats {
    private int totalReviews;
    private double avgRating;
    private int count5;
    private int count4;
    private int count3;
    private int count2;
    private int count1;

    public TourRatingStats() {
        this.totalReviews = 0;
        this.avgRating = 5.0;
    }

    public int getTotalReviews() { return totalReviews; }
    public void setTotalReviews(int totalReviews) { this.totalReviews = totalReviews; }

    public double getAvgRating() { return avgRating; }
    public void setAvgRating(double avgRating) { this.avgRating = avgRating; }

    public int getCount5() { return count5; }
    public void setCount5(int count5) { this.count5 = count5; }

    public int getCount4() { return count4; }
    public void setCount4(int count4) { this.count4 = count4; }

    public int getCount3() { return count3; }
    public void setCount3(int count3) { this.count3 = count3; }

    public int getCount2() { return count2; }
    public void setCount2(int count2) { this.count2 = count2; }

    public int getCount1() { return count1; }
    public void setCount1(int count1) { this.count1 = count1; }

    public int getPercent(int count) {
        if (totalReviews <= 0) return 0;
        return (int) Math.round(((double) count / totalReviews) * 100);
    }
}
