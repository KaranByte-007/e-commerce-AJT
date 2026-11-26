package com.karanshop.model;

import java.io.Serializable;

public record User(int id, String name, String email, String phone, String address, String role,
                   String passwordHash) implements Serializable {
    private static final long serialVersionUID = 1L;
    public int getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public String getAddress() { return address; }
    public String getRole() { return role; }
    public String getPasswordHash() { return passwordHash; }
}
