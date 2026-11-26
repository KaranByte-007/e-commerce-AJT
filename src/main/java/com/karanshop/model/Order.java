package com.karanshop.model;

import java.math.BigDecimal;

public record Order(int id, BigDecimal total, String status, String createdAt, String address,
                    String customerName, String email, String paymentMethod, String paymentStatus,
                    String paymentReference) {
    public int getId() { return id; }
    public BigDecimal getTotal() { return total; }
    public String getStatus() { return status; }
    public String getCreatedAt() { return createdAt; }
    public String getAddress() { return address; }
    public String getCustomerName() { return customerName; }
    public String getEmail() { return email; }
    public String getPaymentMethod() { return paymentMethod; }
    public String getPaymentStatus() { return paymentStatus; }
    public String getPaymentReference() { return paymentReference; }
}
