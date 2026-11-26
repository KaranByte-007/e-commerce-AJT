package com.karanshop.model;

import java.math.BigDecimal;

public record MonthlyRevenue(String month, BigDecimal revenue) {
    public String getMonth() { return month; }
    public BigDecimal getRevenue() { return revenue; }
}
