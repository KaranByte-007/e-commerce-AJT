<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<c:set var="pageTitle" value="Home"/>
<%@ include file="header.jsp" %>
<c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
<section class="hero">
    <div class="hero-copy">
        <p class="eyebrow">THE KARAN SHOP EDIT</p>
        <h1>Thoughtful finds<br>for everyday living.</h1>
        <p>Well-made essentials for home, work and everything in between. Chosen to make daily life feel a little better.</p>
        <a class="button button-dark" href="${pageContext.request.contextPath}/shop?action=products">Shop the collection <span aria-hidden="true">→</span></a>
    </div>
    <div class="hero-image" role="img" aria-label="A calm, thoughtfully arranged home"></div>
</section>
<section class="section-block">
    <div class="section-heading">
        <div><p class="eyebrow">A GOOD PLACE TO START</p><h2>Shop by category</h2></div>
        <a class="text-link" href="${pageContext.request.contextPath}/shop?action=products">Shop all categories →</a>
    </div>
    <div class="category-grid">
        <c:forEach items="${categories}" var="category">
            <a class="category-card" href="${pageContext.request.contextPath}/shop?action=products&amp;category=${category.id}">
                <span class="category-card-media">
                    <c:choose>
                        <c:when test="${not empty category.imageUrl}">
                            <img src="<c:out value='${category.imageUrl}'/>" alt="" loading="lazy" data-image-fallback="K">
                        </c:when>
                        <c:otherwise><span class="category-card-placeholder" aria-hidden="true"><c:out value="${fn:substring(category.name,0,1)}"/></span></c:otherwise>
                    </c:choose>
                </span>
                <span class="category-card-copy"><strong><c:out value="${category.name}"/></strong><small><c:out value="${category.description}"/></small></span>
                <span class="category-card-arrow" aria-hidden="true">↗</span>
            </a>
        </c:forEach>
    </div>
</section>
<section class="section-block">
    <div class="section-heading">
        <div><p class="eyebrow">TRENDING NOW</p><h2>Featured finds</h2></div>
        <a class="text-link" href="${pageContext.request.contextPath}/shop?action=products">Shop all →</a>
    </div>
    <div class="product-grid">
        <c:forEach items="${featuredProducts}" var="product">
            <%@ include file="product-card.jsp" %>
        </c:forEach>
    </div>
</section>
<section class="promo-banner" aria-label="Karan Shop collection">
    <div>
        <p class="eyebrow">MADE FOR THE EVERYDAY</p>
        <h2>Useful pieces. Considered choices.</h2>
        <p>Explore a well-edited collection for your home, desk and daily routine.</p>
    </div>
    <a class="button button-outline" href="${pageContext.request.contextPath}/shop?action=products">Explore the collection</a>
</section>
<section class="section-block">
    <div class="section-heading">
        <div><p class="eyebrow">CUSTOMER FAVOURITES</p><h2>Best sellers</h2></div>
        <a class="text-link" href="${pageContext.request.contextPath}/shop?action=products">Browse all products →</a>
    </div>
    <c:choose>
        <c:when test="${not empty bestSellerProducts}">
            <div class="product-grid">
                <c:forEach items="${bestSellerProducts}" var="product"><%@ include file="product-card.jsp" %></c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="editor-note"><p>Our customer favourites are on the way.</p><a class="text-link" href="${pageContext.request.contextPath}/shop?action=products">Explore the collection →</a></div>
        </c:otherwise>
    </c:choose>
</section>
<section class="section-block">
    <div class="section-heading">
        <div><p class="eyebrow">FRESH FROM THE EDIT</p><h2>New arrivals</h2></div>
    </div>
    <div class="product-grid">
        <c:forEach items="${latestProducts}" var="product">
            <%@ include file="product-card.jsp" %>
        </c:forEach>
    </div>
</section>
<%@ include file="footer.jsp" %>
