package com.karanshop.model;

import java.io.Serializable;

public record Admin(int id, String name, String email, String passwordHash) implements Serializable {
    private static final long serialVersionUID = 1L;
    public int getId() { return id; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPasswordHash() { return passwordHash; }
}
