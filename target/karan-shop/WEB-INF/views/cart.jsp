<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Your cart"/>
<%@ include file="header.jsp" %>
<section class="page-heading compact-heading">
    <p class="eyebrow">YOUR SELECTION</p><h1>Your cart</h1>
</section>
<c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
<c:if test="${not empty param.error}"><div class="alert" role="alert"><c:out value="${param.error}"/></div></c:if>
<c:choose>
    <c:when test="${empty cartLines}">
        <div class="empty-state"><h2>Your cart is empty.</h2><p>Find something useful for your day.</p><a class="button button-dark" href="${pageContext.request.contextPath}/shop?action=products">Browse products</a></div>
    </c:when>
    <c:otherwise>
        <div class="cart-layout">
            <form action="${pageContext.request.contextPath}/shop" method="post" class="cart-list">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="action" value="update-cart">
                <c:forEach items="${cartLines}" var="line">
                    <article class="cart-row">
                        <a class="cart-thumb" href="${pageContext.request.contextPath}/shop?action=product&amp;id=${line.product.id}">
                            <c:choose>
                                <c:when test="${not empty line.product.imageUrl}">
                                    <c:set var="cartImageUrl" value="${pageContext.request.contextPath}${line.product.imageUrl}"/>
                                    <c:if test="${fn:startsWith(line.product.imageUrl, 'https://')}"><c:set var="cartImageUrl" value="${line.product.imageUrl}"/></c:if>
                                    <img class="cart-product-image" data-image-fallback="KS" src="<c:out value='${cartImageUrl}'/>" alt="">
                                </c:when>
                                <c:otherwise><span>KS</span></c:otherwise>
                            </c:choose>
                        </a>
                        <div class="cart-product">
                            <p class="product-category"><c:out value="${line.product.category}"/></p>
                            <a class="product-name" href="${pageContext.request.contextPath}/shop?action=product&amp;id=${line.product.id}"><c:out value="${line.product.name}"/></a>
                            <p>₹ <c:out value="${line.product.price}"/></p>
                            <button class="text-button" type="submit" form="remove-${line.product.id}">Remove</button>
                        </div>
                        <label class="quantity-label" for="qty-${line.product.id}">Qty
                            <input id="qty-${line.product.id}" type="number" name="quantity-${line.product.id}" min="0" max="${line.product.stock}" value="${line.quantity}">
                        </label>
                        <strong>₹ <c:out value="${line.lineTotal}"/></strong>
                    </article>
                </c:forEach>
                <button class="button button-outline" type="submit">Update cart</button>
            </form>
            <aside class="summary-card">
                <h2>Cart summary</h2>
                <div class="summary-row"><span>Subtotal</span><strong>₹ <c:out value="${subtotal}"/></strong></div>
                <div class="summary-row"><span>Delivery</span><span class="muted">Calculated at checkout</span></div>
                <p class="summary-note">Taxes, if applicable, are included in product prices.</p>
                <a class="button button-dark button-full" href="${pageContext.request.contextPath}/shop?action=checkout">Continue to checkout</a>
                <a class="text-link centered-link" href="${pageContext.request.contextPath}/shop?action=products">Continue shopping</a>
            </aside>
        </div>
        <c:forEach items="${cartLines}" var="line">
            <form id="remove-${line.product.id}" action="${pageContext.request.contextPath}/shop" method="post" hidden>
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="action" value="remove-from-cart">
                <input type="hidden" name="productId" value="${line.product.id}">
            </form>
        </c:forEach>
    </c:otherwise>
</c:choose>
<%@ include file="footer.jsp" %>
