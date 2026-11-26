<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Shop all"/>
<%@ include file="header.jsp" %>
<section class="page-heading">
    <p class="eyebrow">THE KARAN SHOP COLLECTION</p>
    <h1>Find your next favourite.</h1>
    <p>Browse practical pieces picked for everyday life.</p>
</section>
<form class="filter-bar" action="${pageContext.request.contextPath}/shop" method="get">
    <input type="hidden" name="action" value="products">
    <label>Category
        <select name="category">
            <option value="">All categories</option>
            <c:forEach items="${categories}" var="category">
                <option value="${category.id}" <c:if test="${param.category eq category.id}">selected</c:if>><c:out value="${category.name}"/></option>
            </c:forEach>
        </select>
    </label>
    <label>Sort by
        <select name="sort">
            <option value="">Recently added</option>
            <option value="price-asc" <c:if test="${param.sort eq 'price-asc'}">selected</c:if>>Price: low to high</option>
            <option value="price-desc" <c:if test="${param.sort eq 'price-desc'}">selected</c:if>>Price: high to low</option>
            <option value="name" <c:if test="${param.sort eq 'name'}">selected</c:if>>Name</option>
        </select>
    </label>
    <label class="price-filter">Minimum price (₹)
        <input type="number" name="minPrice" min="0" max="99999999.99" step="0.01" value="<c:out value='${param.minPrice}'/>" placeholder="No minimum">
    </label>
    <label class="price-filter">Maximum price (₹)
        <input type="number" name="maxPrice" min="0" max="99999999.99" step="0.01" value="<c:out value='${param.maxPrice}'/>" placeholder="No maximum">
    </label>
    <input type="hidden" name="q" value="<c:out value='${param.q}'/>">
    <button class="button button-outline" type="submit">Apply filters</button>
    <a class="filter-clear" href="${pageContext.request.contextPath}/shop?action=products">Clear filters</a>
</form>
<p class="result-count"><c:out value="${products.size()}"/> products</p>
<c:choose>
    <c:when test="${empty products}">
        <div class="empty-state"><h2>No products found</h2><p>Try a different search or category.</p><a class="text-link" href="${pageContext.request.contextPath}/shop?action=products">Clear filters →</a></div>
    </c:when>
    <c:otherwise>
        <div class="product-grid product-grid-wide">
            <c:forEach items="${products}" var="product"><%@ include file="product-card.jsp" %></c:forEach>
        </div>
    </c:otherwise>
</c:choose>
<%@ include file="footer.jsp" %>
