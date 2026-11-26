<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<aside class="admin-sidebar" aria-label="Admin dashboard navigation">
    <div class="sidebar-brand"><span class="brand-mark">K</span><span>Store console</span></div>
    <nav class="admin-sidebar-nav">
        <a href="${pageContext.request.contextPath}/shop?action=admin#overview">Overview</a>
        <a href="${pageContext.request.contextPath}/shop?action=admin#orders">Orders</a>
        <a href="${pageContext.request.contextPath}/shop?action=admin#products">Products &amp; stock</a>
        <a href="${pageContext.request.contextPath}/shop?action=admin#low-stock">Low stock</a>
        <a href="${pageContext.request.contextPath}/shop?action=admin#categories">Categories</a>
        <a href="${pageContext.request.contextPath}/shop?action=admin#customers">Customers</a>
        <a href="${pageContext.request.contextPath}/shop?action=admin#reports">Reports</a>
    </nav>
    <c:if test="${not empty stats}">
        <div class="sidebar-metrics">
            <p><span>Items available</span><strong><c:out value="${stats.totalProducts}"/></strong></p>
            <p><span>Customer accounts</span><strong><c:out value="${stats.totalCustomers}"/></strong></p>
        </div>
    </c:if>
    <a class="button button-dark sidebar-add-button" href="${pageContext.request.contextPath}/shop?action=admin-edit">＋ Add a product</a>
    <div class="admin-profile-card">
        <span class="admin-avatar" aria-hidden="true">A</span>
        <span><strong><c:out value="${adminSessionUser.name}"/></strong><small>Administrator</small></span>
    </div>
</aside>
