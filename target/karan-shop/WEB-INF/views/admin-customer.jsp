<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Customer details"/>
<%@ include file="header.jsp" %>
<div class="admin-layout">
    <jsp:include page="admin-sidebar.jsp"/>
    <div class="admin-main">
<section class="page-heading compact-heading"><p class="eyebrow">CUSTOMER ACCOUNT</p><h1><c:out value="${customer.name}"/></h1></section>
<section class="panel customer-details">
    <p><strong>Email</strong><br><c:out value="${customer.email}"/></p>
    <p><strong>Phone</strong><br><c:out value="${empty customer.phone ? 'Not provided' : customer.phone}"/></p>
    <p><strong>Address</strong><br><c:out value="${empty customer.address ? 'Not provided' : customer.address}"/></p>
    <p><strong>Joined</strong><br><c:out value="${customer.createdAt}"/></p>
    <p><strong>Account status</strong><br><span class="status-pill"><c:out value="${customer.active ? 'ACTIVE' : 'INACTIVE'}"/></span></p>
</section>
<section class="admin-section"><div class="section-heading admin-heading"><h2>Customer orders</h2></div>
    <div class="table-wrap"><table><thead><tr><th>Order</th><th>Date</th><th>Total</th><th>Status</th></tr></thead><tbody>
        <c:forEach items="${orders}" var="order"><tr><td><a class="text-link" href="${pageContext.request.contextPath}/shop?action=order&amp;id=${order.id}">#<c:out value="${order.id}"/></a></td><td><c:out value="${order.createdAt}"/></td><td>₹ <c:out value="${order.total}"/></td><td><span class="status-pill"><c:out value="${order.status}"/></span></td></tr></c:forEach>
        <c:if test="${empty orders}"><tr><td colspan="4" class="muted">No orders placed.</td></tr></c:if>
    </tbody></table></div>
</section>
<a class="text-link" href="${pageContext.request.contextPath}/shop?action=admin">← Back to dashboard</a>
    </div>
</div>
<%@ include file="footer.jsp" %>
