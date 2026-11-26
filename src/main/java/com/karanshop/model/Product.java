package com.karanshop.model;

import java.math.BigDecimal;

public record Product(int id, String name, String description, BigDecimal price, int stock,
                      String imageUrl, String category, boolean featured, boolean active) {
    public int getId() { return id; }
    public String getName() { return name; }
    public String getDescription() { return description; }
    public BigDecimal getPrice() { return price; }
    public int getStock() { return stock; }
    public String getImageUrl() { return imageUrl; }
    public String getCategory() { return category; }
    public boolean isFeatured() { return featured; }
    public boolean isActive() { return active; }
}
