<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<article class="product-card">
    <a class="product-image-link" href="${pageContext.request.contextPath}/shop?action=product&amp;id=${product.id}">
        <c:choose>
            <c:when test="${not empty product.imageUrl}">
                <c:set var="productImageUrl" value="${pageContext.request.contextPath}${product.imageUrl}"/>
                <c:if test="${fn:startsWith(product.imageUrl, 'https://')}"><c:set var="productImageUrl" value="${product.imageUrl}"/></c:if>
                <img class="product-image" data-image-fallback="KS" src="<c:out value='${productImageUrl}'/>" alt="<c:out value='${product.name}'/>" loading="lazy">
            </c:when>
            <c:otherwise><div class="product-placeholder" aria-hidden="true">KS</div></c:otherwise>
        </c:choose>
        <span class="product-badge"><c:out value="${product.stock gt 0 ? 'In stock' : 'Sold out'}"/></span>
    </a>
    <div class="product-info">
        <p class="product-category"><c:out value="${product.category}"/></p>
        <a class="product-name" href="${pageContext.request.contextPath}/shop?action=product&amp;id=${product.id}"><c:out value="${product.name}"/></a>
        <div class="product-meta"><strong class="product-price">₹ <c:out value="${product.price}"/></strong><span class="stock-label"><c:out value="${product.stock gt 0 ? 'Ready to ship' : 'Currently unavailable'}"/></span></div>
        <c:choose>
            <c:when test="${product.stock gt 0}">
                <form class="quick-add-form" action="${pageContext.request.contextPath}/shop" method="post">
                    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>">
                    <input type="hidden" name="action" value="add-to-cart">
                    <input type="hidden" name="productId" value="${product.id}">
                    <input type="hidden" name="quantity" value="1">
                    <button class="button button-small button-outline" type="submit">Add to cart</button>
                </form>
            </c:when>
            <c:otherwise><button class="button button-small button-outline" type="button" disabled>Sold out</button></c:otherwise>
        </c:choose>
    </div>
</article>
