<%@ page pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="pageTitle" value="Shop admin"/>
<%@ include file="header.jsp" %>
<div class="admin-layout">
<jsp:include page="admin-sidebar.jsp"/>
<div class="admin-main">
<section class="page-heading compact-heading" id="overview">
    <p class="eyebrow">STORE MANAGEMENT</p><h1>Admin dashboard</h1>
    <p>Sales overview, catalogue health and recent store activity.</p>
</section>
<c:if test="${not empty param.notice}"><div class="notice"><c:out value="${param.notice}"/></div></c:if>
<c:if test="${not empty param.error}"><div class="alert" role="alert"><c:out value="${param.error}"/></div></c:if>
<section class="stats-grid" aria-label="Store totals">
    <article class="stat-card"><span>Items available</span><strong><c:out value="${stats.totalProducts}"/></strong></article>
    <article class="stat-card"><span>Active customers</span><strong><c:out value="${stats.totalCustomers}"/></strong></article>
    <article class="stat-card"><span>All orders</span><strong><c:out value="${stats.totalOrders}"/></strong></article>
    <article class="stat-card"><span>Paid sales</span><strong>₹ <c:out value="${stats.totalRevenue}"/></strong></article>
</section>

<section class="admin-section" id="orders">
    <div class="section-heading admin-heading"><h2>Recent orders</h2><span class="muted">Latest 8 transactions</span></div>
    <div class="table-wrap">
        <table><thead><tr><th>Order</th><th>Customer</th><th>Date</th><th>Total</th><th>Payment</th><th>Status</th><th>Update status</th></tr></thead>
            <tbody><c:forEach items="${orders}" var="order"><tr>
                <td><a class="text-link" href="${pageContext.request.contextPath}/shop?action=order&amp;id=${order.id}">#<c:out value="${order.id}"/></a></td>
                <td><c:out value="${order.customerName}"/><br><span class="muted"><c:out value="${order.email}"/></span></td>
                <td><c:out value="${order.createdAt}"/></td><td>₹ <c:out value="${order.total}"/></td>
                <td><span class="status-pill"><c:out value="${order.paymentStatus}" default="—"/></span></td>
                <td><span class="status-pill"><c:out value="${order.status}"/></span></td>
                <td><form class="status-form" action="${pageContext.request.contextPath}/shop" method="post">
                    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="update-order"><input type="hidden" name="orderId" value="${order.id}">
                    <label class="sr-only" for="status-${order.id}">Status for order ${order.id}</label>
                    <c:choose>
                        <c:when test="${order.status eq 'PENDING'}">
                            <select id="status-${order.id}" name="status"><option value="PROCESSING">PROCESSING</option><option value="CANCELLED">CANCELLED</option></select>
                            <button class="button button-small button-outline" type="submit">Save</button>
                        </c:when>
                        <c:when test="${order.status eq 'PROCESSING'}">
                            <select id="status-${order.id}" name="status"><option value="SHIPPED">SHIPPED</option><option value="CANCELLED">CANCELLED</option></select>
                            <button class="button button-small button-outline" type="submit">Save</button>
                        </c:when>
                        <c:when test="${order.status eq 'SHIPPED'}">
                            <select id="status-${order.id}" name="status"><option value="DELIVERED">DELIVERED</option></select>
                            <button class="button button-small button-outline" type="submit">Save</button>
                        </c:when>
                        <c:otherwise><span class="muted">No further updates</span></c:otherwise>
                    </c:choose>
                </form></td>
            </tr></c:forEach></tbody>
        </table>
    </div>
</section>

