package com.karanshop.model;

import java.math.BigDecimal;

public record BestSeller(String productName, long quantitySold, BigDecimal revenue) {
    public String getProductName() { return productName; }
    public long getQuantitySold() { return quantitySold; }
    public BigDecimal getRevenue() { return revenue; }
}
