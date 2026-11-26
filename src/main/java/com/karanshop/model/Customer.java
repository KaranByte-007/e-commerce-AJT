package com.karanshop.model;

public record Customer(int id, String name, String email, String phone, String address,
                       boolean active, String createdAt) {
    public int getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public String getAddress() { return address; }
    public boolean isActive() { return active; }
    public String getCreatedAt() { return createdAt; }
}