<section class="admin-section" id="products">
    <div class="section-heading admin-heading"><h2>Products</h2><a class="button button-dark admin-add-product" href="${pageContext.request.contextPath}/shop?action=admin-edit">Add product</a></div>
    <div class="table-wrap">
        <table class="admin-products-table"><thead><tr><th scope="col">Product</th><th scope="col">Category</th><th scope="col" class="numeric-cell">Price</th><th scope="col" class="numeric-cell">Stock</th><th scope="col">Visibility</th><th scope="col">Actions</th></tr></thead>
            <tbody><c:forEach items="${products}" var="product"><tr>
                <td class="product-name-cell"><c:out value="${product.name}"/></td><td class="product-category-cell"><c:out value="${product.category}"/></td>
                <td class="price-cell">₹ <c:out value="${product.price}"/></td><td class="stock-cell"><c:out value="${product.stock}"/></td>
                <td><span class="status-pill"><c:out value="${product.active ? 'ACTIVE' : 'INACTIVE'}"/></span></td>
                <td class="table-actions">
                    <a class="action-button action-edit" href="${pageContext.request.contextPath}/shop?action=admin-edit&amp;id=${product.id}">Edit</a>
                    <form action="${pageContext.request.contextPath}/shop" method="post">
                        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="toggle-product">
                        <input type="hidden" name="productId" value="${product.id}"><input type="hidden" name="active" value="${!product.active}">
                        <button class="action-button action-neutral" type="submit"><c:out value="${product.active ? 'Deactivate' : 'Activate'}"/></button>
                    </form>
                    <form action="${pageContext.request.contextPath}/shop" method="post" data-confirm="Permanently delete this product? Past order records will remain.">
                        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="delete-product">
                        <input type="hidden" name="productId" value="${product.id}"><button class="action-button action-danger" type="submit">Delete</button>
                    </form>
                </td>
            </tr></c:forEach></tbody>
        </table>
    </div>
</section>

<section class="admin-section" id="low-stock">
    <div class="section-heading admin-heading"><h2>Low stock</h2><span class="muted">5 units or fewer</span></div>
    <div class="table-wrap"><table><thead><tr><th>Product</th><th>Category</th><th>Units left</th><th></th></tr></thead><tbody>
        <c:forEach items="${lowStockProducts}" var="product"><tr><td><c:out value="${product.name}"/></td><td><c:out value="${product.category}"/></td><td><strong class="low-stock"><c:out value="${product.stock}"/></strong></td><td><a class="text-link" href="${pageContext.request.contextPath}/shop?action=admin-edit&amp;id=${product.id}">Restock →</a></td></tr></c:forEach>
        <c:if test="${empty lowStockProducts}"><tr><td colspan="4" class="muted">No low-stock products.</td></tr></c:if>
    </tbody></table></div>
</section>

<section class="admin-section" id="categories">
    <div class="section-heading admin-heading"><h2>Categories</h2><span class="muted"><c:out value="${categories.size()}"/> categories</span></div>
    <form class="category-create category-create-form" action="${pageContext.request.contextPath}/shop" method="post">
        <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="save-category">
        <label class="sr-only" for="new-category">New category name</label><input id="new-category" type="text" name="name" placeholder="Category name" maxlength="80" required>
        <label class="sr-only" for="new-category-description">Category description</label><input id="new-category-description" type="text" name="description" placeholder="Short description" maxlength="500" required>
        <input type="hidden" name="active" value="true">
        <button class="button button-dark" type="submit">Add category</button>
    </form>
    <div class="table-wrap"><table class="category-admin-table"><thead><tr><th scope="col">Category details</th><th scope="col">Products</th><th scope="col">Status</th><th scope="col">Actions</th></tr></thead><tbody>
        <c:forEach items="${categories}" var="category"><tr>
            <td>
                <form class="category-row-form" id="category-form-${category.id}" action="${pageContext.request.contextPath}/shop" method="post">
                    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="save-category"><input type="hidden" name="id" value="${category.id}">
                    <input type="hidden" name="activeField" value="true">
                    <label class="sr-only" for="category-name-${category.id}">Category name</label><input id="category-name-${category.id}" type="text" name="name" value="<c:out value='${category.name}'/>" maxlength="80" required>
                    <label class="sr-only" for="category-description-${category.id}">Category description</label><textarea id="category-description-${category.id}" name="description" rows="2" maxlength="500" required><c:out value="${category.description}"/></textarea>
                </form>
            </td>
            <td class="category-count"><c:out value="${category.productCount}"/></td>
            <td>
                <label class="category-status-control"><input form="category-form-${category.id}" type="checkbox" name="active" value="true" <c:if test="${category.active}">checked</c:if>><span>Available</span></label>
                <span class="status-pill <c:out value='${category.active ? "status-active" : "status-inactive"}'/>"><c:out value="${category.active ? 'ACTIVE' : 'INACTIVE'}"/></span>
            </td>
            <td class="category-actions">
                <button class="button button-small button-outline" type="submit" form="category-form-${category.id}">Save</button>
                <form action="${pageContext.request.contextPath}/shop" method="post" data-confirm="Delete this category? Products must be moved or removed first.">
                    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="delete-category"><input type="hidden" name="categoryId" value="${category.id}">
                    <button class="action-button action-danger" type="submit" <c:if test="${category.productCount gt 0}">disabled title="Move its products to another category before deleting."</c:if>>Delete</button>
                </form>
            </td>
        </tr></c:forEach>
    </tbody></table></div>
