package com.karanshop.model;

import java.math.BigDecimal;

public record OrderLine(String productName, int quantity, BigDecimal unitPrice, BigDecimal lineTotal,
                        String imageUrl) {
    public String getProductName() { return productName; }
    public int getQuantity() { return quantity; }
    public BigDecimal getUnitPrice() { return unitPrice; }
    public BigDecimal getLineTotal() { return lineTotal; }
    public String getImageUrl() { return imageUrl; }
}
