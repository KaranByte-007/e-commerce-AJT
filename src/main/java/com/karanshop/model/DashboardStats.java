package com.karanshop.model;

import java.math.BigDecimal;

public record DashboardStats(long totalProducts, long totalCustomers, long totalOrders,
                             BigDecimal totalRevenue) {
    public long getTotalProducts() { return totalProducts; }
    public long getTotalCustomers() { return totalCustomers; }
    public long getTotalOrders() { return totalOrders; }
    public BigDecimal getTotalRevenue() { return totalRevenue; }
}