</section>

<section class="admin-section" id="customers">
    <div class="section-heading admin-heading"><h2>Customers</h2><span class="muted"><c:out value="${customers.size()}"/> accounts</span></div>
    <div class="table-wrap"><table><thead><tr><th>Customer</th><th>Email</th><th>Joined</th><th>Account</th><th>Actions</th></tr></thead><tbody>
        <c:forEach items="${customers}" var="customer"><tr>
            <td><c:out value="${customer.name}"/></td><td><c:out value="${customer.email}"/></td><td><c:out value="${customer.createdAt}"/></td>
            <td><span class="status-pill"><c:out value="${customer.active ? 'ACTIVE' : 'INACTIVE'}"/></span></td>
            <td class="table-actions"><a class="text-link" href="${pageContext.request.contextPath}/shop?action=admin-customer&amp;id=${customer.id}">Details</a>
                <form action="${pageContext.request.contextPath}/shop" method="post">
                    <input type="hidden" name="_csrf" value="<c:out value='${csrfToken}'/>"><input type="hidden" name="action" value="toggle-customer">
                    <input type="hidden" name="customerId" value="${customer.id}"><input type="hidden" name="active" value="${!customer.active}">
                    <button class="text-button" type="submit"><c:out value="${customer.active ? 'Deactivate' : 'Activate'}"/></button>
                </form>
            </td>
        </tr></c:forEach>
        <c:if test="${empty customers}"><tr><td colspan="5" class="muted">No customer accounts yet.</td></tr></c:if>
    </tbody></table></div>
</section>

<section class="admin-section reports-grid" id="reports">
    <div class="panel"><div class="section-heading admin-heading"><h2>Monthly revenue</h2></div>
        <div class="table-wrap"><table><thead><tr><th>Month</th><th>Revenue</th></tr></thead><tbody>
            <c:forEach items="${monthlyRevenue}" var="month"><tr><td><c:out value="${month.month}"/></td><td>₹ <c:out value="${month.revenue}"/></td></tr></c:forEach>
            <c:if test="${empty monthlyRevenue}"><tr><td colspan="2" class="muted">No sales recorded.</td></tr></c:if>
        </tbody></table></div>
    </div>
    <div class="panel"><div class="section-heading admin-heading"><h2>Best sellers</h2></div>
        <div class="table-wrap"><table><thead><tr><th>Product</th><th>Sold</th><th>Revenue</th></tr></thead><tbody>
            <c:forEach items="${bestSellers}" var="seller"><tr><td><c:out value="${seller.productName}"/></td><td><c:out value="${seller.quantitySold}"/></td><td>₹ <c:out value="${seller.revenue}"/></td></tr></c:forEach>
            <c:if test="${empty bestSellers}"><tr><td colspan="3" class="muted">No transactions recorded.</td></tr></c:if>
        </tbody></table></div>
    </div>
</section>
</div>
</div>
<%@ include file="footer.jsp" %>
