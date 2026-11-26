<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="My orders"/>
<%@ include file="header.jsp" %>
<section class="page-heading compact-heading"><p class="eyebrow">YOUR KARAN SHOP PURCHASES</p><h1>My orders</h1></section>
<c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
<c:if test="${not empty param.error}"><div class="alert" role="alert"><c:out value="${param.error}"/></div></c:if>
<c:choose>
    <c:when test="${empty orders}"><div class="empty-state"><h2>No orders yet.</h2><p>When you place an order, its updates will show here.</p><a class="button button-dark" href="${pageContext.request.contextPath}/shop?action=products">Explore the shop</a></div></c:when>
    <c:otherwise>
        <div class="table-wrap">
            <table><thead><tr><th>Order</th><th>Date</th><th>Total</th><th>Payment</th><th>Status</th><th></th></tr></thead>
                <tbody><c:forEach items="${orders}" var="order"><tr>
                    <td>#<c:out value="${order.id}"/></td><td><c:out value="${order.createdAt}"/></td>
                    <td>₹ <c:out value="${order.total}"/></td><td><span class="status-pill"><c:out value="${order.paymentStatus}" default="—"/></span></td>
                    <td><span class="status-pill"><c:out value="${order.status}"/></span></td>
                    <td><a class="text-link" href="${pageContext.request.contextPath}/shop?action=order&amp;id=${order.id}">View details →</a></td>
                </tr></c:forEach></tbody>
            </table>
        </div>
    </c:otherwise>
</c:choose>
<%@ include file="footer.jsp" %>
