<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="${empty editProduct ? 'Add product' : 'Edit product'}"/>
<%@ include file="header.jsp" %>
<div class="admin-layout">
    <jsp:include page="admin-sidebar.jsp"/>
    <div class="admin-main">
<section class="auth-wrap admin-edit-wrap">
    <p class="eyebrow">STORE MANAGEMENT</p><h1><c:out value="${empty editProduct ? 'Add a product' : 'Edit product'}"/></h1>
    <form class="form-stack" action="${pageContext.request.contextPath}/shop" method="post" enctype="multipart/form-data">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="save-product">
        <c:if test="${not empty editProduct}"><input type="hidden" name="id" value="${editProduct.id}"></c:if>
        <label>Product name<input type="text" name="name" value="<c:out value='${editProduct.name}'/>" maxlength="180" required></label>
        <label>Description<textarea name="description" rows="5" maxlength="5000" required><c:out value="${editProduct.description}"/></textarea></label>
        <div class="form-two-col">
            <label>Price (₹)<input type="number" name="price" min="0.01" step="0.01" value="<c:out value='${editProduct.price}'/>" required></label>
            <label>Available stock<input type="number" name="stock" min="0" step="1" value="<c:out value='${editProduct.stock}'/>" required></label>
        </div>
        <label>Category<select name="category" required>
            <option value="">Choose a category</option>
            <c:forEach items="${categories}" var="category">
                <c:if test="${category.active or category.name eq editProduct.category}">
                    <option value="<c:out value='${category.name}'/>" <c:if test="${category.name eq editProduct.category}">selected</c:if>>
                        <c:out value="${category.name}"/><c:if test="${not category.active}"> (Inactive — current category)</c:if>
                    </option>
                </c:if>
            </c:forEach>
        </select></label>
        <label>Product image <span class="muted">(JPEG or PNG, up to 5 MB; upload to replace)</span><input type="file" name="image" accept="image/jpeg,image/png"></label>
        <label>Or image URL <span class="muted">(https URL; optional)</span><input type="text" name="imageUrl" inputmode="url" value="<c:out value='${editProduct.imageUrl}'/>" maxlength="500"></label>
        <label class="checkbox-label"><input type="checkbox" name="featured" value="true" <c:if test="${editProduct.featured}">checked</c:if>> Show as featured product</label>
        <label class="checkbox-label"><input type="checkbox" name="active" value="true" <c:if test="${empty editProduct or editProduct.active}">checked</c:if>> Product is active on storefront</label>
        <button class="button button-dark" type="submit">Save product</button>
        <a class="text-link" href="${pageContext.request.contextPath}/shop?action=admin">← Back to admin</a>
    </form>
</section>
    </div>
</div>
<%@ include file="footer.jsp" %>
