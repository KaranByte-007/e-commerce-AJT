<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Order details"/>
<%@ include file="header.jsp" %>
<c:if test="${adminView}">
    <div class="admin-layout">
        <jsp:include page="admin-sidebar.jsp"/>
        <div class="admin-main">
</c:if>
<section class="order-confirmation">
    <p class="eyebrow">ORDER CONFIRMED</p>
    <h1>Thank you for your order.</h1>
    <div class="order-meta">
        <span>Order <strong>#<c:out value="${order.id}"/></strong></span>
        <span>Placed <strong><c:out value="${order.createdAt}"/></strong></span>
        <span class="status-pill status-${fn:toLowerCase(order.status)}"><c:out value="${order.status}"/></span>
    </div>
</section>
<div class="order-detail-layout">
    <div class="order-main">
        <section class="order-card">
            <div class="section-heading"><h2>Items in this order</h2><span class="muted"><c:out value="${orderLines.size()}"/> line items</span></div>
            <c:forEach items="${orderLines}" var="line">
                <article class="order-item">
                    <c:choose>
                        <c:when test="${not empty line.imageUrl}">
                            <c:set var="orderImageUrl" value="${pageContext.request.contextPath}${line.imageUrl}"/>
                            <c:if test="${fn:startsWith(line.imageUrl, 'https://')}"><c:set var="orderImageUrl" value="${line.imageUrl}"/></c:if>
                            <img class="order-item-image" data-image-fallback="KS" src="<c:out value='${orderImageUrl}'/>" alt="">
                        </c:when>
                        <c:otherwise><span class="order-item-placeholder" aria-hidden="true">KS</span></c:otherwise>
                    </c:choose>
                    <div class="order-item-details">
                        <h3><c:out value="${line.productName}"/></h3>
                        <p>Quantity <strong><c:out value="${line.quantity}"/></strong></p>
                        <p>Unit price <strong>₹ <c:out value="${line.unitPrice}"/></strong></p>
                    </div>
                    <strong class="order-item-total">₹ <c:out value="${line.lineTotal}"/></strong>
                </article>
            </c:forEach>
            <div class="order-totals">
                <p><span>Subtotal</span><strong>₹ <c:out value="${order.total}"/></strong></p>
                <p><span>Delivery</span><strong>Included</strong></p>
                <p class="order-grand-total"><span>Total paid</span><strong>₹ <c:out value="${order.total}"/></strong></p>
            </div>
        </section>
    </div>
    <aside class="order-side">
        <section class="order-card">
            <h2>Delivery address</h2>
            <p class="address-block"><c:out value="${order.address}"/></p>
            <c:if test="${adminView}"><p class="order-customer"><strong><c:out value="${order.customerName}"/></strong><br><c:out value="${order.email}"/></p></c:if>
        </section>
        <section class="order-card">
            <h2>Payment information</h2>
            <c:choose>
                <c:when test="${not empty order.paymentStatus}">
                    <p class="payment-detail-row"><span>Status</span><strong class="status-pill status-${fn:toLowerCase(order.paymentStatus)}"><c:out value="${order.paymentStatus}"/></strong></p>
                    <p class="payment-detail-row"><span>Method</span><strong><c:out value="${order.paymentMethod}"/></strong></p>
                    <p class="payment-detail-row"><span>Reference</span><strong class="reference-value"><c:out value="${order.paymentReference}"/></strong></p>
                </c:when>
                <c:otherwise><p class="muted">Payment details are not available for this order.</p></c:otherwise>
            </c:choose>
        </section>
        <section class="order-actions">
            <c:if test="${order.status eq 'PENDING' and not adminView}">
                <form action="${pageContext.request.contextPath}/shop" method="post" data-confirm="Cancel this order?">
                    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                    <input type="hidden" name="action" value="cancel-order"><input type="hidden" name="orderId" value="${order.id}">
                    <button class="button button-outline button-full" type="submit">Cancel order</button>
                </form>
            </c:if>
            <a class="button button-dark button-full" href="${pageContext.request.contextPath}/shop?action=${adminView ? 'admin' : 'orders'}">Back to ${adminView ? 'dashboard' : 'my orders'}</a>
        </section>
    </aside>
</div>
<c:if test="${adminView}">
        </div>
    </div>
</c:if>
<%@ include file="footer.jsp" %>
