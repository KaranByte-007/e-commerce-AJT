<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="${product.name}"/>
<%@ include file="header.jsp" %>
<c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
<div class="detail-layout">
    <div class="detail-image">
        <c:choose>
            <c:when test="${not empty product.imageUrl}">
                <c:set var="productImageUrl" value="${pageContext.request.contextPath}${product.imageUrl}"/>
                <c:if test="${fn:startsWith(product.imageUrl, 'https://')}"><c:set var="productImageUrl" value="${product.imageUrl}"/></c:if>
                <img class="product-image" data-image-fallback="Karan Shop" src="<c:out value='${productImageUrl}'/>" alt="<c:out value='${product.name}'/>">
            </c:when>
            <c:otherwise><div class="product-placeholder">Karan Shop</div></c:otherwise>
        </c:choose>
    </div>
    <section class="detail-copy">
        <p class="eyebrow"><c:out value="${product.category}"/></p>
        <h1><c:out value="${product.name}"/></h1>
        <p class="detail-price">₹ <c:out value="${product.price}"/></p>
        <p class="detail-description"><c:out value="${product.description}"/></p>
        <p class="stock-line"><span class="stock-indicator ${product.stock gt 0 ? 'available' : 'unavailable'}"></span>
            <c:choose><c:when test="${product.stock gt 0}">In stock · <c:out value="${product.stock}"/> available</c:when><c:otherwise>Currently unavailable</c:otherwise></c:choose>
        </p>
        <c:if test="${product.stock gt 0}">
            <form action="${pageContext.request.contextPath}/shop" method="post" class="add-form">
                <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                <input type="hidden" name="action" value="add-to-cart">
                <input type="hidden" name="productId" value="${product.id}">
                <label for="quantity">Quantity</label>
                <input id="quantity" type="number" name="quantity" min="1" max="${product.stock}" value="1" required>
                <button class="button button-dark" type="submit">Add to cart</button>
            </form>
        </c:if>
        <a class="text-link back-link" href="${pageContext.request.contextPath}/shop?action=products">← Back to the shop</a>
    </section>
</div>
<%@ include file="footer.jsp" %>
