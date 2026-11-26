<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <meta name="description" content="Karan Shop — thoughtful essentials, delivered to your door.">
    <title><c:out value="${pageTitle}" default="Karan Shop"/> | Karan Shop</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css?v=20261126-11">
</head>
<body class="<c:out value='${bodyClass}'/>">
<header class="site-header">
    <div class="topbar">
        <a class="brand" href="${pageContext.request.contextPath}/shop" aria-label="Karan Shop home">
            <span class="brand-mark">K</span><span>Karan<span class="brand-light"> Shop</span></span>
        </a>
        <form class="search-form" action="${pageContext.request.contextPath}/shop" method="get" role="search">
            <input type="hidden" name="action" value="products">
            <label class="sr-only" for="site-search">Search products</label>
            <input id="site-search" type="search" name="q" value="<c:out value='${param.q}'/>" placeholder="Search products">
            <button type="submit" aria-label="Search">Search</button>
        </form>
        <nav class="utility-nav" aria-label="Account navigation">
            <c:choose>
                <c:when test="${not empty adminSessionUser}">
                    <details class="account-menu">
                        <summary class="account-trigger">
                            <span class="account-avatar" aria-hidden="true"><c:out value="${fn:substring(adminSessionUser.name, 0, 1)}"/></span>
                            <span class="account-label"><span>Hello, <c:out value="${adminSessionUser.name}"/></span><strong>Admin account</strong></span>
                        </summary>
                        <div class="account-dropdown">
                            <div class="account-dropdown-heading">
                                <span>ADMIN ACCOUNT</span>
                                <strong><c:out value="${adminSessionUser.name}"/></strong>
                            </div>
                            <a href="${pageContext.request.contextPath}/shop?action=admin">Admin dashboard</a>
                            <form action="${pageContext.request.contextPath}/shop" method="post">
                                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                                <input type="hidden" name="action" value="admin-logout">
                                <button class="link-button" type="submit">Admin sign out</button>
                            </form>
                        </div>
                    </details>
                </c:when>
                <c:when test="${not empty sessionScope.shopUser}">
                    <details class="account-menu">
                        <summary class="account-trigger">
                            <span class="account-avatar" aria-hidden="true"><c:out value="${fn:substring(sessionScope.shopUser.name, 0, 1)}"/></span>
                            <span class="account-label"><span>Hello, <c:out value="${sessionScope.shopUser.name}"/></span><strong>Account &amp; profile</strong></span>
                        </summary>
                        <div class="account-dropdown">
                            <div class="account-dropdown-heading">
                                <span>YOUR ACCOUNT</span>
                                <strong><c:out value="${sessionScope.shopUser.name}"/></strong>
                                <small><c:out value="${sessionScope.shopUser.email}"/></small>
                            </div>
                            <a href="${pageContext.request.contextPath}/shop?action=profile">My profile</a>
                            <a href="${pageContext.request.contextPath}/shop?action=orders">My orders</a>
                            <form action="${pageContext.request.contextPath}/shop" method="post">
                                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                                <input type="hidden" name="action" value="logout">
                                <button class="link-button" type="submit">Sign out</button>
                            </form>
                        </div>
                    </details>
                </c:when>
                <c:otherwise>
                    <a class="guest-account-link" href="${pageContext.request.contextPath}/shop?action=login">
                        <svg class="guest-account-icon" aria-hidden="true" viewBox="0 0 24 24" focusable="false">
                            <circle cx="12" cy="8" r="3.5"/>
                            <path d="M5 20a7 7 0 0 1 14 0"/>
                        </svg>
                        <span class="account-label"><span>Account</span><strong>Sign in</strong></span>
                    </a>
                    <a class="join-link" href="${pageContext.request.contextPath}/shop?action=register">Create account</a>
                </c:otherwise>
            </c:choose>
            <c:if test="${empty adminSessionUser}">
                <a class="cart-icon-link" href="${pageContext.request.contextPath}/shop?action=cart"
                   aria-label="Shopping cart, <c:out value='${headerCartCount}'/> items">
                    <svg aria-hidden="true" viewBox="0 0 24 24" focusable="false">
                        <path d="M3 4h2l2.2 11.1a2 2 0 0 0 2 1.6h8.5a2 2 0 0 0 1.9-1.4L22 8H6"/>
                        <circle cx="10" cy="20" r="1"/>
                        <circle cx="18" cy="20" r="1"/>
                    </svg>
                    <span class="cart-count"><c:out value="${headerCartCount}"/></span>
                </a>
            </c:if>
        </nav>
    </div>
    <nav class="category-nav" aria-label="Main navigation">
        <a href="${pageContext.request.contextPath}/shop">Home</a>
        <a href="${pageContext.request.contextPath}/shop?action=products">Shop all</a>
        <a href="${pageContext.request.contextPath}/shop?action=products&amp;sort=price-asc">Under budget</a>
        <a href="${pageContext.request.contextPath}/shop?action=products&amp;sort=name">Explore</a>
        <c:choose>
            <c:when test="${not empty adminSessionUser}"><a href="${pageContext.request.contextPath}/shop?action=admin">Admin dashboard</a></c:when>
            <c:otherwise><a href="${pageContext.request.contextPath}/shop?action=admin-login">Admin sign in</a></c:otherwise>
        </c:choose>
    </nav>
</header>
<main class="page-content">
